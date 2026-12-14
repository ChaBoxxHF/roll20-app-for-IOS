import SwiftUI

/// Onglet « Combat » : CA, initiative, vitesse, PV, dés de vie, sauvegardes contre la mort, attaques, équipement.
struct CombatSectionView: View {
    @Binding var c: CharacterSheet
    @Environment(DiceRoller.self) private var dice
    @Environment(\.sheetEditable) private var editable

    private static let coinDefs: [(key: String, label: String)] = [
        ("cp", "PC"), ("sp", "PA"), ("ep", "PE"), ("gp", "PO"), ("pp", "PP"),
    ]

    var body: some View {
        VStack(spacing: 8) {
            topRow
            hpBox
            HStack(alignment: .top, spacing: 6) {
                hitDiceBox
                deathSavesBox
            }
            attacksBox
            equipmentBox
        }
    }

    // MARK: CA / Initiative / Vitesse

    private var topRow: some View {
        HStack(alignment: .top, spacing: 6) {
            VStack(spacing: 2) {
                R20IntField(hint: "10", value: $c.ac, font: .system(size: 22, weight: .bold), framed: false)
                Text("CLASSE D'ARMURE")
                    .font(.system(size: 8.5, weight: .bold))
                    .foregroundStyle(R20.muted)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 6)
            .padding(.top, 8)
            .padding(.bottom, 14)
            .frame(maxWidth: .infinity, minHeight: 86)
            .background(shield.fill(R20.card))
            .overlay(shield.stroke(R20.zinc800, lineWidth: 2))

            R20Box("Initiative 🎲") {
                Button {
                    dice.rollD20("Initiative", mod: c.initiative)
                } label: {
                    Text(CharacterSheet.signed(c.initiative))
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(R20.ink)
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            R20Box("Vitesse") {
                R20Field(hint: "9 m", text: $c.speed, font: .system(size: 17, weight: .bold), alignment: .center)
                    .frame(minHeight: 34)
            }
        }
    }

    private var shield: UnevenRoundedRectangle {
        UnevenRoundedRectangle(topLeadingRadius: 12, bottomLeadingRadius: 26,
                               bottomTrailingRadius: 26, topTrailingRadius: 12)
    }

    // MARK: Points de vie

    private var hpBox: some View {
        R20Box("Points de vie actuels") {
            HStack {
                FieldLabel("Points de vie max")
                Spacer()
                R20IntField(hint: "10", value: $c.hpMax, range: 0...9999, alignment: .trailing)
                    .frame(width: 72)
            }
            HStack(spacing: 8) {
                Button("-1") { adjustHP(-1) }
                    .buttonStyle(.pill(R20.redSoft, R20.redDark, Color(hex: 0xFCA5A5)))
                R20IntField(hint: "10", value: $c.hpCurrent, range: 0...9999,
                            font: .system(size: 28, weight: .bold))
                Button("+1") { adjustHP(1) }
                    .buttonStyle(.pill(R20.greenTint, R20.greenDark, Color(hex: 0x86EFAC)))
            }
            ProgressView(value: hpRatio)
                .tint(hpColor)
            HStack {
                FieldLabel("Points de vie temporaires")
                Spacer()
                R20IntField(hint: "0", value: $c.hpTemp, range: 0...9999, color: R20.sky, alignment: .trailing)
                    .frame(width: 72)
            }
        }
    }

    private func adjustHP(_ delta: Int) {
        c.hpCurrent = max(0, min(c.hpMax, c.hpCurrent + delta))
    }

    private var hpRatio: Double {
        c.hpMax > 0 ? min(1, max(0, Double(c.hpCurrent) / Double(c.hpMax))) : 0
    }

    private var hpColor: Color {
        switch hpRatio {
        case 0.5...: return Color(hex: 0x16A34A)
        case 0.25..<0.5: return Color(hex: 0xD97706)
        default: return R20.red
        }
    }

    // MARK: Dés de vie & sauvegardes contre la mort

    private var hitDiceBox: some View {
        R20Box("Dés de vie") {
            R20Field(hint: "Total (ex: 3d8)", text: $c.hitDiceTotal, font: .system(size: 12))
            R20Field(hint: "3", text: $c.hitDiceCurrent, font: .system(size: 17, weight: .bold), alignment: .center)
        }
    }

    private var deathSavesBox: some View {
        R20Box("Sauvegardes mort") {
            deathRow("SUCCÈS", $c.deathSuccess, tint: Color(hex: 0x16A34A))
            deathRow("ÉCHECS", $c.deathFail, tint: R20.red)
        }
    }

    private func deathRow(_ label: String, _ values: Binding<[Bool]>, tint: Color) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(R20.ink)
                .frame(width: 48, alignment: .leading)
            ForEach(0..<3, id: \.self) { i in
                R20Checkbox(isOn: values[i], tint: tint)
            }
        }
    }

    // MARK: Attaques

    private var attacksBox: some View {
        R20Box("Attaques et incantations") {
            ForEach($c.attacks) { $atk in
                VStack(spacing: 4) {
                    HStack(spacing: 6) {
                        R20Field(hint: "Nom", text: $atk.name, font: .system(size: 14, weight: .bold))
                        Button {
                            dice.rollD20("Attaque : \(atk.name)", mod: atk.numericBonus)
                        } label: {
                            Text(atk.bonus.isEmpty ? "+0" : atk.bonus)
                                .lineLimit(1)
                        }
                        .buttonStyle(.pill(R20.redTint, R20.red, Color(hex: 0xFCA5A5)))
                        .accessibilityLabel("Lancer l'attaque \(atk.name)")
                        DeleteButton { c.attacks.removeAll { $0.id == atk.id } }
                    }
                    HStack(spacing: 6) {
                        if editable {
                            R20Field(hint: "Bonus", text: $atk.bonus, font: .system(size: 12), alignment: .center)
                                .frame(width: 64)
                        }
                        R20Field(hint: "Dégâts", text: $atk.damage, font: .system(size: 13), color: R20.muted)
                    }
                }
                .padding(.vertical, 3)
                if atk.id != c.attacks.last?.id {
                    Divider()
                }
            }
            DashedAddButton(title: "+ Ajouter une attaque") {
                c.attacks.append(AttackItem("Nouvelle attaque", "+2", "1d6"))
            }
        }
    }

    // MARK: Équipement

    private var equipmentBox: some View {
        R20Box("Équipement") {
            HStack(spacing: 4) {
                ForEach(Self.coinDefs, id: \.key) { coin in
                    VStack(spacing: 2) {
                        Text(coin.label)
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(R20.redDark)
                        R20IntField(
                            hint: "0",
                            value: Binding(get: { c.coins[coin.key] ?? 0 }, set: { c.coins[coin.key] = $0 }),
                            range: 0...9_999_999,
                            font: .system(size: 12, weight: .bold),
                            framed: false
                        )
                    }
                    .padding(4)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 6).fill(Color(hex: 0xFAFAFA)))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(R20.placeholder, lineWidth: 1))
                }
            }
            .padding(.bottom, 4)

            ForEach($c.equipment) { $item in
                HStack(spacing: 6) {
                    R20IntField(hint: "1", value: $item.qty, range: 0...99_999)
                        .frame(width: 52)
                    R20Field(hint: "Objet", text: $item.name, font: .system(size: 13))
                    DeleteButton { c.equipment.removeAll { $0.id == item.id } }
                }
            }
            DashedAddButton(title: "+ Ajouter un objet", color: R20.border) {
                c.equipment.append(EquipmentItem("Nouvel objet", 1))
            }
        }
    }
}
