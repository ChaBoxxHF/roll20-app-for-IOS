import Foundation
import Observation

/// État principal de l'appli : liste des fiches, fiche active, compendium et notifications.
/// Remplace la gestion d'état de MainActivity.java (SharedPreferences → UserDefaults).
@MainActor
@Observable
final class CharacterStore {

    private static let keyCharacters = "saved_characters_v2"
    private static let keyActive = "active_character_id_v2"

    private(set) var characters: [CharacterSheet] = []

    private var storedCurrent: CharacterSheet

    /// Fiche affichée. Chaque modification est enregistrée automatiquement.
    var current: CharacterSheet {
        get { storedCurrent }
        set {
            guard newValue != storedCurrent else { return }
            storedCurrent = newValue
            persist()
        }
    }

    var compendium: CompendiumBundle
    private(set) var isSyncing = false
    private(set) var toastMessage: String?

    @ObservationIgnored private var toastTask: Task<Void, Never>?
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let loaded = Self.loadCharacters(from: defaults)
        let activeID = defaults.string(forKey: Self.keyActive)
        characters = loaded
        storedCurrent = loaded.first(where: { $0.id == activeID }) ?? loaded.first ?? .esyPreset()
        compendium = OnlineCompendium.loadCachedOrFallback()
        persist()
    }

    static var presets: [CharacterSheet] {
        [.esyPreset(), .zurvekPreset(), .maelorPreset()]
    }

    // MARK: - Sélection & gestion des fiches

    func select(id: String) {
        guard id != current.id, let found = characters.first(where: { $0.id == id }) else { return }
        current = found
    }

    /// Charge une fiche (preset, nouvelle fiche, import) et l'enregistre.
    func load(_ sheet: CharacterSheet) {
        current = sheet
        persist()
    }

    func newBlankCharacter() {
        load(CharacterSheet(id: CharacterSheet.newID()))
    }

    func deleteCurrent() {
        let name = current.name
        characters.removeAll { $0.id == current.id }
        if characters.isEmpty {
            characters = Self.presets
        }
        current = characters[0]
        persist()
        toast("Fiche « \(name) » supprimée")
    }

    // MARK: - Actions de jeu

    func shortRest() {
        toast("Repos court : dépensez vos dés de vie.")
    }

    /// Effectue le repos long. Renvoie le message proposant la montée de niveau, ou nil au niveau 20.
    func performLongRest() -> String? {
        current.applyLongRest()
        if current.level >= 20 {
            toast("Repos long terminé ! (Niveau max 20 atteint)")
            return nil
        }
        let xp = current.xpValue
        let needed = CharacterSheet.xpTable[current.level + 1]
        let next = current.level + 1
        if xp >= needed {
            return "Repos long terminé ! Vous avez atteint \(xp) / \(needed) XP : voulez-vous monter au niveau \(next) maintenant ?"
        }
        return "Repos long terminé ! (XP actuel : \(xp) / \(needed) XP pour le niveau \(next)). Voulez-vous effectuer une montée de niveau durant ce repos long ?"
    }

    func applyLevelUp(_ plan: LevelUpPlan) {
        var sheet = current
        LevelUpEngine.apply(plan, to: &sheet, bundle: compendium)
        current = sheet
        toast("\(sheet.name) passe niveau \(sheet.level) (+\(plan.hpGain) PV) !")
    }

    func applyClass(_ className: String) {
        var sheet = current
        LevelUpEngine.applyClass(className, to: &sheet)
        current = sheet
        toast("Classe « \(className) » appliquée")
    }

    // MARK: - Compendium en ligne

    func syncCompendium(silent: Bool) async {
        guard !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }
        let result = await OnlineCompendium.syncFromOpen5e()
        if result.successCount > 0 {
            compendium = result.bundle
            if !silent {
                toast("Synchronisé : \(result.bundle.classNames.count) classes, \(result.bundle.races.count) races, \(result.bundle.spells.count) sorts")
            }
        } else if !silent {
            toast("Sync impossible (\(result.lastError ?? "erreur")) — cache conservé")
        }
    }

    // MARK: - Import / export

    func importFile(at url: URL) {
        let hasAccess = url.startAccessingSecurityScopedResource()
        defer { if hasAccess { url.stopAccessingSecurityScopedResource() } }

        guard let data = try? Data(contentsOf: url),
              let text = String(data: data, encoding: .utf8) else {
            toast("Erreur d'importation")
            return
        }
        importText(text)
    }

    func importText(_ rawText: String) {
        let raw = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        if raw.hasPrefix("{") {
            guard let obj = (try? JSONSerialization.jsonObject(with: Data(raw.utf8))) as? [String: Any] else {
                toast("Erreur d'importation")
                return
            }
            var imported = CharacterSheet.fromJSON(obj)
            imported.id = CharacterSheet.newID(prefix: "import")
            load(imported)
            toast("Fiche « \(imported.name) » importée")
        } else {
            var blank = CharacterSheet(id: CharacterSheet.newID(prefix: "import"))
            blank.backstory = String(raw.prefix(4000))
            load(blank)
            toast("Texte importé dans l'historique")
        }
    }

    var exportFilename: String {
        current.name.split(whereSeparator: { $0.isWhitespace }).joined(separator: "_")
    }

    // MARK: - Notifications (équivalent des Toast Android)

    func toast(_ message: String) {
        toastMessage = message
        toastTask?.cancel()
        toastTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2.5))
            guard !Task.isCancelled else { return }
            self?.toastMessage = nil
        }
    }

    // MARK: - Persistance

    private func persist() {
        if let idx = characters.firstIndex(where: { $0.id == current.id }) {
            characters[idx] = current
        } else {
            characters.append(current)
        }
        let array = characters.map { $0.toJSON() }
        if let data = try? JSONSerialization.data(withJSONObject: array),
           let json = String(data: data, encoding: .utf8) {
            defaults.set(json, forKey: Self.keyCharacters)
        }
        defaults.set(current.id, forKey: Self.keyActive)
    }

    private static func loadCharacters(from defaults: UserDefaults) -> [CharacterSheet] {
        var result: [CharacterSheet] = []
        if let raw = defaults.string(forKey: keyCharacters),
           let array = (try? JSONSerialization.jsonObject(with: Data(raw.utf8))) as? [Any] {
            result = array.compactMap { $0 as? [String: Any] }.map(CharacterSheet.fromJSON)
        }
        for preset in presets where !result.contains(where: { $0.id == preset.id }) {
            result.append(preset)
        }
        return result
    }
}
