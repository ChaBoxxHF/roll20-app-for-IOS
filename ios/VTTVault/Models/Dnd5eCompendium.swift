import Foundation

// Portage de Dnd5eCompendium.java : classes, capacités par niveau et tables d'emplacements de sorts.

struct LevelFeature: Hashable {
    let level: Int
    let name: String
    let source: String
    let desc: String
}

enum CasterType: String {
    case full, half, pact, none
}

struct ClassDefinition {
    let name: String
    let hitDieSides: Int
    let savingThrows: [String]
    let spellAbility: String
    let casterType: CasterType
    let subclassUnlockLevel: Int
    let subclasses: [String]
    let features: [LevelFeature]

    func features(forLevel targetLevel: Int, subclass chosenSubclass: String?) -> [LevelFeature] {
        let sub = chosenSubclass?.trimmingCharacters(in: .whitespaces) ?? ""
        return features.filter { f in
            f.level == targetLevel
                && (f.source == "Classe" || (!sub.isEmpty && f.source.caseInsensitiveCompare(sub) == .orderedSame))
        }
    }
}

enum Dnd5eCompendium {

    private static let fullCasterSlots: [[Int]] = [
        [0,0,0,0,0,0,0,0,0],
        [2,0,0,0,0,0,0,0,0], [3,0,0,0,0,0,0,0,0], [4,2,0,0,0,0,0,0,0], [4,3,0,0,0,0,0,0,0],
        [4,3,2,0,0,0,0,0,0], [4,3,3,0,0,0,0,0,0], [4,3,3,1,0,0,0,0,0], [4,3,3,2,0,0,0,0,0],
        [4,3,3,3,1,0,0,0,0], [4,3,3,3,2,0,0,0,0], [4,3,3,3,2,1,0,0,0], [4,3,3,3,2,1,0,0,0],
        [4,3,3,3,2,1,1,0,0], [4,3,3,3,2,1,1,0,0], [4,3,3,3,2,1,1,1,0], [4,3,3,3,2,1,1,1,0],
        [4,3,3,3,2,1,1,1,1], [4,3,3,3,3,1,1,1,1], [4,3,3,3,3,2,1,1,1], [4,3,3,3,3,2,2,1,1],
    ]

    private static let halfCasterSlots: [[Int]] = [
        [0,0,0,0,0,0,0,0,0],
        [0,0,0,0,0,0,0,0,0], [2,0,0,0,0,0,0,0,0], [3,0,0,0,0,0,0,0,0], [3,0,0,0,0,0,0,0,0],
        [4,2,0,0,0,0,0,0,0], [4,2,0,0,0,0,0,0,0], [4,3,0,0,0,0,0,0,0], [4,3,0,0,0,0,0,0,0],
        [4,3,2,0,0,0,0,0,0], [4,3,2,0,0,0,0,0,0], [4,3,3,0,0,0,0,0,0], [4,3,3,0,0,0,0,0,0],
        [4,3,3,1,0,0,0,0,0], [4,3,3,1,0,0,0,0,0], [4,3,3,2,0,0,0,0,0], [4,3,3,2,0,0,0,0,0],
        [4,3,3,3,1,0,0,0,0], [4,3,3,3,1,0,0,0,0], [4,3,3,3,2,0,0,0,0], [4,3,3,3,2,0,0,0,0],
    ]

