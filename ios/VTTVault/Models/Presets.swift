import Foundation

// Généré à partir de CharacterSheet.java (personnages prédéfinis issus des PDF).

extension CharacterSheet {

    static func esyPreset() -> CharacterSheet {
        var c = CharacterSheet(id: "pdf_esy_lekalbar")
        c.name = "Esy Allah Lekalbar"
        c.clazz = "Thanatomancer Artificer"
        c.subclass = "Thanatomancer"
        c.level = 3
        c.background = "Criminel (Tueur à gages)"
        c.race = "Lié à l'ombre"
        c.alignment = "Chaotique mauvais"
        c.xp = "882"

        c.abilities["str"] = 8
        c.abilities["dex"] = 14
        c.abilities["con"] = 16
        c.abilities["int"] = 16
        c.abilities["wis"] = 12
        c.abilities["cha"] = 10

        c.saveProfs["str"] = false
        c.saveProfs["dex"] = false
        c.saveProfs["con"] = true
        c.saveProfs["int"] = true
        c.saveProfs["wis"] = false
        c.saveProfs["cha"] = false

        c.skillProfs["arcana"] = 1
        c.skillProfs["stealth"] = 1
        c.skillProfs["investigation"] = 1
        c.skillProfs["nature"] = 1
        c.skillProfs["religion"] = 1

        c.ac = 18
        c.speed = "9 m"
        c.hpMax = 41
        c.hpCurrent = 41
        c.hitDiceTotal = "3d8"
        c.hitDiceCurrent = "3"

        c.coins["cp"] = 100
        c.coins["sp"] = 45
        c.coins["ep"] = 0
        c.coins["gp"] = 95
        c.coins["pp"] = 0

        c.attacks.append(AttackItem("Trait de feu", "+4", "1d10 feu"))
        c.attacks.append(AttackItem("Scalpel", "+4", "1d4+2 perforant"))
        c.attacks.append(AttackItem("Catapulte", "DC12", "3d8 contondant"))
        c.attacks.append(AttackItem("Arbalète légère", "+4", "1d8+2 perforant"))
        c.attacks.append(AttackItem("Dague +1", "+5", "1d4+3"))

        c.equipment.append(EquipmentItem("Sac à dos", 1))
        c.equipment.append(EquipmentItem("Kit d'empoisonneur", 1))
        c.equipment.append(EquipmentItem("Thieves' Tools", 1))
        c.equipment.append(EquipmentItem("Tinker's Tools", 1))
        c.equipment.append(EquipmentItem("Alchemist's Supplies", 1))
        c.equipment.append(EquipmentItem("Torche", 10))
        c.equipment.append(EquipmentItem("Scalpel", 2))
        c.equipment.append(EquipmentItem("Vêtements communs sombres avec une capuche", 1))
        c.equipment.append(EquipmentItem("Carreaux d'arbalète", 180))
        c.equipment.append(EquipmentItem("Rations", 11))
        c.equipment.append(EquipmentItem("Boîte d'allume-feu", 1))
        c.equipment.append(EquipmentItem("Bouclier", 1))
        c.equipment.append(EquipmentItem("Arbalète légère", 6))
        c.equipment.append(EquipmentItem("Armure d'écailles", 1))
        c.equipment.append(EquipmentItem("Corde en chanvre (15 m)", 1))
        c.equipment.append(EquipmentItem("Fiole", 3))
        c.equipment.append(EquipmentItem("Gourde", 1))
        c.equipment.append(EquipmentItem("Cruche alchimique", 1))
        c.equipment.append(EquipmentItem("Sac sans fond", 1))
        c.equipment.append(EquipmentItem("Cimeterres", 4))
        c.equipment.append(EquipmentItem("Armure de cuir cloutée", 1))
        c.equipment.append(EquipmentItem("Lance", 12))
        c.equipment.append(EquipmentItem("Épée courte", 6))
        c.equipment.append(EquipmentItem("Épée longue", 4))
        c.equipment.append(EquipmentItem("Dague +1", 1))

        c.proficiencies = "OUTIL: Alchemist's Supplies, Thieves' Tools, Tinker's Tools\nARMURE: Armures légères, Armures intermédiaires, Boucliers\nARME: Simple weapons"
        c.traits = "« Une mort propre exige la même précision qu'une greffe réussie. »"
        c.ideals = "Pragmatisme. « La morale est un luxe de ceux qui ont encore un cœur qui bat. L'efficacité et le contrat sont les seules vraies lois. »"
        c.bonds = "Le Maître de l'Ombre. « Je retrouverai ceux qui m'ont transformé. Que ce soit pour les remercier ou pour disséquer leurs créations. »"
        c.flaws = "Perfectionnisme Macabre. « Je refuse de laisser un corps rare intact sur un champ de bataille s'il contient des composants d'exception, même si cela me ralentit ou choque mes soi-disant alliés. »"
        c.appearance = "Lié à l'ombre vêtu de vêtements communs sombres avec une capuche et d'une armure d'écailles."
        c.backstory = "Thanatomancer Artificer niv. 3. Points Mortis : 2 max (DD 12). Imprégnations : Sac sans fond, Baguette des secrets, Baguette de détection de la magie, Cruche alchimique."

        c.features.append(FeatureItem("Voile d'ombre", "Lié à l'ombre", "En lumière faible ou obscurité, action bonus pour devenir invisible jusqu'à attaque, sort ou lumière vive (1/repos long)."))
        c.features.append(FeatureItem("Fantôme dans la machine", "Lié à l'ombre", "Maîtrise de la compétence Discrétion."))
        c.features.append(FeatureItem("Amélioration mécanique", "Lié à l'ombre", "Robustesse améliorée (+1 PV/niv), Force augmentée (+2 FOR), Mobilité améliorée (+1,50 m, +1 DEX) ou Sens étendus (vision noir 18 m)."))
        c.features.append(FeatureItem("Accointances avec la pègre", "Criminel", "Contact fiable servant d'agent de liaison avec un réseau criminel."))
        c.features.append(FeatureItem("Wraith's Reflex (1 Mortis, réaction)", "Thanatomancer", "Quand touché au CaC, réaction + 1 Mortis : téléportation 4,50 m sans attaque d'opportunité."))
        c.features.append(FeatureItem("Artificiel vivant", "Artificier", "Avantage JDS poison, résistance poison, immunité maladies, pas besoin de manger/boire/respirer, repos long en 4h."))
        c.features.append(FeatureItem("Veil Techniques (Mortis)", "Thanatomancer", "Points Mortis : 2 max (+1/niv dès niv. 3), récupérés au repos long, 1/tour, DD 12."))
        c.features.append(FeatureItem("Bricolage magique", "Artificier", "Action sur objet TP non magique : lumière, message 6 s, odeur/son 3 m ou effet visuel/texte."))
        c.features.append(FeatureItem("Corrupting Essence (1 Mortis)", "Thanatomancer", "+3 dégâts nécrotiques (mod. INT) et +2 dégâts nécrotiques (maîtrise) au coup suivant avant fin du prochain tour."))
        c.features.append(FeatureItem("Précision du prédateur", "Trait", "1/tour contre cible surprise ou n'ayant pas agi au round 1 : +mod. DEX + maîtrise dégâts nécrotiques et pas de réactions."))

        c.spellcastingClass = "Thanatomancer Artificer"
        c.spellAbility = "int"
        c.spellSlotsMax[0] = 3
        c.spells.append(SpellItem(0, "Réparation", "Transmutation", "1 min • Contact • VSM • Répare fissure <= 30 cm"))
        c.spells.append(SpellItem(0, "Malcorith's Grim Gaze", "Divination", "1 min • VS • JDS Sag DD 12 : pensées + avantage"))
        c.spells.append(SpellItem(0, "Trait de feu", "Évocation", "1 action • 36 m • VS • 1d10 feu"))
        c.spells.append(SpellItem(0, "Toll the Dead", "Nécromancie", "18 m • VS • JDS Sag DD 12 : 1d8 ou 1d12 nécrotique"))
        c.spells.append(SpellItem(0, "Soul Scythe", "Nécromancie", "1 action • 9 m • VS • JDS Cha DD 12 : 1d8 nécrotique, -3 m vitesse"))
        c.spells.append(SpellItem(1, "Identification", "Divination", "1 min • Contact • VSM • Propriétés et sorts d'un objet"))
        c.spells.append(SpellItem(1, "Catapulte", "Transmutation", "1 action • 60 ft • S • Objet 500 g-2,5 kg sur 27 m : 3d8 contondant"))
        c.spells.append(SpellItem(1, "Alarme", "Abjuration", "1 min • 9 m • VSM • 8 h • Alerte mentale 1,5 km ou audible 18 m"))
        c.spells.append(SpellItem(1, "Graisse", "Conjuration", "1 action • 60 ft • VSM • 1 min • Carré 3 m terrain difficile + JDS Dex"))
        c.spells.append(SpellItem(1, "False Life", "Nécromancie", "1 action • VSM • 1 h • +1d4+4 PV temporaires"))
        c.spells.append(SpellItem(1, "Inflict Wounds", "Nécromancie", "1 action • VS • Attaque mêlée (+4) : 3d10 nécrotiques"))
        return c
    }

