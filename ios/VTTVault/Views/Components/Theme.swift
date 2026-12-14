import SwiftUI

// Portage de R20UiFactory.java : couleurs et composants visuels « feuille Roll20 ».

enum R20 {
    static let bgDark = Color(hex: 0x09090B)
    static let headerDark = Color(hex: 0x18181B)
    static let paper = Color(hex: 0xFAF9F6)
    static let card = Color.white
    static let red = Color(hex: 0x991B1B)
    static let redDark = Color(hex: 0x7F1D1D)
    static let redTint = Color(hex: 0xFEF2F2)
    static let redLight = Color(hex: 0xF87171)
    static let ink = Color(hex: 0x18181B)
    static let muted = Color(hex: 0x52525B)
    static let border = Color(hex: 0x3F3F46)
    static let borderLight = Color(hex: 0xD4D4D8)
    static let placeholder = Color(hex: 0xA1A1AA)
    static let zinc800 = Color(hex: 0x27272A)
    static let amber = Color(hex: 0xFCD34D)
    static let gold = Color(hex: 0xFBBF24)
    static let sky = Color(hex: 0x0369A1)
    static let greenDark = Color(hex: 0x14532D)
    static let greenTint = Color(hex: 0xDCFCE7)
    static let redSoft = Color(hex: 0xFEE2E2)
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}

// MARK: - Mode édition (équivalent du bouton « Édition : ON/OFF »)

private struct SheetEditableKey: EnvironmentKey {
    static let defaultValue = true
}

extension EnvironmentValues {
    var sheetEditable: Bool {
        get { self[SheetEditableKey.self] }
        set { self[SheetEditableKey.self] = newValue }
    }
}

// MARK: - Encadré de la fiche

struct R20Box<Content: View>: View {
    var title: String?
    @ViewBuilder var content: Content

    init(_ title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            content
            if let title {
                BoxFooter(title)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 8).fill(R20.card))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(R20.border, lineWidth: 1))
    }
}

struct BoxFooter: View {
    let title: String

    init(_ title: String) { self.title = title }

    var body: some View {
        VStack(spacing: 3) {
            Rectangle().fill(R20.borderLight).frame(height: 1)
            Text(title.uppercased())
                .font(.system(size: 10, weight: .bold))
                .tracking(0.5)
                .foregroundStyle(R20.border)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
        .padding(.top, 2)
    }
}

struct FieldLabel: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 9, weight: .bold))
            .foregroundStyle(R20.muted)
    }
}

// MARK: - Champs de saisie

/// Champ texte de la fiche : éditable en mode édition, simple texte sinon.
struct R20Field: View {
    let hint: String
    @Binding var text: String
    var multiline = false
    var font: Font = .system(size: 14)
    var color: Color = R20.ink
    var alignment: TextAlignment = .leading
    var numeric = false

    @Environment(\.sheetEditable) private var editable

    var body: some View {
        Group {
            if editable {
                if multiline {
                    TextField("", text: $text, prompt: prompt, axis: .vertical)
                        .lineLimit(2...)
                } else {
                    TextField("", text: $text, prompt: prompt)
                        .numericKeyboard(numeric)
                }
            } else {
                Text(text.isEmpty ? hint : text)
                    .foregroundStyle(text.isEmpty ? R20.placeholder : color)
                    .frame(maxWidth: .infinity, alignment: frameAlignment)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .font(font)
        .foregroundStyle(color)
        .multilineTextAlignment(alignment)
        .padding(4)
        .background(RoundedRectangle(cornerRadius: 4).fill(editable ? R20.redTint : .clear))
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(editable ? R20.red.opacity(0.7) : .clear, lineWidth: 1))
    }

    private var prompt: Text {
        Text(hint).foregroundStyle(R20.placeholder)
    }

    private var frameAlignment: Alignment {
        switch alignment {
        case .center: return .center
        case .trailing: return .trailing
        default: return .leading
        }
    }
}

/// Champ numérique : garde le texte saisi localement et ne pousse que les valeurs valides.
struct R20IntField: View {
    let hint: String
    @Binding var value: Int
    var range: ClosedRange<Int>? = nil
    var font: Font = .system(size: 14, weight: .bold)
    var color: Color = R20.ink
    var alignment: TextAlignment = .center
    var framed = true

    @Environment(\.sheetEditable) private var editable
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        Group {
            if editable {
                TextField("", text: $text, prompt: Text(hint).foregroundStyle(R20.placeholder))
                    .numericKeyboard(true)
                    .focused($focused)
                    .onAppear { text = String(value) }
                    .onChange(of: text) { _, newText in
                        guard let parsed = Int(newText.trimmingCharacters(in: .whitespaces)) else { return }
                        let clamped = range.map { min(max(parsed, $0.lowerBound), $0.upperBound) } ?? parsed
                        if clamped != value { value = clamped }
                    }
                    .onChange(of: value) { _, newValue in
                        if Int(text.trimmingCharacters(in: .whitespaces)) != newValue {
                            text = String(newValue)
                        }
                    }
                    .onChange(of: focused) { _, isFocused in
                        if !isFocused { text = String(value) }
                    }
            } else {
                Text(String(value))
                    .frame(maxWidth: .infinity)
            }
        }
        .font(font)
        .foregroundStyle(color)
        .multilineTextAlignment(alignment)
        .padding(framed ? 4 : 0)
        .background(RoundedRectangle(cornerRadius: 4).fill(editable && framed ? R20.redTint : .clear))
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(editable && framed ? R20.red.opacity(0.7) : .clear, lineWidth: 1))
    }
}

// MARK: - Boutons

struct PillButtonStyle: ButtonStyle {
    var fill: Color
    var text: Color
    var stroke: Color
    var font: Font = .system(size: 12, weight: .bold)

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(font)
            .foregroundStyle(text)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 8).fill(fill))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(stroke, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

extension ButtonStyle where Self == PillButtonStyle {
    static func pill(_ fill: Color, _ text: Color, _ stroke: Color) -> PillButtonStyle {
        PillButtonStyle(fill: fill, text: text, stroke: stroke)
    }
}

/// Bouton « + Ajouter … » en pointillés.
struct DashedAddButton: View {
    let title: String
    var color: Color = R20.red
    let action: () -> Void

    @Environment(\.sheetEditable) private var editable

    var body: some View {
        if editable {
            Button(action: action) {
                Text(title)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(color)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(color, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    )
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
    }
}

/// Bouton de suppression d'une ligne, visible uniquement en mode édition.
struct DeleteButton: View {
    let action: () -> Void

    @Environment(\.sheetEditable) private var editable

    var body: some View {
        if editable {
            Button(action: action) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(R20.muted)
                    .frame(width: 28, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Supprimer")
        }
    }
}

/// Case à cocher (jets de sauvegarde, sauvegardes contre la mort).
struct R20Checkbox: View {
    @Binding var isOn: Bool
    var label: String? = nil
    var tint: Color = R20.red

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: isOn ? "checkmark.square.fill" : "square")
                    .font(.system(size: 18))
                    .foregroundStyle(isOn ? tint : R20.muted)
                if let label {
                    Text(label)
                        .font(.system(size: 12))
                        .foregroundStyle(R20.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Pastille ronde avec une valeur (bonus de maîtrise, perception passive).
struct ValueCircle: View {
    let value: String
    var lineWidth: CGFloat = 1
    var size: CGFloat = 34

    var body: some View {
        Text(value)
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(R20.ink)
            .frame(width: size, height: size)
            .background(Circle().fill(Color(hex: 0xFAFAFA)))
            .overlay(Circle().stroke(R20.border, lineWidth: lineWidth))
    }
}
