import Foundation

// Portage de CharacterSheet.java : même modèle, même format JSON (compatible avec l'appli Android).

struct AttackItem: Identifiable, Equatable {
    var id = UUID()
    var name: String
    var bonus: String
    var damage: String

    init(_ name: String, _ bonus: String, _ damage: String) {
        self.name = name
        self.bonus = bonus
        self.damage = damage
    }

    /// Bonus numérique extrait du texte (« +4 » → 4, « DC12 » → 12), comme sur Android.
    var numericBonus: Int {
        let filtered = bonus.filter { $0.isNumber || $0 == "-" }
        return Int(filtered) ?? 0
    }
}

struct EquipmentItem: Identifiable, Equatable {
    var id = UUID()
    var name: String
    var qty: Int

    init(_ name: String, _ qty: Int) {
        self.name = name
        self.qty = qty
    }
}

struct FeatureItem: Identifiable, Equatable {
    var id = UUID()
    var name: String
    var source: String
    var desc: String

    init(_ name: String, _ source: String, _ desc: String) {
        self.name = name
        self.source = source
        self.desc = desc
    }
}

struct SpellItem: Identifiable, Equatable {
    var id = UUID()
    var level: Int
    var name: String
    var school: String
    var notes: String

    init(_ level: Int, _ name: String, _ school: String, _ notes: String) {
        self.level = level
        self.name = name
        self.school = school
        self.notes = notes
    }
}

struct SkillMeta: Identifiable {
    let key: String
    let label: String
    let ability: String
    let abilityShort: String
    var id: String { key }
}

struct CharacterSheet: Identifiable, Equatable {

    static let abilityKeys = ["str", "dex", "con", "int", "wis", "cha"]
    static let abilityLabels = ["FORCE", "DEXTÉRITÉ", "CONSTITUTION", "INTELLIGENCE", "SAGESSE", "CHARISME"]
    static let abilityShorts = ["FOR", "DEX", "CON", "INT", "SAG", "CHA"]
    static let coinKeys = ["cp", "sp", "ep", "gp", "pp"]

    static let skills: [SkillMeta] = [
        SkillMeta(key: "acrobatics", label: "Acrobaties", ability: "dex", abilityShort: "DEX"),
        SkillMeta(key: "arcana", label: "Arcanes", ability: "int", abilityShort: "INT"),
        SkillMeta(key: "athletics", label: "Athlétisme", ability: "str", abilityShort: "FOR"),
        SkillMeta(key: "stealth", label: "Discrétion", ability: "dex", abilityShort: "DEX"),
        SkillMeta(key: "animalHandling", label: "Dressage", ability: "wis", abilityShort: "SAG"),
        SkillMeta(key: "sleightOfHand", label: "Escamotage", ability: "dex", abilityShort: "DEX"),
        SkillMeta(key: "history", label: "Histoire", ability: "int", abilityShort: "INT"),
        SkillMeta(key: "intimidation", label: "Intimidation", ability: "cha", abilityShort: "CHA"),
        SkillMeta(key: "investigation", label: "Investigation", ability: "int", abilityShort: "INT"),
        SkillMeta(key: "medicine", label: "Médecine", ability: "wis", abilityShort: "SAG"),
        SkillMeta(key: "nature", label: "Nature", ability: "int", abilityShort: "INT"),
        SkillMeta(key: "perception", label: "Perception", ability: "wis", abilityShort: "SAG"),
        SkillMeta(key: "insight", label: "Perspicacité", ability: "wis", abilityShort: "SAG"),
        SkillMeta(key: "persuasion", label: "Persuasion", ability: "cha", abilityShort: "CHA"),
        SkillMeta(key: "religion", label: "Religion", ability: "int", abilityShort: "INT"),
        SkillMeta(key: "performance", label: "Représentation", ability: "cha", abilityShort: "CHA"),
        SkillMeta(key: "survival", label: "Survie", ability: "wis", abilityShort: "SAG"),
        SkillMeta(key: "deception", label: "Tromperie", ability: "cha", abilityShort: "CHA"),
    ]

    static let xpTable = [
        0, 0, 300, 900, 2700, 6500, 14000, 23000, 34000, 48000, 64000,
        85000, 100000, 120000, 140000, 165000, 195000, 225000, 265000, 305000, 355000,
    ]

