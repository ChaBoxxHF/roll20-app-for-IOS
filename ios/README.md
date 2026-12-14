# VTT Vault — version iOS

Portage natif **SwiftUI** de l'application Android (`app/`), fiche de personnage D&D 5e façon Roll20.

## Fonctionnalités (identiques à Android)

- 4 onglets : **Stats**, **Combat**, **Bio & Traits**, **Grimoire** + plateau de **dés** (normal / avantage / désavantage)
- Toucher une caractéristique, sauvegarde, compétence, initiative ou attaque lance le d20 avec le bon modificateur
- Plusieurs fiches enregistrées automatiquement sur l'appareil, sélecteur de personnage
- Personnages prédéfinis : Esy Allah Lekalbar, Zurvek Voidcarve, Maelor
- Compendium D&D 5e (15 classes) avec « Appliquer cette classe »
- Synchronisation **Open5e** (classes, races, sorts) avec cache hors ligne
- Repos court / long, assistant de **montée de niveau** (PV fixe ou lancé, ASI, capacités, emplacements de sorts, nouveau sort)
- **Import / export JSON** : même format que l'appli Android, les fiches passent d'un téléphone à l'autre

Petits ajouts propres à iOS : suppression d'une fiche, niveau des sorts modifiable, école de sort séparée des notes,
boutons d'ajout/suppression masqués quand « Édition : OFF », sauvegardes contre la mort conservées.

## Installer l'app sur un iPhone (avec un Mac)

1. Installer **Xcode** depuis l'App Store, l'ouvrir une première fois et accepter la licence.
2. Ouvrir `ios/VTTVault.xcodeproj`.
3. Cible **VTTVault** › onglet **Signing & Capabilities** › **Team** : choisir son identifiant Apple
   (« Add an Account… » si besoin ; un compte Apple gratuit suffit).
   Si Xcode signale que l'identifiant `com.roll20app.vttvault` est déjà pris, le remplacer par un identifiant
   unique, par exemple `com.<votre-pseudo>.vttvault`.
4. Brancher l'iPhone, le sélectionner en haut de la fenêtre Xcode, puis **▶ Run** (⌘R).
5. Première fois sur l'iPhone :
   - Réglages › Confidentialité et sécurité › **Mode développeur** : activer (l'iPhone redémarre) ;
   - Réglages › Général › VPN et gestion de l'appareil : **faire confiance** au certificat développeur.

> Avec un compte Apple **gratuit**, l'app expire au bout de **7 jours** : il suffit de la relancer depuis Xcode.
> Avec un compte Apple Developer payant (99 €/an), elle dure 1 an et peut être distribuée via TestFlight.

Pour essayer sans iPhone : choisir un simulateur (ex. « iPhone 16 ») dans Xcode puis ▶ Run.

## Sans Xcode : compilation par GitHub Actions

Le workflow `.github/workflows/build-ios.yml` compile l'app sur un Mac GitHub à chaque push touchant `ios/`
(ou à la main via l'onglet **Actions** › « Build roll20-app iOS » › **Run workflow**).
Il produit un artefact `VTTVault-unsigned.ipa` (non signé) à installer avec un outil comme
**Sideloadly** ou **AltStore**, qui le signent avec votre identifiant Apple.

## Structure

```
ios/
├── VTTVault.xcodeproj          projet Xcode (le dossier VTTVault/ est synchronisé automatiquement)
└── VTTVault/
    ├── VTTVaultApp.swift       point d'entrée
    ├── Models/                 fiche, presets, compendium, Open5e, montée de niveau (sans interface)
    ├── State/                  stockage des fiches (UserDefaults) et lanceur de dés
    ├── Views/                  écran principal, onglets de la fiche, dés, compendium, montée de niveau
    └── Assets.xcassets         icône et couleur d'accent
```

Correspondance avec le code Android :

| Android (Java)              | iOS (Swift)                                              |
|-----------------------------|----------------------------------------------------------|
| `CharacterSheet.java`       | `Models/CharacterSheet.swift`, `Models/Presets.swift`    |
| `Dnd5eCompendium.java`      | `Models/Dnd5eCompendium.swift`                           |
| `OnlineCompendiumSync.java` | `Models/OnlineCompendium.swift`                          |
| `LevelUpDialog.java`        | `Models/LevelUpEngine.swift`, `Views/LevelUpView.swift`  |
| `DiceTrayDialog.java`       | `State/DiceRoller.swift`, `Views/DiceTrayView.swift`     |
| `R20UiFactory.java`         | `Views/Components/Theme.swift`                           |
| `MainActivity.java`         | `State/CharacterStore.swift`, `Views/ContentView.swift`, `Views/Sheet/*` |

Version minimale : **iOS 17**. Xcode 16 ou plus récent requis.
