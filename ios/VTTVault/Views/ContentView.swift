import SwiftUI
import UniformTypeIdentifiers

enum SheetTab: String, CaseIterable, Identifiable {
    case stats, combat, traits, spells

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .stats: return "📊"
        case .combat: return "⚔️"
        case .traits: return "📜"
        case .spells: return "✨"
        }
    }

    var title: String {
        switch self {
        case .stats: return "Stats"
        case .combat: return "Combat"
        case .traits: return "Bio & Traits"
        case .spells: return "Grimoire"
        }
    }
}

/// Écran principal (MainActivity côté Android).
struct ContentView: View {
    @Environment(CharacterStore.self) private var store
    @Environment(DiceRoller.self) private var dice
    @Environment(\.scenePhase) private var scenePhase

    @State private var tab: SheetTab = .stats
    @State private var isEditMode = true
    @State private var showImporter = false
    @State private var showExporter = false
    @State private var exportDocument: JSONFileDocument?
    @State private var showCompendium = false
    @State private var showLevelUp = false
    @State private var longRestMessage: String?
    @State private var showDeleteConfirm = false

    var body: some View {
        @Bindable var store = store
        @Bindable var dice = dice

        NavigationStack {
            VStack(spacing: 0) {
                header
                ScrollViewReader { proxy in
                    ScrollView {
                        sheetContent($store.current)
                            .id("top")
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onChange(of: tab) { _, _ in proxy.scrollTo("top", anchor: .top) }
                }
                bottomBar
            }
            .background(R20.bgDark.ignoresSafeArea())
            .hiddenNavigationBar()
            .keyboardDoneButton()
        }
        .environment(\.sheetEditable, isEditMode)
        .overlay(alignment: .bottom) { toast }
        .animation(.easeInOut(duration: 0.25), value: store.toastMessage)
        .sheet(isPresented: $dice.isPresented) {
            DiceTrayView()
                .presentationDetents([.medium, .large])
                .presentationBackgroundInteraction(.enabled(upThrough: .medium))
                .presentationBackground(R20.headerDark)
        }
        .sheet(isPresented: $showCompendium) {
            CompendiumView()
        }
        .sheet(isPresented: $showLevelUp) {
            LevelUpView()
        }
        .alert("🏕️ Repos long — Montée de niveau",
               isPresented: Binding(get: { longRestMessage != nil }, set: { if !$0 { longRestMessage = nil } }),
               presenting: longRestMessage) { _ in
            Button("Monter de niveau") { showLevelUp = true }
            Button("Pas maintenant", role: .cancel) {}
        } message: { message in
            Text(message)
        }
        .confirmationDialog("Supprimer « \(store.current.name) » ?", isPresented: $showDeleteConfirm,
                            titleVisibility: .visible) {
            Button("Supprimer la fiche", role: .destructive) { store.deleteCurrent() }
            Button("Annuler", role: .cancel) {}
        } message: {
            Text("Cette action est définitive. Pensez à exporter la fiche en JSON si vous voulez la garder.")
        }
        .fileImporter(isPresented: $showImporter,
                      allowedContentTypes: [.json, .plainText, .text, .data]) { result in
            switch result {
            case .success(let url): store.importFile(at: url)
            case .failure: store.toast("Erreur d'importation")
            }
        }
        .fileExporter(isPresented: $showExporter, document: exportDocument,
                      contentType: .json, defaultFilename: store.exportFilename) { result in
            switch result {
            case .success: store.toast("Fiche exportée en JSON")
            case .failure: store.toast("Erreur d'exportation")
            }
        }
        .task {
            await store.syncCompendium(silent: true)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { hideKeyboard() }
        }
    }

    // MARK: - Fiche

    @ViewBuilder
    private func sheetContent(_ c: Binding<CharacterSheet>) -> some View {
        VStack(spacing: 8) {
            IdentityHeaderView(c: c)
            switch tab {
            case .stats: StatsSectionView(c: c)
            case .combat: CombatSectionView(c: c)
            case .traits: TraitsSectionView(c: c)
            case .spells: SpellsSectionView(c: c)
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14).fill(R20.paper))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(R20.zinc800, lineWidth: 2))
        .environment(\.colorScheme, .light)
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, 16)
    }

    // MARK: - En-tête

    private var header: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Text("⬡")
                    .font(.system(size: 16))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(RoundedRectangle(cornerRadius: 8).fill(R20.red))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(hex: 0xDC2626), lineWidth: 1))
                VStack(alignment: .leading, spacing: 0) {
                    Text("VTT Vault")
                        .font(.system(size: 16, weight: .bold, design: .serif))
                        .foregroundStyle(.white)
                    Text("ROLL20 D&D 5e")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Color(hex: 0xFCA5A5))
                }
                Spacer()
                Button(isEditMode ? "Édition : ON" : "Édition : OFF") {
                    hideKeyboard()
                    isEditMode.toggle()
                }
                .buttonStyle(.pill(Color(hex: 0x451A03), R20.amber, Color(hex: 0xB45309)))
                actionsMenu
            }

            HStack(spacing: 6) {
                characterPicker
                Button("Importer") { showImporter = true }
                    .buttonStyle(.pill(R20.red, .white, Color(hex: 0xDC2626)))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(R20.headerDark)
    }

    private var characterPicker: some View {
        Menu {
            ForEach(store.characters) { c in
                Button {
                    store.select(id: c.id)
                } label: {
                    if c.id == store.current.id {
                        Label("\(c.name) (Niv. \(c.level))", systemImage: "checkmark")
                    } else {
                        Text("\(c.name) (Niv. \(c.level))")
                    }
                }
            }
        } label: {
            HStack {
                Text("\(store.current.name) (Niv. \(store.current.level))")
                    .lineLimit(1)
                Spacer(minLength: 4)
                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 11, weight: .bold))
            }
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .frame(height: 34)
            .background(RoundedRectangle(cornerRadius: 8).fill(R20.zinc800))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(R20.border, lineWidth: 1))
        }
    }

    private var actionsMenu: some View {
        Menu {
            Section {
                Button("📚 Compendium D&D 5e (Classes & Capacités)") { showCompendium = true }
                Button(store.isSyncing ? "🌐 Synchronisation en cours…" : "🌐 Synchroniser Open5e (Classes, Races & Sorts)") {
                    Task { await store.syncCompendium(silent: false) }
                }
                .disabled(store.isSyncing)
            }
            Section("Personnages") {
                Button("🔮 Charger Esy Allah Lekalbar (PDF)") { store.load(.esyPreset()) }
                Button("⚔️ Charger Zurvek Voidcarve (PDF)") { store.load(.zurvekPreset()) }
                Button("✨ Charger Maelor (PDF)") { store.load(.maelorPreset()) }
                Button("📄 Nouvelle fiche vierge") { store.newBlankCharacter() }
                Button("💾 Exporter la fiche en JSON") {
                    exportDocument = JSONFileDocument(data: store.current.prettyJSONData())
                    showExporter = true
                }
            }
            Section("Repos") {
                Button("☕ Repos court") { store.shortRest() }
                Button("🏕️ Repos long (avec montée de niveau)") { longRest() }
            }
            Section {
                Button("🗑️ Supprimer cette fiche", role: .destructive) { showDeleteConfirm = true }
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 34, height: 30)
                .background(RoundedRectangle(cornerRadius: 8).fill(R20.zinc800))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(R20.border, lineWidth: 1))
        }
        .accessibilityLabel("Actions VTT Vault")
    }

    private func longRest() {
        longRestMessage = store.performLongRest()
    }

    // MARK: - Barre de navigation du bas

    private var bottomBar: some View {
        HStack(spacing: 4) {
            ForEach(SheetTab.allCases) { t in
                Button {
                    tab = t
                } label: {
                    VStack(spacing: 2) {
                        Text(t.icon)
                        Text(t.title)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(tab == t ? R20.redLight : R20.placeholder)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 8).fill(tab == t ? R20.headerDark : .clear))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(tab == t ? R20.border : .clear, lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            Button {
                dice.isPresented = true
            } label: {
                VStack(spacing: 2) {
                    Text("🎲")
                    Text("Dés")
                }
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(R20.amber)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(RoundedRectangle(cornerRadius: 8).fill(R20.zinc800))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(hex: 0xB45309), lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 6)
        .background(R20.bgDark)
    }

    // MARK: - Notification

    @ViewBuilder
    private var toast: some View {
        if let message = store.toastMessage {
            Text(message)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Capsule().fill(R20.zinc800.opacity(0.95)))
                .overlay(Capsule().stroke(R20.border, lineWidth: 1))
                .padding(.horizontal, 24)
                .padding(.bottom, 90)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .allowsHitTesting(false)
        }
    }
}

/// Document JSON pour l'export via le sélecteur de fichiers.
struct JSONFileDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }

    var data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
