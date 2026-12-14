import SwiftUI

/// Base de connaissances D&D 5e : liste des classes, résumé et application à la fiche.
struct CompendiumView: View {
    @Environment(CharacterStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(store.compendium.classNames, id: \.self) { name in
                NavigationLink(value: name) {
                    HStack {
                        Text(name)
                        Spacer()
                        if let def = Dnd5eCompendium.classDef(name) {
                            Text("d\(def.hitDieSides)")
                                .font(.caption.bold())
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("📚 Compendium D&D 5e")
            .inlineNavigationTitle()
            .navigationDestination(for: String.self) { name in
                ClassDetailView(className: name) {
                    store.applyClass(name)
                    dismiss()
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
        }
    }
}

private struct ClassDetailView: View {
    let className: String
    let onApply: () -> Void

    var body: some View {
        ScrollView {
            Text(Dnd5eCompendium.summary(forClass: className))
                .font(.system(size: 14))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .textSelection(.enabled)
        }
        .navigationTitle(className)
        .inlineNavigationTitle()
        .safeAreaInset(edge: .bottom) {
            Button(action: onApply) {
                Text("Appliquer cette classe")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .tint(R20.red)
            .padding()
            .background(.bar)
        }
    }
}