    static let classes: [ClassDefinition] = [
        ClassDefinition(
            name: "Barbare", hitDieSides: 12, savingThrows: ["str", "con"],
            spellAbility: "none", casterType: .none, subclassUnlockLevel: 3,
            subclasses: ["Voie du Berserker", "Voie du Guerrier totem"],
            features: [
                LevelFeature(level: 1, name: "Rage", source: "Classe", desc: "Action bonus : avantage tests/JDS FOR, bonus dégâts mêlée FOR (+2), résistance dégâts contondants/perforants/tranchants."),
                LevelFeature(level: 1, name: "Défense sans armure", source: "Classe", desc: "Sans armure : CA = 10 + mod. DEX + mod. CON (bouclier autorisé)."),
                LevelFeature(level: 2, name: "Attaque téméraire", source: "Classe", desc: "Avantage aux attaques de mêlée FOR ce tour, mais les attaques contre vous ont l'avantage jusqu'au tour suivant."),
                LevelFeature(level: 2, name: "Sens du danger", source: "Classe", desc: "Avantage aux JDS de Dextérité contre les effets visibles (pièges, sorts)."),
                LevelFeature(level: 3, name: "Voie primitive", source: "Classe", desc: "Choix de votre sous-classe de Barbare."),
                LevelFeature(level: 3, name: "Frénésie", source: "Voie du Berserker", desc: "En rage, permet une attaque d'arme de mêlée en action bonus à chaque tour (1 niveau d'épuisement à la fin)."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques", source: "Classe", desc: "+2 à une caractéristique ou +1 à deux caractéristiques (max 20)."),
                LevelFeature(level: 5, name: "Attaque supplémentaire", source: "Classe", desc: "Vous pouvez attaquer deux fois au lieu d'une lors de l'action Attaquer."),
                LevelFeature(level: 5, name: "Déplacement rapide", source: "Classe", desc: "Votre vitesse augmente de +3 m tant que vous ne portez pas d'armure lourde."),
            ]
        ),
        ClassDefinition(
            name: "Barde", hitDieSides: 8, savingThrows: ["dex", "cha"],
            spellAbility: "cha", casterType: .full, subclassUnlockLevel: 3,
            subclasses: ["Collège du Savoir", "Collège de la Vaillance"],
            features: [
                LevelFeature(level: 1, name: "Incantation", source: "Classe", desc: "Lance des sorts de barde via le Charisme."),
                LevelFeature(level: 1, name: "Inspiration bardique (d6)", source: "Classe", desc: "Action bonus à 18 m : offre un d6 à un allié (utilisations = mod. CHA / repos long)."),
                LevelFeature(level: 2, name: "Touche-à-tout", source: "Classe", desc: "Ajoute la moitié du bonus de maîtrise aux tests de caractéristique sans maîtrise."),
                LevelFeature(level: 2, name: "Chant reposant (d6)", source: "Classe", desc: "Alliés récupèrent +1d6 PV supplémentaires lors d'un repos court."),
                LevelFeature(level: 3, name: "Collège bardique & Expertise", source: "Classe", desc: "Double le bonus de maîtrise sur 2 compétences choisies et débloque le Collège."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques", source: "Classe", desc: "+2 à une caractéristique ou +1 à deux caractéristiques."),
                LevelFeature(level: 5, name: "Source d'inspiration & Inspiration (d8)", source: "Classe", desc: "Dé d'inspiration passe à d8 et se récupère sur repos court ou long."),
            ]
        ),
        ClassDefinition(
            name: "Clerc", hitDieSides: 8, savingThrows: ["wis", "cha"],
            spellAbility: "wis", casterType: .full, subclassUnlockLevel: 1,
            subclasses: ["Domaine de la Vie", "Domaine de la Lumière", "Domaine de la Relique vivante"],
            features: [
                LevelFeature(level: 1, name: "Incantation & Domaine divin", source: "Classe", desc: "Prépare mod. SAG + niveau sorts de clerc."),
                LevelFeature(level: 2, name: "Conduit divin (1/repos)", source: "Classe", desc: "Renvoi des morts-vivants + pouvoir de Domaine (DD = DD de sorts)."),
                LevelFeature(level: 3, name: "Sorts de niveau 2", source: "Classe", desc: "Accès aux sorts de clerc de niveau 2."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques", source: "Classe", desc: "+2 à une caractéristique ou +1 à deux caractéristiques."),
                LevelFeature(level: 5, name: "Destruction des morts-vivants (FP 1/2)", source: "Classe", desc: "Détruit instantanément les morts-vivants de FP <= 1/2 ratant leur JDS contre le Renvoi."),
            ]
        ),
        ClassDefinition(
            name: "Domaine de la Relique vivante", hitDieSides: 8, savingThrows: ["con", "wis", "cha"],
            spellAbility: "wis", casterType: .full, subclassUnlockLevel: 1,
            subclasses: ["Domaine de la Relique vivante"],
            features: [
                LevelFeature(level: 1, name: "Héritage sacré", source: "Classe", desc: "Maîtrise JDS Constitution et 2 outils d'artisan."),
                LevelFeature(level: 2, name: "Conduit divin : Vague de pureté", source: "Classe", desc: "Action + symbole sacré (9 m) : purge jusqu'à 3 créatures d'un état (aveuglé, assourdi, paralysé, pétrifié, empoisonné, charmé), maladie ou malédiction."),
                LevelFeature(level: 3, name: "Réapprovisionnement divin", source: "Classe", desc: "Action bonus + Conduit divin : récupère un emplacement de sort <= moitié bonus maîtrise arrondi sup. (1/repos long)."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques", source: "Classe", desc: "+2 à une caractéristique ou +1 à deux caractéristiques."),
                LevelFeature(level: 5, name: "Destruction des morts-vivants (FP 1/2)", source: "Classe", desc: "Détruit les morts-vivants de FP <= 1/2 lors du Renvoi."),
            ]
        ),
        ClassDefinition(
            name: "Druide", hitDieSides: 8, savingThrows: ["int", "wis"],
            spellAbility: "wis", casterType: .full, subclassUnlockLevel: 2,
            subclasses: ["Cercle de la Terre", "Cercle de la Lune"],
            features: [
                LevelFeature(level: 1, name: "Druidique & Incantation", source: "Classe", desc: "Langue secrète des druides et incantation basée sur la Sagesse."),
                LevelFeature(level: 2, name: "Forme sauvage", source: "Classe", desc: "Action : transformation en bête déjà observée (2/repos court ou long)."),
                LevelFeature(level: 3, name: "Sorts de niveau 2", source: "Classe", desc: "Accès aux sorts de druide de niveau 2."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques & Forme sauvage améliorée", source: "Classe", desc: "+2 à une caractéristique ou +1 à deux ; bêtes jusqu'à FP 1/2 avec nage."),
                LevelFeature(level: 5, name: "Sorts de niveau 3", source: "Classe", desc: "Accès aux sorts de druide de niveau 3."),
            ]
        ),
        ClassDefinition(
            name: "Ensorceleur", hitDieSides: 6, savingThrows: ["con", "cha"],
            spellAbility: "cha", casterType: .full, subclassUnlockLevel: 1,
            subclasses: ["Lignée draconique", "Magie sauvage"],
            features: [
                LevelFeature(level: 1, name: "Incantation & Origine magique", source: "Classe", desc: "Sorts innés lancés avec le Charisme."),
                LevelFeature(level: 2, name: "Source de magie (Points de sorcellerie)", source: "Classe", desc: "Points de sorcellerie égaux au niveau d'ensorceleur pour créer/convertir des emplacements."),
                LevelFeature(level: 3, name: "Métamagie", source: "Classe", desc: "Choisit 2 options de Métamagie (Sort accéléré, Sort jumeau, Sort subtil, Sort étendu...)."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques", source: "Classe", desc: "+2 à une caractéristique ou +1 à deux caractéristiques."),
                LevelFeature(level: 5, name: "Sorts de niveau 3", source: "Classe", desc: "Accès aux sorts de niveau 3 et 5 points de sorcellerie."),
            ]
        ),
        ClassDefinition(
            name: "Guerrier", hitDieSides: 10, savingThrows: ["str", "con"],
            spellAbility: "none", casterType: .none, subclassUnlockLevel: 3,
            subclasses: ["Champion", "Maître de guerre", "Chevalier occulte"],
            features: [
                LevelFeature(level: 1, name: "Style de combat & Second souffle", source: "Classe", desc: "Action bonus : récupère 1d10 + niveau de guerrier PV (1/repos court ou long)."),
                LevelFeature(level: 2, name: "Sursaut d'activité", source: "Classe", desc: "Permet d'effectuer une action supplémentaire durant votre tour (1/repos court ou long)."),
                LevelFeature(level: 3, name: "Archétype martial", source: "Classe", desc: "Débloque votre spécialisation de Guerrier."),
                LevelFeature(level: 3, name: "Critique amélioré", source: "Champion", desc: "Vos attaques avec une arme infligent un coup critique sur un jet de 19 ou 20."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques", source: "Classe", desc: "+2 à une caractéristique ou +1 à deux caractéristiques."),
                LevelFeature(level: 5, name: "Attaque supplémentaire", source: "Classe", desc: "Vous pouvez attaquer deux fois lors de l'action Attaquer."),
            ]
        ),
        ClassDefinition(
            name: "Magicien", hitDieSides: 6, savingThrows: ["int", "wis"],
            spellAbility: "int", casterType: .full, subclassUnlockLevel: 2,
            subclasses: ["École d'Évocation", "École d'Abjuration", "École de Nécromancie"],
            features: [
                LevelFeature(level: 1, name: "Incantation & Restauration arcanique", source: "Classe", desc: "1/jour après un repos court, récupère des emplacements dont la somme <= niveau/2 arrondi sup."),
                LevelFeature(level: 2, name: "Tradition arcanique", source: "Classe", desc: "Choisit une école de magie."),
                LevelFeature(level: 3, name: "Sorts de niveau 2", source: "Classe", desc: "Ajoute 2 nouveaux sorts de niveau 2 au grimoire."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques", source: "Classe", desc: "+2 à une caractéristique ou +1 à deux caractéristiques."),
                LevelFeature(level: 5, name: "Sorts de niveau 3", source: "Classe", desc: "Accès aux sorts puissants de niveau 3 (Boule de feu, Contresort...)."),
            ]
        ),
        ClassDefinition(
            name: "Moine", hitDieSides: 8, savingThrows: ["str", "dex"],
            spellAbility: "none", casterType: .none, subclassUnlockLevel: 3,
            subclasses: ["Voie de la Main ouverte", "Voie de l'Ombre"],
            features: [
                LevelFeature(level: 1, name: "Défense sans armure & Arts martiaux (d4)", source: "Classe", desc: "CA = 10 + DEX + SAG sans armure ni bouclier ; frappe à mains nues en action bonus."),
                LevelFeature(level: 2, name: "Ki & Déplacement sans armure (+3 m)", source: "Classe", desc: "Points de Ki = niveau. Déluge de coups, Défense patiente, Déplacement aérien."),
                LevelFeature(level: 3, name: "Tradition monastique & Parade de projectiles", source: "Classe", desc: "Réaction : réduit les dégâts à distance de 1d10 + DEX + niveau de moine."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques & Chute ralentie", source: "Classe", desc: "+2 à une caractéristique ; réaction : réduit les dégâts de chute de 5 × niveau."),
                LevelFeature(level: 5, name: "Attaque supplémentaire & Frappe étourdissante", source: "Classe", desc: "2 attaques + dépense 1 Ki sur touche : JDS CON ou étourdi jusqu'à la fin du prochain tour."),
            ]
        ),
        ClassDefinition(
            name: "Occultiste", hitDieSides: 8, savingThrows: ["wis", "cha"],
            spellAbility: "cha", casterType: .pact, subclassUnlockLevel: 1,
            subclasses: ["Le Fiélon", "L'Archifée", "Le Grand Ancien"],
            features: [
                LevelFeature(level: 1, name: "Patron d'outre-monde & Magie de pacte", source: "Classe", desc: "Emplacements de pacte récupérés sur repos court ou long."),
                LevelFeature(level: 2, name: "Manifestations occultes", source: "Classe", desc: "Apprend 2 manifestations occultes (ex: Décharge déchirante, Vision du diable)."),
                LevelFeature(level: 3, name: "Faveur de pacte", source: "Classe", desc: "Pacte de la Chaîne, de la Lame ou du Grimoire."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques", source: "Classe", desc: "+2 à une caractéristique ou +1 à deux caractéristiques."),
                LevelFeature(level: 5, name: "Manifestations occultes (3) & Sorts de niveau 3", source: "Classe", desc: "Les emplacements de pacte passent au niveau 3."),
            ]
        ),
        ClassDefinition(
            name: "Paladin", hitDieSides: 10, savingThrows: ["wis", "cha"],
            spellAbility: "cha", casterType: .half, subclassUnlockLevel: 3,
            subclasses: ["Serment de Dévotion", "Serment des Anciens", "Serment de Vengeance"],
            features: [
                LevelFeature(level: 1, name: "Sens divin & Imposition des mains", source: "Classe", desc: "Réserve de soin = 5 × niveau de paladin."),
                LevelFeature(level: 2, name: "Style de combat, Incantation & Châtiment divin", source: "Classe", desc: "Sur touche au CaC, dépense un emplacement pour +2d8 dégâts radiants (+1d8/niv. d'emplacement)."),
                LevelFeature(level: 3, name: "Santé divine & Serment sacré", source: "Classe", desc: "Immunité aux maladies et Canalisation d'énergie divine."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques", source: "Classe", desc: "+2 à une caractéristique ou +1 à deux caractéristiques."),
                LevelFeature(level: 5, name: "Attaque supplémentaire", source: "Classe", desc: "Deux attaques lors de l'action Attaquer."),
            ]
        ),
        ClassDefinition(
            name: "Pugiliste", hitDieSides: 8, savingThrows: ["str", "con"],
            spellAbility: "none", casterType: .none, subclassUnlockLevel: 3,
            subclasses: ["La Main Lourde", "Le Chien des Rues"],
            features: [
                LevelFeature(level: 1, name: "Tête Dure & Pugilat (d6)", source: "Classe", desc: "CA sans armure/armure légère = 12 + mod. CON. Frappes à mains nues 1d6 + frappe/lutte en action bonus."),
                LevelFeature(level: 2, name: "Cran (Moxie) & Connaissance des rues", source: "Classe", desc: "Points de Cran = niveau (récupérés sur repos court/long) pour enchaînements et esquives."),
                LevelFeature(level: 3, name: "Amoché mais debout & Club de combat", source: "Classe", desc: "Sous la moitié des PV max : gagne PV temp = niveau + CON et récupère ses points Cran (1/repos)."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques", source: "Classe", desc: "+2 à une caractéristique ou +1 à deux caractéristiques."),
                LevelFeature(level: 5, name: "Attaque supplémentaire & Pugilat (d8)", source: "Classe", desc: "2 attaques par action Attaquer ; dé de pugilat passe à d8."),
            ]
        ),
        ClassDefinition(
            name: "Rôdeur", hitDieSides: 10, savingThrows: ["str", "dex"],
            spellAbility: "wis", casterType: .half, subclassUnlockLevel: 3,
            subclasses: ["Chasseur", "Maître des bêtes"],
            features: [
                LevelFeature(level: 1, name: "Ennemi juré & Explorateur-né", source: "Classe", desc: "Avantage survie/pistage sur ennemis jurés et maîtrise du terrain."),
                LevelFeature(level: 2, name: "Style de combat & Incantation", source: "Classe", desc: "Sorts de rôdeur basés sur la Sagesse."),
                LevelFeature(level: 3, name: "Archétype de rôdeur & Vigilance primitive", source: "Classe", desc: "Spécialisation de rôdeur."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques", source: "Classe", desc: "+2 à une caractéristique ou +1 à deux caractéristiques."),
                LevelFeature(level: 5, name: "Attaque supplémentaire", source: "Classe", desc: "Deux attaques lors de l'action Attaquer."),
            ]
        ),
        ClassDefinition(
            name: "Roublard", hitDieSides: 8, savingThrows: ["dex", "int"],
            spellAbility: "none", casterType: .none, subclassUnlockLevel: 3,
            subclasses: ["Voleur", "Assassin", "Arnaqueur arcanique"],
            features: [
                LevelFeature(level: 1, name: "Expertise & Attaque sournoise (1d6)", source: "Classe", desc: "1/tour avec avantage ou allié au CaC : +1d6 dégâts (augmente tous les 2 niveaux)."),
                LevelFeature(level: 2, name: "Ruse", source: "Classe", desc: "Action bonus : Se cacher, Se désengager ou Foncer."),
                LevelFeature(level: 3, name: "Archétype de roublard & Attaque sournoise (2d6)", source: "Classe", desc: "Dégâts sournois passent à 2d6."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques", source: "Classe", desc: "+2 à une caractéristique ou +1 à deux caractéristiques."),
                LevelFeature(level: 5, name: "Esquive instinctive & Attaque sournoise (3d6)", source: "Classe", desc: "Réaction : divise par deux les dégâts d'une attaque d'un attaquant visible."),
            ]
        ),
        ClassDefinition(
            name: "Thanatomancer Artificer", hitDieSides: 8, savingThrows: ["con", "int"],
            spellAbility: "int", casterType: .half, subclassUnlockLevel: 3,
            subclasses: ["Thanatomancer"],
            features: [
                LevelFeature(level: 1, name: "Bricolage magique & Incantation", source: "Classe", desc: "Imprègne de petits objets non magiques et prépare mod. INT + niveau/2 sorts."),
                LevelFeature(level: 2, name: "Imprégnation d'objets", source: "Classe", desc: "Connaît 4 imprégnations (Sac sans fond, Cruche alchimique, Baguette des secrets...) et en maintient 2 actives."),
                LevelFeature(level: 3, name: "Veil Techniques (Mortis) & Wraith's Reflex", source: "Classe", desc: "Points Mortis (DD 12), Corrupting Essence (+INT + maîtrise nécrotique) et téléportation réflexe de 4,50 m."),
                LevelFeature(level: 4, name: "Amélioration de caractéristiques", source: "Classe", desc: "+2 à une caractéristique ou +1 à deux caractéristiques (augmente aussi le DD Mortis et les sorts préparés)."),
                LevelFeature(level: 5, name: "Attaque supplémentaire / Conduit nécrotique", source: "Classe", desc: "Attaque supplémentaire avec arme imprégnée et +1 point Mortis."),
            ]
        ),
    ]

    static var allClassNames: [String] { classes.map(\.name) }

    static func classDef(_ className: String?) -> ClassDefinition? {
        guard let name = className?.trimmingCharacters(in: .whitespaces), !name.isEmpty else { return nil }
        return classes.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }
    }

    static func isAsiLevel(_ level: Int) -> Bool {
        [4, 8, 12, 16, 19].contains(level)
    }

    static func spellSlots(forClass className: String, level: Int) -> [Int] {
        let lvl = max(1, min(20, level))
        guard let def = classDef(className) else { return Array(repeating: 0, count: 9) }
        switch def.casterType {
        case .full:
            return fullCasterSlots[lvl]
        case .half:
            return halfCasterSlots[lvl]
        case .pact:
            var slots = Array(repeating: 0, count: 9)
            let count = lvl == 1 ? 1 : (lvl <= 10 ? 2 : (lvl <= 16 ? 3 : 4))
            let slotLvl = min(5, (lvl + 1) / 2)
            slots[slotLvl - 1] = count
            return slots
        case .none:
            return Array(repeating: 0, count: 9)
        }
    }

    static func summary(forClass className: String) -> String {
        guard let def = classDef(className) else {
            return "Classe personnalisée : sélectionnez une classe du compendium pour afficher ses dés de vie, sauvegardes et capacités par niveau."
        }
        var s = "CLASSE : \(def.name)\n"
        s += "• Dé de vie : d\(def.hitDieSides) par niveau\n"
        s += "• Jets de sauvegarde maîtrisés : \(def.savingThrows.joined(separator: ", ").uppercased())\n"
        s += "• Caractéristique d'incantation : \(def.spellAbility == "none" ? "Aucune" : def.spellAbility.uppercased())\n"
        s += "• Sous-classes : \(def.subclasses.joined(separator: ", "))\n\n"
        s += "PROGRESSION PAR NIVEAU :\n"
        for f in def.features {
            s += "• Niv. \(f.level) — \(f.name) [\(f.source)] : \(f.desc)\n\n"
        }
        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
