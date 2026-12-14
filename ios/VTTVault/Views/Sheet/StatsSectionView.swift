import SwiftUI

/// Onglet « Stats » : caractéristiques, maîtrise, sauvegardes, compétences, perception passive.
struct StatsSectionView: View {
    @Binding var c: CharacterSheet
    @Environment(DiceRoller.self) private var dice

    private let threeColumns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 3)
    private let twoColumns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 2)

    var body: some View {
        VStack(spacing: 8) {
            abilitiesGrid
            proficiencyBox
            savesBox
            skillsBox
            passiveBox
            R20Box("Autres maîtrises et langues") {
                R20Field(hint: "ARMURE / ARME / OUTIL / LANGUE...", text: $c.proficiencies,
                         multiline: true, font: .system(size: 13))
            }
        }
    }

    // MARK: Caractéristiques

    private var abilitiesGrid: some View {
        LazyVGrid(columns: threeColumns, spacing: 6) {
            ForEach(Array(CharacterSheet.abilityKeys.enumerated()), id: \.element) { index, key in
                let label = CharacterSheet.abilityLabels[index]
                AbilityCard(
                    label: label,
                    score: Binding(get: { c.ability(key) }, set: { c.setAbility(key, $0) }),
                    mod: c.abilityMod(key),
                    onRoll: { dice.rollD20("Test \(label)", mod: c.abilityMod(key)) }
                )
            }
        }
    }

    private var proficiencyBox: some View {
        R20Box {
            HStack(spacing: 10) {
                ValueCircle(value: CharacterSheet.signed(c.proficiencyBonus), size: 32)
                Text("BONUS DE MAÎTRISE")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(R20.border)
            }
        }
    }

    // MARK: Jets de sauvegarde

    private var savesBox: some View {
        R20Box("Jets de sauvegarde") {
            LazyVGrid(columns: twoColumns, alignment: .leading, spacing: 6) {
                ForEach(Array(CharacterSheet.abilityKeys.enumerated()), id: \.element) { index, key in
                    let label = CharacterSheet.abilityLabels[index]
                    HStack(spacing: 4) {
                        R20Checkbox(
                            isOn: Binding(get: { c.isSaveProficient(key) }, set: { c.saveProfs[key] = $0 }),
                            label: String(label.prefix(1)) + label.dropFirst().lowercased()
                        )
                        Spacer(minLength: 2)
                        Button {
                            dice.rollD20("Sauvegarde \(label)", mod: c.saveTotal(key))
                        } label: {
                            Text(CharacterSheet.signed(c.saveTotal(key)))
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(R20.ink)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: Compétences

    private var skillsBox: some View {
        R20Box("Compétences (○ / ● / ★★)") {
            VStack(spacing: 0) {
                ForEach(CharacterSheet.skills) { skill in
                    SkillRow(
                        skill: skill,
                        rank: c.skillRank(skill.key),
                        total: c.skillTotal(skill),
                        onCycleRank: { c.skillProfs[skill.key] = (c.skillRank(skill.key) + 1) % 3 },
                        onRoll: { dice.rollD20(skill.label, mod: c.skillTotal(skill)) }
                    )
                }
            }
        }
    }

    private var passiveBox: some View {
        R20Box {
            HStack(spacing: 10) {
                ValueCircle(value: "\(c.passivePerception)", lineWidth: 2)
                Text("SAGESSE PASSIVE (PERCEPTION)")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(R20.border)
            }
        }
    }
}

private struct AbilityCard: View {
    let label: String
    @Binding var score: Int
    let mod: Int
    let onRoll: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 2) {
                Button(action: onRoll) {
                    Text(label)
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(R20.border)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .buttonStyle(.plain)
                R20IntField(hint: "10", value: $score, range: 1...30,
                            font: .system(size: 22, weight: .bold), framed: false)
            }
            .padding(.top, 6)
            .padding(.bottom, 18)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 10).fill(R20.card))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(R20.zinc800, lineWidth: 1))
            .padding(.bottom, 10)

            Button(action: onRoll) {
                Text(CharacterSheet.signed(mod))
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(R20.ink)
                    .frame(width: 48, height: 24)
                    .background(Capsule().fill(R20.card))
                    .overlay(Capsule().stroke(R20.zinc800, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Lancer un test de \(label.lowercased())")
        }
    }
}

private struct SkillRow: View {
    let skill: SkillMeta
    let rank: Int
    let total: Int
    let onCycleRank: () -> Void
    let onRoll: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Button(action: onCycleRank) {
                Text(rank == 2 ? "★★" : (rank == 1 ? "●" : "○"))
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(rank > 0 ? R20.red : R20.muted)
                    .frame(width: 34, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Maîtrise de \(skill.label)")

            Button(action: onRoll) {
                HStack {
                    Text("\(skill.label) (\(skill.abilityShort))")
                        .font(.system(size: 13))
                        .foregroundStyle(R20.ink)
                    Spacer()
                    Text(CharacterSheet.signed(total))
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(R20.ink)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 1)
    }
}
