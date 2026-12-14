import SwiftUI

/// Nom, inspiration, classe/niveau, historique et XP (buildIdentityHeaderBlock côté Android).
struct IdentityHeaderView: View {
    @Binding var c: CharacterSheet

    var body: some View {
        VStack(spacing: 8) {
            nameBox
            classBox
            metaBox
            xpBox
        }
    }

    private var nameBox: some View {
        R20Box {
            HStack(spacing: 8) {
                R20Field(hint: "Nom du personnage", text: $c.name,
                         font: .system(size: 20, weight: .bold, design: .serif))
                Button {
                    c.inspiration.toggle()
                } label: {
                    Image(systemName: "star.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(c.inspiration ? R20.ink : R20.placeholder)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(c.inspiration ? R20.gold : Color(hex: 0xF4F4F5)))
                        .overlay(Circle().stroke(c.inspiration ? Color(hex: 0xD97706) : R20.placeholder, lineWidth: 2))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(c.inspiration ? "Inspiration active" : "Inspiration inactive")
            }
            HStack(alignment: .firstTextBaseline) {
                FieldLabel("Nom du personnage")
                Spacer(minLength: 4)
                Text("\(CharacterSheet.tierLabel(c.level)) • Maîtrise \(CharacterSheet.signed(c.proficiencyBonus))")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(R20.red)
                    .multilineTextAlignment(.trailing)
            }
        }
    }

    private var classBox: some View {
        R20Box("Classe, sous-classe & niveau") {
            HStack(spacing: 6) {
                R20Field(hint: "Classe", text: $c.clazz, font: .system(size: 14, weight: .bold))
                Text("Niv.")
                    .font(.system(size: 11))
                    .foregroundStyle(R20.muted)
                R20IntField(hint: "1", value: $c.level, range: 1...20, color: R20.red)
                    .frame(width: 48)
            }
            R20Field(hint: "Sous-classe / Archétype...", text: $c.subclass,
                     font: .system(size: 12), color: R20.red)
        }
    }

    private var metaBox: some View {
        R20Box {
            Grid(horizontalSpacing: 6, verticalSpacing: 6) {
                GridRow {
                    labeled("Historique", $c.background)
                    labeled("Nom du joueur", $c.playerName)
                }
                GridRow {
                    labeled("Race", $c.race)
                    labeled("Alignement", $c.alignment)
                }
            }
        }
    }

    private func labeled(_ label: String, _ text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            R20Field(hint: label, text: text, font: .system(size: 13))
            FieldLabel(label)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var xpBox: some View {
        R20Box("Points d'expérience") {
            HStack(spacing: 6) {
                R20Field(hint: "0", text: $c.xp, font: .system(size: 14, weight: .bold), numeric: true)
                Text(xpNextLabel)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(R20.red)
            }
            ProgressView(value: xpProgress)
                .tint(R20.red)
        }
    }

    private var xpNextLabel: String {
        c.level >= 20 ? "Max" : " / \(CharacterSheet.xpTable[c.level + 1])"
    }

    private var xpProgress: Double {
        guard c.level < 20 else { return 1 }
        let floor = CharacterSheet.xpTable[c.level]
        let ceil = CharacterSheet.xpTable[c.level + 1]
        guard ceil > floor else { return 0 }
        return min(1, max(0, Double(c.xpValue - floor) / Double(ceil - floor)))
    }
}
