import Foundation

// Portage de OnlineCompendiumSync.java : synchronisation Open5e + cache local + données de secours hors ligne.

struct RemoteSpell: Codable, Hashable, Sendable {
    var name: String
    var level: Int
    var school: String
    var summary: String
    var classes: [String]
}

struct RemoteRace: Codable, Hashable, Sendable {
    var name: String
    var summary: String
}

struct CompendiumBundle: Codable, Sendable {
    var classNames: [String] = []
    var classHitDice: [String: Int] = [:]
    var races: [RemoteRace] = []
    var spells: [RemoteSpell] = []
}

struct CompendiumSyncResult: Sendable {
    let bundle: CompendiumBundle
    let successCount: Int
    let lastError: String?
}

enum OnlineCompendium {

    private static let fallbackRaces = [
        "Humain", "Elfe", "Nain", "Halfelin", "Drakéide", "Gnome", "Demi-Elfe", "Demi-Orc", "Tieffelin",
        "Lié à l'ombre", "Greffé", "Éthérien Lumineux",
    ]

    private static let fallbackSpells: [RemoteSpell] = [
        RemoteSpell(name: "Trait de feu", level: 0, school: "Évocation", summary: "1 action • 36 m • 1d10 feu", classes: ["Magicien", "Ensorceleur", "Thanatomancer Artificer"]),
        RemoteSpell(name: "Flamme sacrée", level: 0, school: "Évocation", summary: "1 action • 18 m • JDS Dex • 1d8 radiant", classes: ["Clerc", "Domaine de la Relique vivante"]),
        RemoteSpell(name: "Assistance", level: 0, school: "Divination", summary: "1 action • Contact • +1d4 test carac.", classes: ["Clerc", "Druide", "Barde", "Domaine de la Relique vivante"]),
        RemoteSpell(name: "Réparation", level: 0, school: "Transmutation", summary: "1 min • Contact • Répare objet", classes: ["Magicien", "Clerc", "Druide", "Barde", "Thanatomancer Artificer"]),
        RemoteSpell(name: "Bénédiction", level: 1, school: "Enchantement", summary: "1 action • 9 m • +1d4 attaques/JDS", classes: ["Clerc", "Paladin", "Domaine de la Relique vivante"]),
        RemoteSpell(name: "Mot de guérison", level: 1, school: "Évocation", summary: "Action bonus • 18 m • 1d4 + mod. soins", classes: ["Clerc", "Druide", "Barde", "Domaine de la Relique vivante"]),
        RemoteSpell(name: "Soins", level: 1, school: "Évocation", summary: "1 action • Contact • 1d8 + mod. soins", classes: ["Clerc", "Druide", "Barde", "Paladin", "Rôdeur", "Domaine de la Relique vivante"]),
        RemoteSpell(name: "Bouclier", level: 1, school: "Abjuration", summary: "Réaction • +5 CA jusqu'au prochain tour", classes: ["Magicien", "Ensorceleur"]),
        RemoteSpell(name: "Projectile magique", level: 1, school: "Évocation", summary: "1 action • 36 m • 3 × (1d4+1) force", classes: ["Magicien", "Ensorceleur"]),
        RemoteSpell(name: "Catapulte", level: 1, school: "Transmutation", summary: "1 action • 27 m • 3d8 contondant", classes: ["Magicien", "Ensorceleur", "Thanatomancer Artificer"]),
        RemoteSpell(name: "Invisibilité", level: 2, school: "Illusion", summary: "1 action • Contact • Cible invisible", classes: ["Magicien", "Ensorceleur", "Barde"]),
        RemoteSpell(name: "Fracassement", level: 2, school: "Évocation", summary: "1 action • 18 m • 3d8 tonnerre", classes: ["Magicien", "Ensorceleur", "Barde", "Occultiste"]),
        RemoteSpell(name: "Boule de feu", level: 3, school: "Évocation", summary: "1 action • 45 m • Rayon 6 m • 8d6 feu", classes: ["Magicien", "Ensorceleur"]),
    ]

    // MARK: - Cache