    static func zurvekPreset() -> CharacterSheet {
        var c = CharacterSheet(id: "pdf_zurvek_voidcarve")
        c.name = "Zurvek Voidcarve (copy)"
        c.clazz = "Pugiliste"
        c.level = 3
        c.background = "Chasseur de primes urbain"
        c.race = "Greffé"
        c.alignment = "Neutre"
        c.xp = "882"

        c.abilities["str"] = 16
        c.abilities["dex"] = 12
        c.abilities["con"] = 16
        c.abilities["int"] = 10
        c.abilities["wis"] = 10
        c.abilities["cha"] = 8

        c.saveProfs["str"] = true
        c.saveProfs["dex"] = false
        c.saveProfs["con"] = true
        c.saveProfs["int"] = false
        c.saveProfs["wis"] = false
        c.saveProfs["cha"] = false

        c.skillProfs["athletics"] = 1
        c.skillProfs["insight"] = 2

        c.ac = 16
        c.speed = "9 m"
        c.hpMax = 28
        c.hpCurrent = 28
        c.hitDiceTotal = "3d8"
        c.hitDiceCurrent = "3"

        c.coins["cp"] = 100
        c.coins["sp"] = 94
        c.coins["ep"] = 44
        c.coins["gp"] = 47
        c.coins["pp"] = 0

        c.attacks.append(AttackItem("Frappe à main nue", "+5", "1d6+3 contondant"))
        c.attacks.append(AttackItem("Queue de scorpion", "+5", "1d4 perforant + poison"))
        c.attacks.append(AttackItem("Enchaînement", "+5", "1d6+3 contondant"))

        c.equipment.append(EquipmentItem("Armure de cuir", 1))
        c.equipment.append(EquipmentItem("Outils de forgeron", 1))
        c.equipment.append(EquipmentItem("Sac de couchage", 1))
        c.equipment.append(EquipmentItem("Torches", 10))
        c.equipment.append(EquipmentItem("Outre d'eau", 1))
        c.equipment.append(EquipmentItem("Boîte à amadou", 1))
        c.equipment.append(EquipmentItem("Vêtements de chasseur de primes", 1))
        c.equipment.append(EquipmentItem("Bandages de combat", 1))
        c.equipment.append(EquipmentItem("Ration", 10))
        c.equipment.append(EquipmentItem("Gamelle", 1))
        c.equipment.append(EquipmentItem("Corde de chanvres (15 m)", 1))
        c.equipment.append(EquipmentItem("Sac à dos", 1))
        c.equipment.append(EquipmentItem("Potion de soin", 0))

        c.proficiencies = "OUTIL: Cornemuse, Smith's Tools, Trousse de déguisement, Échecs draconiques\nLANGUE: Commun, Orc\nARMURE: Armures légères\nARME: Arbalète de poing, Armes courantes, Armes improvisées, Fouet"
        c.traits = "« Je résous la plupart de mes problèmes en frappant très fort dessus. Si ça ne marche pas, c'est juste que je n'ai pas frappé assez fort. »"
        c.ideals = "Loyauté envers la meute. « La vraie force ne se mesure pas à ce que l'on peut détruire, mais à ceux que l'on est capable de garder en vie. »"
        c.bonds = "Les compagnons d'armes. « Mes alliés sont ma seule vraie famille; je raserais une ville entière si l'un d'eux était en danger. »"
        c.flaws = "Impulsivité brutale. « La réflexion m'est étrangère: face à un choix, une énigme ou une insulte, mon premier réflexe est toujours la violence. »"
        c.appearance = "Posture imposante et voûtée vers l'avant, épaules larges massives. Torse nu balaffré de cicatrices, bandages de combat usés serrés autour des mains et poignets, pantalon de toile renforcée."
        c.backstory = "Greffé Pugiliste niv. 3, chasseur de primes urbain jovial en paix mais d'une férocité absolue au combat."

        c.features.append(FeatureItem("Résilience cousue dans la chair", "Greffé", "Résistance dégâts poison, immunité maladies. Sans armure : CA = 13 + mod. CON (16)."))
        c.features.append(FeatureItem("Type de créature (Créature artificielle)", "Greffé", "Considéré également comme Créature artificielle (Construct)."))
        c.features.append(FeatureItem("Tête Dure (Iron Chin)", "Pugiliste", "Armure légère ou sans armure, sans bouclier : CA = 12 + mod. CON (15 ; 16 via Résilience)."))
        c.features.append(FeatureItem("Reconstruction adaptative", "Greffé", "Remplace un membre par celui d'une créature de même taille jusqu'à fin du repos long."))
        c.features.append(FeatureItem("Harmonisation symbiotique", "Greffé", "Détache une greffe magique sans rituel ; max harmonisations réduit de 1 pendant 30 jours."))
        c.features.append(FeatureItem("Intention masquée", "Greffé", "Maîtrise kit de déguisement + Tromperie, Intuition, Intimidation ou Persuasion."))
        c.features.append(FeatureItem("Origines disparates", "Greffé", "Queue de scorpion (action bonus, 1,5 m) : 1d4 perforant + JDS CON ou 1d4 poison (mod. FOR/repos long)."))
        c.features.append(FeatureItem("Pugilat", "Pugiliste", "Frappes à mains nues / armes de pugiliste : 1d6+3 contondant + frappe/lutte en action bonus."))
        c.features.append(FeatureItem("Connexion", "Historique", "Contact dans toute ville visitée pour obtenir des informations."))
        c.features.append(FeatureItem("Connaissance des rue", "Pugiliste (Niv. 2)", "Faire la fête/boxer compte comme activité légère ; après 8h de fête, impossible de se perdre en ville."))
        c.features.append(FeatureItem("Amoché mais debout", "Pugiliste", "Sous la moitié des PV max : PV temp = niveau + mod. CON et récupère tous les points Cran (1/repos court ou long)."))
        return c
    }

