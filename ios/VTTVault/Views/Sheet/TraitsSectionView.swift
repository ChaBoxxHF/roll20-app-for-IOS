import SwiftUI

/// Onglet « Bio & Traits » : personnalité, capacités, apparence et histoire.
struct TraitsSectionView: View {
    @Binding var c: CharacterSheet

    var body: some View {
        VStack(spacing: 8) {
            rpCard("Traits de personnalité", $c.traits)
            rpCard("Idéaux", $c.ideals)
            rpCard("Liens", $c.bonds)
            rpCard("Défauts", $c.flaws)
            featuresBox
            rpCard("Apparence & Allure du personnage", $c.appearance)
            rpCard("Histoire & Notes de campagne", $c.backstory)
        }
    }

    private func rpCard(_ title: String, _ text: Binding<String>) -> some View {
        R20Box(title) {
            R20Field(hint: "\(title)...", text: text, multiline: true, font: .system(size: 13))
        }
    }

    private var featuresBox: some View {
        R20Box("Capacités et traits") {
            ForEach($c.features) { $feature in
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top, spacing: 6) {
                        R20Field(hint: "Nom", text: $feature.name, font: .system(size: 14, weight: .bold))
                        R20Field(hint: "Source", text: $feature.source, font: .system(size: 11),
                                 color: R20.red, alignment: .trailing)
                            .frame(maxWidth: 120)
                        DeleteButton { c.features.removeAll { $0.id == feature.id } }
                    }
                    R20Field(hint: "Description", text: $feature.desc, multiline: true,
                             font: .system(size: 12), color: R20.muted)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0xFAFAFA)))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(R20.borderLight, lineWidth: 1))
            }
            DashedAddButton(title: "+ Ajouter une capacité / trait") {
                c.features.append(FeatureItem("Nouvelle capacité", "Classe", ""))
            }
        }
    }
}