    private static var cacheURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("compendium_bundle_v2.json")
    }

    static func loadCachedOrFallback() -> CompendiumBundle {
        if let data = try? Data(contentsOf: cacheURL),
           let bundle = try? JSONDecoder().decode(CompendiumBundle.self, from: data) {
            return ensureLocalDataIncluded(bundle)
        }
        return fallbackBundle()
    }

    private static func saveCache(_ bundle: CompendiumBundle) {
        do {
            try FileManager.default.createDirectory(at: cacheURL.deletingLastPathComponent(),
                                                    withIntermediateDirectories: true)
            try JSONEncoder().encode(bundle).write(to: cacheURL, options: .atomic)
        } catch {
            // Le cache est facultatif : on garde les données en mémoire.
        }
    }

    // MARK: - Synchronisation Open5e

    static func syncFromOpen5e() async -> CompendiumSyncResult {
        var bundle = loadCachedOrFallback()
        var successCount = 0
        var lastError: String?

        async let classesTask = fetchFirstAvailable([
            "https://api.open5e.com/v1/classes/?limit=100",
            "https://api.open5e.com/v2/classes/?limit=100",
        ])
        async let racesTask = fetchFirstAvailable([
            "https://api.open5e.com/v2/races/?limit=100",
            "https://api.open5e.com/v2/species/?limit=100",
            "https://api.open5e.com/v1/races/?limit=100",
        ])
        async let spellsTask = fetchFirstAvailable([
            // SRD 5e officiel : ~320 sorts, tous rattachés à leurs classes.
            "https://api.open5e.com/v2/spells/?document__key=srd-2014&limit=400",
            "https://api.open5e.com/v1/spells/?limit=400",
            "https://api.open5e.com/v2/spells/?limit=200",
        ])

        // 1. Classes
        do {
            let items = try await classesTask
            var fetched: [String] = []
            var hitDice: [String: Int] = [:]
            for item in items {
                let name = JSONLenient.string(item["name"], "").trimmingCharacters(in: .whitespaces)
                guard !name.isEmpty else { continue }
                if !fetched.contains(name) { fetched.append(name) }
                let hd = parseHitDie(JSONLenient.string(item["hit_dice"], ""))
                if hd > 0 { hitDice[name] = hd }
            }
            if !fetched.isEmpty {
                for existing in bundle.classNames where !fetched.contains(existing) {
                    fetched.append(existing)
                }
                bundle.classNames = fetched
                bundle.classHitDice.merge(hitDice) { _, new in new }
                successCount += 1
            }
        } catch {
            lastError = error.localizedDescription
        }

        // 2. Races / Espèces
        do {
            let items = try await racesTask
            let fetched: [RemoteRace] = items.compactMap { item in
                let name = JSONLenient.string(item["name"], "").trimmingCharacters(in: .whitespaces)
                guard !name.isEmpty else { return nil }
                let desc = JSONLenient.string(item["desc"], "")
                return RemoteRace(name: name, summary: shorten(desc, 160))
            }
            if !fetched.isEmpty {
                bundle.races = fetched
                successCount += 1
            }
        } catch {
            lastError = error.localizedDescription
        }

        // 3. Sorts
        do {
            let items = try await spellsTask
            var fetched: [RemoteSpell] = []
            for item in items {
                let name = JSONLenient.string(item["name"], "").trimmingCharacters(in: .whitespaces)
                guard !name.isEmpty else { continue }

                let level = parseSpellLevel(item)
                let school = extractSchool(item)
                let desc = JSONLenient.string(item["desc"], "").trimmingCharacters(in: .whitespacesAndNewlines)
                let castingTime = JSONLenient.string(item["casting_time"], "").trimmingCharacters(in: .whitespaces)
                let range = JSONLenient.string(item["range_text"] ?? item["range"], "").trimmingCharacters(in: .whitespaces)

                let meta = [castingTime, range, desc.isEmpty ? "" : shorten(desc, 120)]
                    .filter { !$0.isEmpty }
                    .joined(separator: " • ")

                fetched.append(RemoteSpell(name: name, level: level, school: school,
                                           summary: meta, classes: extractSpellClasses(item)))
            }
            if !fetched.isEmpty {
                bundle.spells = fetched
                successCount += 1
            }
        } catch {
            lastError = error.localizedDescription
        }

        let merged = ensureLocalDataIncluded(bundle)
        saveCache(merged)
        return CompendiumSyncResult(bundle: merged, successCount: successCount,
                                    lastError: lastError ?? "Aucune source disponible")
    }

    // MARK: - Filtrage des sorts par classe

    static func spells(in bundle: CompendiumBundle, forClass className: String, maxSpellLevel: Int) -> [RemoteSpell] {
        let target = className.trimmingCharacters(in: .whitespaces).lowercased()
        guard !target.isEmpty else { return [] }
        let aliases = expandClassAliases(target)

        return bundle.spells.filter { sp in
            guard sp.level >= 0, sp.level <= maxSpellLevel else { return false }
            return sp.classes.contains { c in
                let cl = c.lowercased()
                return aliases.contains { alias in cl.contains(alias) || alias.contains(cl) }
            }
        }
    }

    private static func expandClassAliases(_ lowerClass: String) -> [String] {
        var set: [String] = [lowerClass]
        func add(_ values: String...) {
            for v in values where !set.contains(v) { set.append(v) }
        }
        if lowerClass.contains("artificer") || lowerClass.contains("artificier") { add("artificer", "wizard", "magicien") }
        if lowerClass.contains("clerc") || lowerClass.contains("cleric") || lowerClass.contains("relique") { add("cleric", "clerc") }
        if lowerClass.contains("magicien") || lowerClass.contains("wizard") { add("wizard", "magicien") }
        if lowerClass.contains("ensorceleur") || lowerClass.contains("sorcerer") { add("sorcerer", "ensorceleur") }
        if lowerClass.contains("occultiste") || lowerClass.contains("warlock") { add("warlock", "occultiste") }
        if lowerClass.contains("druide") || lowerClass.contains("druid") { add("druid", "druide") }
        if lowerClass.contains("barde") || lowerClass.contains("bard") { add("bard", "barde") }
        if lowerClass.contains("paladin") { add("paladin") }
        if lowerClass.contains("rôdeur") || lowerClass.contains("rodeur") || lowerClass.contains("ranger") { add("ranger", "rôdeur") }
        return set
    }

    // MARK: - Réseau

    private enum FetchError: LocalizedError {
        case http(Int)
        case invalidPayload

        var errorDescription: String? {
            switch self {
            case .http(let code): return "HTTP \(code)"
            case .invalidPayload: return "Réponse invalide"
            }
        }
    }

    private static func fetchFirstAvailable(_ urls: [String]) async throws -> [[String: Any]] {
        var lastError: Error = FetchError.invalidPayload
        for url in urls {
            do {
                return try await fetchResults(url)
            } catch {
                lastError = error
            }
        }
        throw lastError
    }

    private static func fetchResults(_ urlString: String) async throws -> [[String: Any]] {
        guard let url = URL(string: urlString) else { throw FetchError.invalidPayload }
        var request = URLRequest(url: url, timeoutInterval: 12)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try await URLSession.shared.data(for: request)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw FetchError.http(http.statusCode)
        }
        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw FetchError.invalidPayload
        }
        return (root["results"] as? [Any])?.compactMap { $0 as? [String: Any] } ?? []
    }

    // MARK: - Analyse des réponses

    private static func parseHitDie(_ text: String) -> Int {
        guard let idx = text.firstIndex(where: { $0 == "d" || $0 == "D" }) else { return 0 }
        let digits = text[text.index(after: idx)...].filter { $0.isNumber }
        return Int(digits) ?? 0
    }

    private static func parseSpellLevel(_ item: [String: Any]) -> Int {
        // v2 : "level" est un entier ; v1 : "level" est un texte (« 1st-level ») et "level_int"/"spell_level" un entier.
        if let n = item["level"] as? NSNumber { return n.intValue }
        if let n = item["level_int"] as? NSNumber { return n.intValue }
        if let n = item["spell_level"] as? NSNumber { return n.intValue }
        return 0
    }

    private static func extractSchool(_ item: [String: Any]) -> String {
        if let obj = item["school"] as? [String: Any] {
            return JSONLenient.string(obj["name"], "Magie")
        }
        return JSONLenient.string(item["school"], "Magie")
    }

    private static func extractSpellClasses(_ item: [String: Any]) -> [String] {
        var out: [String] = []
        if let arr = item["classes"] as? [Any] {
            for el in arr {
                if let obj = el as? [String: Any] {
                    let n = JSONLenient.string(obj["name"], "").trimmingCharacters(in: .whitespaces)
                    if !n.isEmpty { out.append(n) }
                } else {
                    let s = JSONLenient.string(el, "").trimmingCharacters(in: .whitespaces)
                    if !s.isEmpty { out.append(s) }
                }
            }
        }
        // v1 : liste des classes sous forme de texte ("dnd_class": "Wizard, Sorcerer").
        for key in ["classes", "dnd_class"] {
            if let s = item[key] as? String {
                out += s.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
            }
        }
        return out
    }

    private static func shorten(_ text: String, _ maxLen: Int) -> String {
        let clean = text.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        return clean.count <= maxLen ? clean : String(clean.prefix(maxLen)).trimmingCharacters(in: .whitespaces) + "..."
    }

    // MARK: - Données de secours

    private static func fallbackBundle() -> CompendiumBundle {
        var b = CompendiumBundle()
        b.classNames = Dnd5eCompendium.allClassNames
        b.races = fallbackRaces.map { RemoteRace(name: $0, summary: "Race / Espèce D&D 5e") }
        b.spells = fallbackSpells
        return b
    }

    private static func ensureLocalDataIncluded(_ raw: CompendiumBundle) -> CompendiumBundle {
        var b = raw
        for local in Dnd5eCompendium.allClassNames
        where !b.classNames.contains(where: { $0.caseInsensitiveCompare(local) == .orderedSame }) {
            b.classNames.append(local)
        }
        if b.races.isEmpty {
            b.races = fallbackRaces.map { RemoteRace(name: $0, summary: "Race / Espèce D&D 5e") }
        }
        for fb in fallbackSpells
        where !b.spells.contains(where: { $0.name.caseInsensitiveCompare(fb.name) == .orderedSame && $0.level == fb.level }) {
            b.spells.append(fb)
        }
        return b
    }
}
