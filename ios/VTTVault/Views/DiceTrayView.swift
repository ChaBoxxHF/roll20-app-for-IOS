import SwiftUI

/// Plateau de dés (DiceTrayDialog côté Android).
struct DiceTrayView: View {
    @Environment(DiceRoller.self) private var dice
    @Environment(\.dismiss) private var dismiss

    private let sides = [20, 12, 10, 8, 6, 4, 100]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 4)

    var body: some View {
        @Bindable var dice = dice
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("🎲 LANCEUR ROLL20")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(R20.redLight)
                Spacer()
                if !dice.history.isEmpty {
                    Button("Effacer") { dice.clear() }
                        .buttonStyle(.pill(R20.zinc800, R20.placeholder, R20.border))
                }
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.pill(R20.zinc800, .white, R20.border))
                .accessibilityLabel("Fermer")
            }

            Picker("Mode", selection: $dice.mode) {
                ForEach(RollMode.allCases) { mode in
                    Text(mode.label).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(sides, id: \.self) { s in
                    Button {
                        dice.quickRoll(s)
                    } label: {
                        Text("d\(s)")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.pill(R20.zinc800, .white, R20.border))
                }
            }

            if let latest = dice.history.first {
                latestResult(latest)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    if dice.history.isEmpty {
                        Text("Touchez une caractéristique, compétence, sauvegarde ou attaque sur la fiche pour lancer.")
                            .foregroundStyle(Color(hex: 0xE4E4E7))
                    } else {
                        ForEach(dice.history) { entry in
                            Text(entry.line)
                                .foregroundStyle(entry.critical == .success ? R20.amber
                                                 : (entry.critical == .failure ? R20.redLight : Color(hex: 0xE4E4E7)))
                        }
                    }
                }
                .font(.system(size: 13))
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(R20.headerDark)
        .sensoryFeedback(.impact(weight: .medium), trigger: dice.history.first?.id)
    }

    private func latestResult(_ entry: RollEntry) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Text("\(entry.total)")
                .font(.system(size: 40, weight: .heavy, design: .rounded))
                .foregroundStyle(entry.critical == .success ? R20.amber
                                 : (entry.critical == .failure ? R20.redLight : .white))
                .contentTransition(.numericText())
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.label)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                if !entry.detail.isEmpty {
                    Text(entry.detail)
                        .font(.system(size: 12))
                        .foregroundStyle(R20.placeholder)
                }
            }
            Spacer()
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 10).fill(R20.bgDark))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(R20.border, lineWidth: 1))
    }
}