    static func maelorPreset() -> CharacterSheet {
        var c = CharacterSheet(id: "pdf_maelor_relique")
        c.name = "Maelor"
        c.clazz = "Domaine de la Relique vivante"
        c.subclass = "Domaine de la Relique vivante"
        c.level = 3
        c.background = "Sage (Bibliothécaire)"
        c.race = "Éthérien Lumineux"
        c.alignment = "Loyal bon"
        c.xp = "882"

        c.abilities["str"] = 8
        c.abilities["dex"] = 8
        c.abilities["con"] = 14
        c.abilities["int"] = 14
        c.abilities["wis"] = 16
        c.abilities["cha"] = 14

        c.saveProfs["str"] = false
        c.saveProfs["dex"] = false
        c.saveProfs["con"] = true
        c.saveProfs["int"] = false
        c.saveProfs["wis"] = true
        c.saveProfs["cha"] = true

        c.skillProfs["arcana"] = 1
        c.skillProfs["history"] = 1
        c.skillProfs["insight"] = 1
        c.skillProfs["medicine"] = 1
        c.skillProfs["perception"] = 1
        c.skillProfs["religion"] = 1

        c.ac = 15
        c.speed = "9 m"
        c.hpMax = 20
        c.hpCurrent = 20
        c.hitDiceTotal = "3d8"
        c.hitDiceCurrent = "3"

        c.coins["cp"] = 100
        c.coins["sp"] = 44
        c.coins["ep"] = 37
        c.coins["gp"] = 13
        c.coins["pp"] = 0

        c.attacks.append(AttackItem("Blessure", "+5", "3d10 nécrotique"))
        c.attacks.append(AttackItem("Flamme sacrée", "DC13", "1d8 radiant"))
        c.attacks.append(AttackItem("Trait de décomposition", "DC13", "1d8 nécrotique"))
        c.attacks.append(AttackItem("Soins", "+5", "1d8+3 soins"))
        c.attacks.append(AttackItem("Éclair traçant", "+5", "4d6 radiant"))
        c.attacks.append(AttackItem("Flamme lugubre", "+5", "2d8 nécrotique"))
        c.attacks.append(AttackItem("Prayer of Healing", "+5", "2d8+3 Healing"))
        c.attacks.append(AttackItem("Mot de guérison", "+5", "1d4+3 soins"))
        c.attacks.append(AttackItem("Masse d'armes", "+3", "1d6+1 contondant"))
        c.attacks.append(AttackItem("Dague", "+3", "1d4+1 perforant"))
        c.attacks.append(AttackItem("Arbalète légère", "+3", "1d8+1"))

        c.equipment.append(EquipmentItem("Petit couteau", 1))
        c.equipment.append(EquipmentItem("Boîte d'allume-feu", 1))
        c.equipment.append(EquipmentItem("Dague", 1))
        c.equipment.append(EquipmentItem("Habits de cérémonie", 1))
        c.equipment.append(EquipmentItem("Gourde", 1))
        c.equipment.append(EquipmentItem("Carreaux", 20))
        c.equipment.append(EquipmentItem("Encensoir", 1))
        c.equipment.append(EquipmentItem("Sac d'ecclésiastique", 1))
        c.equipment.append(EquipmentItem("Bouteille d'encre noire", 1))
        c.equipment.append(EquipmentItem("Symbole sacré", 1))
        c.equipment.append(EquipmentItem("Plume d'écriture", 1))
        c.equipment.append(EquipmentItem("Lettre d'un collègue mort", 1))
        c.equipment.append(EquipmentItem("Bouclier", 1))
        c.equipment.append(EquipmentItem("Couverture", 1))
        c.equipment.append(EquipmentItem("Boîte pour l'aumône", 1))
        c.equipment.append(EquipmentItem("Bâtonnet d'encens", 2))
        c.equipment.append(EquipmentItem("Vêtements communs", 1))
        c.equipment.append(EquipmentItem("Armure d'écailles", 1))
        c.equipment.append(EquipmentItem("Bourse", 1))
        c.equipment.append(EquipmentItem("Sac à dos", 1))
        c.equipment.append(EquipmentItem("Rations", 2))
        c.equipment.append(EquipmentItem("Bougie", 10))
        c.equipment.append(EquipmentItem("Masse d'armes", 1))
        c.equipment.append(EquipmentItem("Arbalète légère", 1))

        c.proficiencies = "OUTIL: Matériel de calligraphe, Outils de potier\nLANGUE: Commun, Draconique, Elfique, Sylvestre\nARMURE: Armures intermédiaires, Armures légères, Boucliers\nARME: Armes courantes"
        c.traits = "J'ai lu tous les livres des plus grandes bibliothèques du monde, ou du moins je me vante de l'avoir fait. Je suis habitué à aider ceux qui ne sont pas aussi intelligents que moi, et j'explique patiemment tout et n'importe quoi aux autres."
        c.ideals = "Beauté. Ce qui est beau nous montre au-delà de cela ce qui est vrai (Bon)."
        c.bonds = "J'ai cherché toute ma vie la réponse à une question."
        c.flaws = "La plupart des gens crient et courent quand ils voient un démon. Moi je m'arrête et je prends des notes sur son anatomie."
        c.appearance = "Éthérien Lumineux en armure d'écailles et habits de cérémonie, portant symbole sacré et encensoir."
        c.backstory = "Sage bibliothécaire du Domaine de la Relique vivante (niv. 3), cherchant la réponse à une question posée par un collègue défunt."

        c.features.append(FeatureItem("Vision dans le noir", "Éthérien Lumineux", "Vision dans le noir à 36 m (nuances de gris)."))
        c.features.append(FeatureItem("Ouïe éthérée", "Éthérien Lumineux", "Entend ce qui se passe sur le plan Éthéré dans un rayon de 9 m."))
        c.features.append(FeatureItem("Résilience lunaire", "Éthérien Lumineux", "Maîtrise Arcanes et avantage JDS contre l'état charmé."))
        c.features.append(FeatureItem("Rayonnement lunaire", "Éthérien Lumineux (Niv. 3)", "Lance rayon de lune (Cha) 1/repos long ou via emplacement de sort."))
        c.features.append(FeatureItem("Réapprovisionnement divin", "Domaine", "Action bonus + Conduit divin : récupère un emplacement de sort <= moitié bonus maîtrise arrondi sup. (1/repos long)."))
        c.features.append(FeatureItem("Héritage sacré", "Domaine", "Maîtrise JDS Constitution + 2 outils d'artisan."))
        c.features.append(FeatureItem("Conduit divin : vague de pureté", "Domaine", "Purge jusqu'à 3 créatures à <= 9 m d'un état (aveuglé, assourdi, paralysé, pétrifié, empoisonné, charmé), maladie ou malédiction."))
        c.features.append(FeatureItem("Affinité avec l'énergie négative", "Domaine", "Avantage JDS contre les effets de vieillissement."))
        c.features.append(FeatureItem("Conduit divin : renvoi des morts-vivants", "Clerc", "Action + symbole sacré à <= 9 m : JDS Sag ou mort-vivant renvoyé 1 min."))
        c.features.append(FeatureItem("Chercheur", "Sage", "Sait où et auprès de qui trouver une information ou un savoir."))
        c.features.append(FeatureItem("Conduit divin", "Clerc (Niv. 2)", "Récupéré sur repos court ou long ; DD égal au DD de sorts."))
        c.features.append(FeatureItem("Rituel", "Clerc", "Peut lancer en rituel tout sort de clerc préparé portant la mention rituel."))
        c.features.append(FeatureItem("Incarnation divine", "Domaine", "Corps comme symbole sacré/focaliseur et avantage Persuasion avec les dévots."))
        c.features.append(FeatureItem("Incorporel", "Éthérien Lumineux", "Action : incorporel jusqu'à la fin du tour (1/repos long)."))

        c.spellcastingClass = "Clerc"
        c.spellAbility = "wis"
        c.spellSlotsMax[0] = 4
        c.spellSlotsMax[1] = 2
        c.spells.append(SpellItem(0, "Thaumaturgie", "Transmutation", "Action • 9 m • V • 1 min (3 effets max)"))
        c.spells.append(SpellItem(0, "Flamme sacrée", "Évocation", "Action • 18 m • VS • JDS Dex : 1d8 radiant (ignore abris)"))
        c.spells.append(SpellItem(0, "Assistance", "Divination", "1 action • Contact • VS • Conc. 1 min • +1d4 test carac."))
        c.spells.append(SpellItem(1, "Bénédiction", "Enchantement", "Action • 9 m • VSM • Conc. 1 min • 3 créatures : +1d4 attaques/JDS"))
        c.spells.append(SpellItem(1, "Mot de guérison", "Évocation", "Bonus • 18 m • V • 1d4 + mod. soins"))
        c.spells.append(SpellItem(1, "Flamme lugubre", "Nécromancie", "1 action • 9 m • VS • 2d8 + mod. nécrotique (ou soin mort-vivant)"))
        c.spells.append(SpellItem(1, "Fléau", "Enchantement", "Action • 9 m • VSM • Conc. 1 min • JDS Cha : -1d4 attaques/JDS"))
        c.spells.append(SpellItem(1, "Soins", "Évocation", "Action • Contact • VS • 1d8 + mod. soins"))
        c.spells.append(SpellItem(1, "Cérémonie", "Abjuration", "1 h • Contact • VSM • Rites religieux"))
        c.spells.append(SpellItem(1, "Sanctuaire", "Abjuration", "Bonus • 9 m • VSM • 1 min • JDS Sag pour cibler"))
        c.spells.append(SpellItem(1, "Purify Food and Drink", "Transmutation", "Action • 10 ft • VS • Purifie nourriture et boisson"))
        c.spells.append(SpellItem(1, "Bouclier de la foi", "Abjuration", "Bonus • 18 m • VSM • Conc. 10 min • +2 CA"))
        c.spells.append(SpellItem(1, "Trait de décomposition", "Évocation", "1 action • 36 m • VSM • Conc. 1 min • 1d8 + 1d4/tour nécrotique"))
        c.spells.append(SpellItem(1, "Detect Evil and Good", "Divination", "1 action • Self • VS • Conc. 10 min • Détection à 30 ft"))
        c.spells.append(SpellItem(1, "Détection de la magie", "Divination", "1 action • Perso • VS • Conc. 10 min • Détecte magie 9 m"))
        c.spells.append(SpellItem(1, "Blessure", "Nécromancie", "Action • Contact • VS • Attaque mêlée sort : 3d10 nécrotique"))
        c.spells.append(SpellItem(1, "Éclair traçant", "Évocation", "1 action • 120 ft • VS • 4d6 radiant + avantage prochaine attaque"))
        c.spells.append(SpellItem(2, "Calm Emotions", "Enchantement", "Action • 60 ft • VS • Conc. 1 min • JDS Cha (sphère 20 ft)"))
        c.spells.append(SpellItem(2, "Silence", "Illusion", "1 action • 120 ft • VS • Conc. 10 min • Sphère 20 ft silencieuse"))
        c.spells.append(SpellItem(2, "Hold Person", "Enchantement", "1 action • 60 ft • VSM • Conc. 1 min • JDS Sag : paralysie"))
        c.spells.append(SpellItem(2, "Prayer of Healing", "Évocation", "10 min • 30 ft • V • Jusqu'à 6 créatures : 2d8 + mod. soins"))
        return c
    }
}
