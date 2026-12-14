import Foundation

// Logique de LevelUpDialog.java, séparée de l'interface.

struct LevelUpPlan {
    var className: String
    var subclass: String
    var hpGain: Int
    var asiAbilities: [String]
    var applyClassProficiencies: Bool
    var updateSpellSlots: Bool
    var newSpell: RemoteSpell?
}

enum LevelUpEngine {

    static let noSubclassLabel = "Aucune / À choisir"

    static func classOptions(bundle: CompendiumBundle, currentClass: String) -> [String] {
        var names = bundle.classNames.isEmpty ? Dnd5eCompendium.allClassNames : bundle.classNames
        let current = currentClass.trimmingCharacters(in: .whitespaces)
        if !current.isEmpty, !names.contains(where: { $0.caseInsensitiveCompare(current) == .orderedSame }) {
            names.insert(current, at: 0)
        }
        return names
    }

    static func subclassOptions(className: String, currentSubclass: String) -> [String] {
        let current = currentSubclass.trimmingCharacters(in: .whitespaces)
        var subs = [current.isEmpty ? noSubclassLabel : currentSubclass]
        for sc in Dnd5eCompendium.classDef(className)?.subclasses ?? [] where !subs.contains(sc) {
            subs.append(sc)
        }
        return subs
    }

    static func hitDie(forClass className: String, bundle: CompendiumBundle) -> Int {
        if let def = Dnd5eCompendium.classDef(className) { return def.hitDieSides }
        if let hd = bundle.classHitDice[className], hd > 0 { return hd }
        return 8
    }

    static func fixedHpBase(die: Int) -> Int { die / 2 + 1 }

    static func hpGain(base: Int, conMod: Int) -> Int { max(1, base + conMod) }

    static func maxSpellLevelAccessible(atLevel level: Int) -> Int {
        max(0, min(9, (level + 1) / 2))
    }

    static func featuresPreview(className: String, subclass: String, nextLevel: Int, die: Int) -> String {
        guard let def = Dnd5eCompendium.classDef(className) else {
            return "• Progression pour \(className) niveau \(nextLevel) (dé de vie d\(die))."
        }
        let unlocked = def.features(forLevel: nextLevel, subclass: subclass)
        if unlocked.isEmpty {
            return "• Augmentation des emplacements de sorts / dés de vie (d\(die))."
        }
        return unlocked.map { "• \($0.name) [\($0.source)] : \($0.desc)" }.joined(separator: "\n\n")
    }

    /// Applique la montée de niveau à la fiche (équivalent de `applyLevelUp`).
    static func apply(_ plan: LevelUpPlan, to sheet: inout CharacterSheet, bundle: CompendiumBundle) {
        let nextLevel = min(20, sheet.level + 1)

        sheet.clazz = plan.className
        if !plan.subclass.hasPrefix("Aucune") {
            sheet.subclass = plan.subclass
        }
        sheet.level = nextLevel

        let die = hitDie(forClass: plan.className, bundle: bundle)
        sheet.hitDiceTotal = "\(nextLevel)d\(die)"
        sheet.hitDiceCurrent = "\(nextLevel)"

        sheet.hpMax += plan.hpGain
        sheet.hpCurrent += plan.hpGain

        for key in plan.asiAbilities {
            sheet.setAbility(key, min(20, sheet.ability(key) + 1))
        }

        if let def = Dnd5eCompendium.classDef(plan.className) {
            if plan.applyClassProficiencies {
                for k in CharacterSheet.abilityKeys {
                    sheet.saveProfs[k] = def.savingThrows.contains(k)
                }
                sheet.spellAbility = def.spellAbility
                if def.spellAbility != "none" {
                    sheet.spellcastingClass = plan.className
                }
            }
            if plan.updateSpellSlots && def.casterType != .none {
                sheet.spellSlotsMax = Dnd5eCompendium.spellSlots(forClass: plan.className, level: nextLevel)
            }
            for f in def.features(forLevel: nextLevel, subclass: sheet.subclass)
            where !sheet.features.contains(where: { $0.name.caseInsensitiveCompare(f.name) == .orderedSame }) {
                sheet.features.append(FeatureItem(f.name, f.source, f.desc))
            }
        }

        if let spell = plan.newSpell {
            sheet.spells.append(SpellItem(spell.level, spell.name, spell.school, spell.summary))
        }
    }

    /// Applique une classe du compendium à la fiche (bouton « Appliquer cette classe »).
    static func applyClass(_ className: String, to sheet: inout CharacterSheet) {
        sheet.clazz = className
        guard let def = Dnd5eCompendium.classDef(className) else { return }
        sheet.hitDiceTotal = "\(sheet.level)d\(def.hitDieSides)"
        sheet.spellAbility = def.spellAbility
        sheet.spellSlotsMax = Dnd5eCompendium.spellSlots(forClass: className, level: sheet.level)
    }
}