    var id: String
    var name = "Nouveau Personnage"
    var clazz = "Guerrier"
    var subclass = ""
    var level = 1
    var background = ""
    var playerName = ""
    var race = ""
    var alignment = ""
    var xp = "0"
    var inspiration = false

    var abilities: [String: Int] = [:]
    var saveProfs: [String: Bool] = [:]
    var skillProfs: [String: Int] = [:]

    var ac = 10
    var speed = "9 m"
    var hpMax = 10
    var hpCurrent = 10
    var hpTemp = 0
    var hitDiceTotal = "1d10"
    var hitDiceCurrent = "1"
    var deathSuccess = [false, false, false]
    var deathFail = [false, false, false]

    var coins: [String: Int] = [:]
    var attacks: [AttackItem] = []
    var equipment: [EquipmentItem] = []
    var proficiencies = ""

    var traits = ""
    var ideals = ""
    var bonds = ""
    var flaws = ""
    var appearance = ""
    var backstory = ""
    var features: [FeatureItem] = []

    var spellcastingClass = ""
    var spellAbility = "none"
    var spellSlotsMax = Array(repeating: 0, count: 9)
    var spellSlotsUsed = Array(repeating: 0, count: 9)
    var spells: [SpellItem] = []

    init(id: String) {
        self.id = id
        for k in Self.abilityKeys {
            abilities[k] = 10
            saveProfs[k] = false
        }
        saveProfs["str"] = true
        saveProfs["con"] = true
        for c in Self.coinKeys {
            coins[c] = 0
        }
    }

    static func newID(prefix: String = "char") -> String {
        "\(prefix)_\(Int(Date().timeIntervalSince1970 * 1000))"
    }

    // MARK: - Accès & calculs

    func ability(_ key: String) -> Int {
        abilities[key] ?? 10
    }

    mutating func setAbility(_ key: String, _ value: Int) {
        abilities[key] = max(1, min(30, value))
    }

    func skillRank(_ key: String) -> Int {
        skillProfs[key] ?? 0
    }

    func isSaveProficient(_ key: String) -> Bool {
        saveProfs[key] ?? false
    }

    func abilityMod(_ key: String) -> Int {
        Self.abilityMod(ability(key))
    }

    var proficiencyBonus: Int { Self.proficiencyBonus(level) }

    func saveTotal(_ key: String) -> Int {
        abilityMod(key) + (isSaveProficient(key) ? proficiencyBonus : 0)
    }

    func skillTotal(_ skill: SkillMeta) -> Int {
        abilityMod(skill.ability) + skillRank(skill.key) * proficiencyBonus
    }

    var initiative: Int { abilityMod("dex") }

    var passivePerception: Int {
        10 + abilityMod("wis") + skillRank("perception") * proficiencyBonus
    }

    /// Valeur numérique de l'XP (ignore tout ce qui n'est pas un chiffre).
    var xpValue: Int {
        Int(xp.filter { $0.isNumber }) ?? 0
    }

    var hasSpellAbility: Bool {
        !spellAbility.isEmpty && spellAbility != "none"
    }

    var spellSaveDC: Int? {
        hasSpellAbility ? 8 + proficiencyBonus + abilityMod(spellAbility) : nil
    }

    var spellAttackBonus: Int? {
        hasSpellAbility ? proficiencyBonus + abilityMod(spellAbility) : nil
    }

    static func proficiencyBonus(_ lvl: Int) -> Int {
        let clamped = max(1, min(20, lvl))
        return (clamped - 1) / 4 + 2
    }

    static func abilityMod(_ score: Int) -> Int {
        Int((Double(score - 10) / 2.0).rounded(.down))
    }

    static func signed(_ n: Int) -> String {
        n >= 0 ? "+\(n)" : "\(n)"
    }

    static func tierLabel(_ lvl: Int) -> String {
        if lvl <= 4 { return "Palier 1 (Apprentis)" }
        if lvl <= 10 { return "Palier 2 (Héros locaux)" }
        if lvl <= 16 { return "Palier 3 (Maîtres du royaume)" }
        return "Palier 4 (Maîtres du monde)"
    }

