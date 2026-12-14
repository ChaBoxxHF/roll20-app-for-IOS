import SwiftUI

/// Onglet « Grimoire » : incantation, DD, emplacements de sorts et liste des sorts.
struct SpellsSectionView: View {
    @Binding var c: CharacterSheet
    @Environment(\.sheetEditable) private var editable

    private static let abilityChoices: [(key: String, label: String)] = [
        ("none", "Aucune"), ("int", "INT"), ("wis", "SAG"), ("cha", "CHA"),
    ]

    private let slotColumns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 3)

    var body: some View {
        VStack(spacing: 8) {
            castingBox
            slotsBox
            grimoireBox
        }
    }

    private var castingBox: some View {
        R20Box("Incantation & DD de sauvegarde") {
            R20Field(hint: "Classe d'incantation", text: $c.spellcastingClass, font: .system(size: 14, weight: .bold))
            Picker("Caractéristique d'incantation", selection: $c.spellAbility) {
                ForEach(Self.abilityChoices, id: \.key) { choice in
                    Text(choice.label).tag(choice.key)
                }
            }
            .pickerStyle(.segmented)
            HStack {
                Text("DD : \(c.spellSaveDC.map { "\($0)" } ?? "—")")
                    .frame(maxWidth: .infinity)
                Text("Attaque : \(c.spellAttackBonus.map { CharacterSheet.signed($0) } ?? "—")")
                    .frame(maxWidth: .infinity)
            }
            .font(.system(size: 16, weight: .bold))
            .foregroundStyle(R20.red)
            .padding(.top, 4)
        }
    }

    private var slotsBox: some View {
        R20Box("Emplacements de sorts (Utilisés / Max)") {
            LazyVGrid(columns: slotColumns, spacing: 4) {
                ForEach(0..<9, id: \.self) { i in
                    VStack(spacing: 2) {
                        Text("NIV. \(i + 1)")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(R20.muted)
                        HStack(spacing: 2) {
                            R20IntField(hint: "0", value: $c.spellSlotsUsed[i], range: 0...99,
                                        font: .system(size: 14, weight: .bold), color: R20.red)
                            Text("/").foregroundStyle(R20.muted)
                            R20IntField(hint: "0", value: $c.spellSlotsMax[i], range: 0...99)
                        }
                    }
                    .padding(4)
                    .background(RoundedRectangle(cornerRadius: 6).fill(Color(hex: 0xFAFAFA)))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(R20.borderLight, lineWidth: 1))
                }
            }
        }
    }

    private var grimoireBox: some View {
        R20Box("Grimoire & Tours de magie") {
            ForEach($c.spells) { $spell in
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        levelBadge($spell.level)
                        R20Field(hint: "Nom du sort", text: $spell.name, font: .system(size: 14, weight: .bold))
                        DeleteButton { c.spells.removeAll { $0.id == spell.id } }
                    }
                    if editable {
                        R20Field(hint: "École", text: $spell.school, font: .system(size: 12), color: R20.red)
                    } else if !spell.school.isEmpty {
                        Text(spell.school)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(R20.red)
                            .padding(.horizontal, 4)
                    }
                    R20Field(hint: "Portée, durée, dégâts...", text: $spell.notes, multiline: true,
                             font: .system(size: 12), color: R20.muted)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0xFAFAFA)))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(R20.borderLight, lineWidth: 1))
            }
            DashedAddButton(title: "+ Ajouter un sort ou tour de magie") {
                c.spells.append(SpellItem(1, "Nouveau sort", "Évocation", ""))
            }
        }
    }

    @ViewBuilder
    private func levelBadge(_ level: Binding<Int>) -> some View {
        let text = Text(level.wrappedValue == 0 ? "Tour" : "Niv.\(level.wrappedValue)")
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(R20.red)
        if editable {
            Menu {
                Picker("Niveau du sort", selection: level) {
                    Text("Tour de magie").tag(0)
                    ForEach(1...9, id: \.self) { Text("Niveau \($0)").tag($0) }
                }
            } label: {
                HStack(spacing: 2) {
                    text
                    Image(systemName: "chevron.down")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(R20.red)
                }
            }
        } else {
            text
        }
    }
}
