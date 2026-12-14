import SwiftUI

/// Assistant de montée de niveau (LevelUpDialog côté Android).
struct LevelUpView: View {
    @Environment(CharacterStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var className = ""
    @State private var subclass = ""
    @State private var applyClassProficiencies = false
    @State private var rollHP = false
    @State private var rolledHP: Int?
    @State private var asi1 = ""
    @State private var asi2 = ""
    @State private var updateSpellSlots = true
    @State private var newSpell: RemoteSpell?
    @State private var initialized = false

    private var sheet: CharacterSheet { store.current }
    private var nextLevel: Int { sheet.level + 1 }

    private var classOptions: [String] {
        LevelUpEngine.classOptions(bundle: store.compendium, currentClass: sheet.clazz)
    }

    private var subclassOptions: [String] {
        LevelUpEngine.subclassOptions(className: className, currentSubclass: sheet.subclass)
    }

    private var die: Int { LevelUpEngine.hitDie(forClass: className, bundle: store.compendium) }
    private var conMod: Int { sheet.abilityMod("con") }
    private var fixedBase: Int { LevelUpEngine.fixedHpBase(die: die) }

    private var allowedSpells: [RemoteSpell] {
        OnlineCompendium.spells(in: store.compendium, forClass: className,
                                maxSpellLevel: LevelUpEngine.maxSpellLevelAccessible(atLevel: nextLevel))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("\(sheet.name) • Bonus de maîtrise : \(CharacterSheet.signed(CharacterSheet.proficiencyBonus(nextLevel)))")
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)
                }

                Section("1. Classe & sous-classe D&D 5e") {
                    Picker("Classe", selection: $className) {
                        ForEach(classOptions, id: \.self) { Text($0).tag($0) }
                    }
                    Picker("Sous-classe", selection: $subclass) {
                        ForEach(subclassOptions, id: \.self) { Text($0).tag($0) }
                    }
                    Toggle("Appliquer les sauvegardes & caractéristique d'incantation de la classe",
                           isOn: $applyClassProficiencies)
                }

                Section("2. Points de vie supplémentaires") {
                    Picker("Mode", selection: $rollHP) {
                        Text("Valeur fixe moyenne").tag(false)
                        Text("Lancer le dé de vie").tag(true)
                    }
                    .pickerStyle(.segmented)
                    HStack {
                        Text(hpPreview)
                            .font(.subheadline.bold())
                            .foregroundStyle(R20.redLight)
                        Spacer()
                        Button("🎲 Lancer") {
                            rollHP = true
                            rolledHP = Int.random(in: 1...die)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(R20.red)
                    }
                }

                if Dnd5eCompendium.isAsiLevel(nextLevel) {
                    Section("3. Amélioration de caractéristiques (ASI — niv. \(nextLevel))") {
                        asiPicker("Premier +1", selection: $asi1)
                        asiPicker("Second +1", selection: $asi2)
                    }
                }

                Section("4. Capacités & sorts de classe (niv. \(nextLevel))") {
                    Text(LevelUpEngine.featuresPreview(className: className, subclass: subclass,
                                                       nextLevel: nextLevel, die: die))
                        .font(.footnote)
                    Toggle("Mettre à jour les emplacements de sorts selon la table D&D 5e", isOn: $updateSpellSlots)
                    Picker("Nouveau sort de la classe", selection: $newSpell) {
                        Text("Aucun nouveau sort ajouté").tag(RemoteSpell?.none)
                        ForEach(allowedSpells, id: \.self) { sp in
                            Text("\(sp.level == 0 ? "Tour" : "Niv.\(sp.level)") — \(sp.name)\(sp.school.isEmpty ? "" : " (\(sp.school))")")
                                .tag(RemoteSpell?.some(sp))
                        }
                    }
                }
            }
            .navigationTitle("⬆️ Niv. \(sheet.level) → Niv. \(nextLevel)")
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button(action: confirm) {
                    Text("Valider le niveau \(nextLevel)")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .tint(R20.red)
                .padding()
                .background(.bar)
            }
            .onAppear(perform: setup)
            .onChange(of: className) { _, _ in
                rolledHP = nil
                newSpell = nil
                subclass = subclassOptions.first ?? ""
            }
        }
    }

    private func asiPicker(_ title: String, selection: Binding<String>) -> some View {
        Picker(title, selection: selection) {
            Text("Aucune (+0)").tag("")
            ForEach(Array(CharacterSheet.abilityKeys.enumerated()), id: \.element) { i, key in
                Text("+1 \(CharacterSheet.abilityLabels[i]) (\(sheet.ability(key)))").tag(key)
            }
        }
    }

    private var hpPreview: String {
        let fixedGain = LevelUpEngine.hpGain(base: fixedBase, conMod: conMod)
        if let rolledHP {
            let rollGain = LevelUpEngine.hpGain(base: rolledHP, conMod: conMod)
            return "Fixe : +\(fixedGain) PV (d\(die)→\(fixedBase) \(CharacterSheet.signed(conMod)) CON)\nJet d\(die) : \(rolledHP) → +\(rollGain) PV"
        }
        return "Gain PV (d\(die)) : +\(fixedGain) PV (\(fixedBase) \(CharacterSheet.signed(conMod)) CON)"
    }

    private func setup() {
        guard !initialized else { return }
        initialized = true
        className = classOptions.first { $0.caseInsensitiveCompare(sheet.clazz) == .orderedSame }
            ?? classOptions.first ?? ""
        subclass = subclassOptions.first ?? ""
    }

    private func confirm() {
        let base: Int
        if rollHP {
            base = rolledHP ?? Int.random(in: 1...die)
        } else {
            base = fixedBase
        }
        let plan = LevelUpPlan(
            className: className,
            subclass: subclass,
            hpGain: LevelUpEngine.hpGain(base: base, conMod: conMod),
            asiAbilities: Dnd5eCompendium.isAsiLevel(nextLevel) ? [asi1, asi2].filter { !$0.isEmpty } : [],
            applyClassProficiencies: applyClassProficiencies,
            updateSpellSlots: updateSpellSlots,
            newSpell: newSpell
        )
        store.applyLevelUp(plan)
        dismiss()
    }
}