    // MARK: - Repos long

    mutating func applyLongRest() {
        hpCurrent = hpMax
        hitDiceCurrent = hitDiceTotal
        deathSuccess = [false, false, false]
        deathFail = [false, false, false]
        spellSlotsUsed = Array(repeating: 0, count: 9)
    }

    // MARK: - JSON (même schéma que l'appli Android)

    func toJSON() -> [String: Any] {
        var obj: [String: Any] = [
            "id": id,
            "name": name,
            "class": clazz,
            "subclass": subclass,
            "level": level,
            "background": background,
            "playerName": playerName,
            "race": race,
            "alignment": alignment,
            "xp": xp,
            "inspiration": inspiration,
            "abilities": abilities,
            "saveProfs": saveProfs,
            "skillProfs": skillProfs,
            "ac": ac,
            "speed": speed,
            "hp": ["max": hpMax, "current": hpCurrent, "temp": hpTemp],
            "hitDiceTotal": hitDiceTotal,
            "hitDiceCurrent": hitDiceCurrent,
            "coins": coins,
            "proficiencies": proficiencies,
            "rp": ["traits": traits, "ideals": ideals, "bonds": bonds, "flaws": flaws],
            "appearance": appearance,
            "backstory": backstory,
            "spellcastingClass": spellcastingClass,
            "spellAbility": spellAbility,
        ]
        // Champ supplémentaire propre à iOS (ignoré sans problème par l'appli Android).
        obj["deathSaves"] = ["success": deathSuccess, "fail": deathFail]
        obj["spellSlots"] = (0..<9).map { ["max": spellSlotsMax[$0], "used": spellSlotsUsed[$0]] }
        obj["attacks"] = attacks.map { ["name": $0.name, "bonus": $0.bonus, "damage": $0.damage] }
        obj["equipment"] = equipment.map { ["name": $0.name, "qty": $0.qty] as [String: Any] }
        obj["features"] = features.map { ["name": $0.name, "source": $0.source, "desc": $0.desc] }
        obj["spells"] = spells.map {
            ["level": $0.level, "name": $0.name, "school": $0.school, "notes": $0.notes] as [String: Any]
        }
        return obj
    }

