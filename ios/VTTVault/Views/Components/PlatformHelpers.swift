import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// Petits modificateurs spécifiques à iOS, regroupés ici.

extension View {
    /// Pavé numérique pour les champs de nombres.
    @ViewBuilder
    func numericKeyboard(_ enabled: Bool) -> some View {
        #if os(iOS)
        if enabled {
            self.keyboardType(.numberPad)
        } else {
            self.textInputAutocapitalization(.sentences)
        }
        #else
        self
        #endif
    }

    /// Bouton « OK » au-dessus du clavier (le pavé numérique n'a pas de touche Retour).
    @ViewBuilder
    func keyboardDoneButton() -> some View {
        #if os(iOS)
        self.toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("OK") { hideKeyboard() }
                    .fontWeight(.bold)
            }
        }
        #else
        self
        #endif
    }

    @ViewBuilder
    func hiddenNavigationBar() -> some View {
        #if os(iOS)
        self.toolbar(.hidden, for: .navigationBar)
        #else
        self
        #endif
    }

    @ViewBuilder
    func inlineNavigationTitle() -> some View {
        #if os(iOS)
        self.navigationBarTitleDisplayMode(.inline)
        #else
        self
        #endif
    }
}

@MainActor
func hideKeyboard() {
    #if canImport(UIKit)
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    #endif
}
