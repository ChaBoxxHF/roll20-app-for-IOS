import Foundation
import Observation

// Portage de DiceTrayDialog.java (logique de lancer, historique, avantage/désavantage).

enum RollMode: String, CaseIterable, Identifiable {
    case normal, advantage, disadvantage

    var id: String { rawValue }

    var label: String {
        switch self {
        case .normal: return "Normal"
        case .advantage: return "Av."
        case .disadvantage: return "Désav."
        }
    }
}

struct RollEntry: Identifiable, Equatable {
    enum Critical { case success, failure }

    let id = UUID()
    let label: String
    let total: Int
    let detail: String
    let critical: Critical?

    var line: String {
        let crit: String
        switch critical {
        case .success: crit = "  🎯 CRITIQUE !"
        case .failure: crit = "  💀 ÉCHEC CRITIQUE"
        case nil: crit = ""
        }
        return "• \(label) : \(total)\(detail.isEmpty ? "" : " (\(detail))")\(crit)"
    }
}

@MainActor
@Observable
final class DiceRoller {
    private static let maxHistory = 25

    private(set) var history: [RollEntry] = []
    var mode: RollMode = .normal
    var isPresented = false

    /// Lance un d20 + modificateur en tenant compte du mode (avantage / désavantage) et ouvre le plateau.
    func rollD20(_ label: String, mod: Int) {
        let r1 = Int.random(in: 1...20)
        let r2 = Int.random(in: 1...20)
        var chosen = r1
        var detail = "\(r1)"
        switch mode {
        case .advantage:
            chosen = max(r1, r2)
            detail = "max(\(r1), \(r2))"
        case .disadvantage:
            chosen = min(r1, r2)
            detail = "min(\(r1), \(r2))"
        case .normal:
            break
        }
        let critical: RollEntry.Critical? = chosen == 20 ? .success : (chosen == 1 ? .failure : nil)
        push(RollEntry(label: label, total: chosen + mod,
                       detail: "\(detail) \(CharacterSheet.signed(mod))", critical: critical))
        isPresented = true
    }

    func quickRoll(_ sides: Int) {
        let result = Int.random(in: 1...sides)
        push(RollEntry(label: "d\(sides)", total: result, detail: "", critical: nil))
    }

    func clear() {
        history.removeAll()
    }

    private func push(_ entry: RollEntry) {
        history.insert(entry, at: 0)
        if history.count > Self.maxHistory {
            history.removeLast(history.count - Self.maxHistory)
        }
    }
}