    static func fromJSON(_ obj: [String: Any]) -> CharacterSheet {
        var c = CharacterSheet(id: JSONLenient.string(obj["id"], newID()))
        c.name = JSONLenient.string(obj["name"], "Personnage")
        c.clazz = JSONLenient.string(obj["class"], "Guerrier")
        c.subclass = JSONLenient.string(obj["subclass"], "")
        c.level = max(1, min(20, JSONLenient.int(obj["level"], 1)))
        c.background = JSONLenient.string(obj["background"], "")
        c.playerName = JSONLenient.string(obj["playerName"], "")
        c.race = JSONLenient.string(obj["race"], "")
        c.alignment = JSONLenient.string(obj["alignment"], "")
        c.xp = JSONLenient.string(obj["xp"], "0")
        c.inspiration = JSONLenient.bool(obj["inspiration"], false)
        c.ac = JSONLenient.int(obj["ac"], 10)
        c.speed = JSONLenient.string(obj["speed"], "9 m")
        c.hitDiceTotal = JSONLenient.string(obj["hitDiceTotal"], "1d10")
        c.hitDiceCurrent = JSONLenient.string(obj["hitDiceCurrent"], "1")
        c.proficiencies = JSONLenient.string(obj["proficiencies"], "")
        c.appearance = JSONLenient.string(obj["appearance"], "")
        c.backstory = JSONLenient.string(obj["backstory"], "")
        c.spellcastingClass = JSONLenient.string(obj["spellcastingClass"], "")
        c.spellAbility = JSONLenient.string(obj["spellAbility"], "none")

        if let hp = obj["hp"] as? [String: Any] {
            c.hpMax = JSONLenient.int(hp["max"], 10)
            c.hpCurrent = JSONLenient.int(hp["current"], 10)
            c.hpTemp = JSONLenient.int(hp["temp"], 0)
        }

        if let ab = obj["abilities"] as? [String: Any] {
            for k in abilityKeys { c.abilities[k] = JSONLenient.int(ab[k], 10) }
        }

        if let sp = obj["saveProfs"] as? [String: Any] {
            for k in abilityKeys { c.saveProfs[k] = JSONLenient.bool(sp[k], false) }
        }

        if let sk = obj["skillProfs"] as? [String: Any] {
            for s in skills where sk[s.key] != nil {
                c.skillProfs[s.key] = max(0, min(2, JSONLenient.int(sk[s.key], 0)))
            }
        }

        if let co = obj["coins"] as? [String: Any] {
            for k in coinKeys { c.coins[k] = JSONLenient.int(co[k], 0) }
        }

        if let rp = obj["rp"] as? [String: Any] {
            c.traits = JSONLenient.string(rp["traits"], "")
            c.ideals = JSONLenient.string(rp["ideals"], "")
            c.bonds = JSONLenient.string(rp["bonds"], "")
            c.flaws = JSONLenient.string(rp["flaws"], "")
        }

        if let ds = obj["deathSaves"] as? [String: Any] {
            let s = (ds["success"] as? [Any]) ?? []
            let f = (ds["fail"] as? [Any]) ?? []
            for i in 0..<3 {
                c.deathSuccess[i] = i < s.count ? JSONLenient.bool(s[i], false) : false
                c.deathFail[i] = i < f.count ? JSONLenient.bool(f[i], false) : false
            }
        }

        if let slots = obj["spellSlots"] as? [Any] {
            for i in 0..<min(9, slots.count) {
                if let sl = slots[i] as? [String: Any] {
                    c.spellSlotsMax[i] = JSONLenient.int(sl["max"], 0)
                    c.spellSlotsUsed[i] = JSONLenient.int(sl["used"], 0)
                }
            }
        }

        if let arr = obj["attacks"] as? [Any] {
            c.attacks = arr.compactMap { $0 as? [String: Any] }.map {
                AttackItem(JSONLenient.string($0["name"], ""),
                           JSONLenient.string($0["bonus"], "+0"),
                           JSONLenient.string($0["damage"], ""))
            }
        }

        if let arr = obj["equipment"] as? [Any] {
            c.equipment = arr.compactMap { $0 as? [String: Any] }.map {
                EquipmentItem(JSONLenient.string($0["name"], ""), JSONLenient.int($0["qty"], 1))
            }
        }

        if let arr = obj["features"] as? [Any] {
            c.features = arr.compactMap { $0 as? [String: Any] }.map {
                FeatureItem(JSONLenient.string($0["name"], ""),
                            JSONLenient.string($0["source"], ""),
                            JSONLenient.string($0["desc"], ""))
            }
        }

        if let arr = obj["spells"] as? [Any] {
            c.spells = arr.compactMap { $0 as? [String: Any] }.map {
                SpellItem(JSONLenient.int($0["level"], 1),
                          JSONLenient.string($0["name"], ""),
                          JSONLenient.string($0["school"], ""),
                          JSONLenient.string($0["notes"], ""))
            }
        }
        return c
    }

    /// Sérialisation JSON lisible (export), équivalent de `toString(2)` côté Android.
    func prettyJSONData() -> Data {
        (try? JSONSerialization.data(withJSONObject: toJSON(),
                                     options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])) ?? Data()
    }
}

/// Lecture tolérante des valeurs JSON, comme `optString` / `optInt` / `optBoolean` de org.json.
enum JSONLenient {
    static func string(_ v: Any?, _ fallback: String) -> String {
        switch v {
        case let s as String: return s
        case let n as NSNumber: return n.stringValue
        default: return fallback
        }
    }

    static func int(_ v: Any?, _ fallback: Int) -> Int {
        switch v {
        case let n as NSNumber: return n.intValue
        case let s as String:
            let t = s.trimmingCharacters(in: .whitespaces)
            if let i = Int(t) { return i }
            if let d = Double(t) { return Int(d) }
            return fallback
        default: return fallback
        }
    }

    static func bool(_ v: Any?, _ fallback: Bool) -> Bool {
        switch v {
        case let b as Bool: return b
        case let s as String:
            if s.lowercased() == "true" { return true }
            if s.lowercased() == "false" { return false }
            return fallback
        default: return fallback
        }
    }
}
