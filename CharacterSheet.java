package com.roll20app.vttvault;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class CharacterSheet {

    public static final String[] ABILITY_KEYS = {"str", "dex", "con", "int", "wis", "cha"};
    public static final String[] ABILITY_LABELS = {
        "FORCE", "DEXTÉRITÉ", "CONSTITUTION", "INTELLIGENCE", "SAGESSE", "CHARISME"
    };
    public static final String[] ABILITY_SHORTS = {"FOR", "DEX", "CON", "INT", "SAG", "CHA"};

    public static final String[][] SKILLS_META = {
        {"acrobatics", "Acrobaties", "dex", "DEX"},
        {"arcana", "Arcanes", "int", "INT"},
        {"athletics", "Athlétisme", "str", "FOR"},
        {"stealth", "Discrétion", "dex", "DEX"},
        {"animalHandling", "Dressage", "wis", "SAG"},
        {"sleightOfHand", "Escamotage", "dex", "DEX"},
        {"history", "Histoire", "int", "INT"},
        {"intimidation", "Intimidation", "cha", "CHA"},
        {"investigation", "Investigation", "int", "INT"},
        {"medicine", "Médecine", "wis", "SAG"},
        {"nature", "Nature", "int", "INT"},
        {"perception", "Perception", "wis", "SAG"},
        {"insight", "Perspicacité", "wis", "SAG"},
        {"persuasion", "Persuasion", "cha", "CHA"},
        {"religion", "Religion", "int", "INT"},
        {"performance", "Représentation", "cha", "CHA"},
        {"survival", "Survie", "wis", "SAG"},
        {"deception", "Tromperie", "cha", "CHA"}
    };

    public static final int[] XP_TABLE = {
        0, 0, 300, 900, 2700, 6500, 14000, 23000, 34000, 48000, 64000,
        85000, 100000, 120000, 140000, 165000, 195000, 225000, 265000, 305000, 355000
    };

    public static class AttackItem {
        public String name;
        public String bonus;
        public String damage;

        public AttackItem(String name, String bonus, String damage) {
            this.name = name;
            this.bonus = bonus;
            this.damage = damage;
        }
    }

    public static class EquipmentItem {
        public String name;
        public int qty;

        public EquipmentItem(String name, int qty) {
            this.name = name;
            this.qty = qty;
        }
    }

    public static class FeatureItem {
        public String name;
        public String source;
        public String desc;

        public FeatureItem(String name, String source, String desc) {
            this.name = name;
            this.source = source;
            this.desc = desc;
        }
    }

    public static class SpellItem {
        public int level;
        public String name;
        public String school;
        public String notes;

        public SpellItem(int level, String name, String school, String notes) {
            this.level = level;
            this.name = name;
            this.school = school;
            this.notes = notes;
        }
    }

    public String id;
    public String name = "Nouveau Personnage";
    public String clazz = "Guerrier";
    public String subclass = "";
    public int level = 1;
    public String background = "";
    public String playerName = "";
    public String race = "";
    public String alignment = "";
    public String xp = "0";
    public boolean inspiration = false;

    public final Map<String, Integer> abilities = new HashMap<>();
    public final Map<String, Boolean> saveProfs = new HashMap<>();
    public final Map<String, Integer> skillProfs = new HashMap<>();

    public int ac = 10;
    public String speed = "9 m";
    public int hpMax = 10;
    public int hpCurrent = 10;
    public int hpTemp = 0;
    public String hitDiceTotal = "1d10";
    public String hitDiceCurrent = "1";
    public final boolean[] deathSuccess = new boolean[3];
    public final boolean[] deathFail = new boolean[3];

    public final Map<String, Integer> coins = new HashMap<>();
    public final List<AttackItem> attacks = new ArrayList<>();
    public final List<EquipmentItem> equipment = new ArrayList<>();
    public String proficiencies = "";

    public String traits = "";
    public String ideals = "";
    public String bonds = "";
    public String flaws = "";
    public String appearance = "";
    public String backstory = "";
    public final List<FeatureItem> features = new ArrayList<>();

    public String spellcastingClass = "";
    public String spellAbility = "none";
    public final int[] spellSlotsMax = new int[9];
    public final int[] spellSlotsUsed = new int[9];
    public final List<SpellItem> spells = new ArrayList<>();

    public CharacterSheet(String id) {
        this.id = id;
        for (String k : ABILITY_KEYS) {
            abilities.put(k, 10);
            saveProfs.put(k, false);
        }
        saveProfs.put("str", true);
        saveProfs.put("con", true);
        for (String c : Arrays.asList("cp", "sp", "ep", "gp", "pp")) {
            coins.put(c, 0);
        }
    }

    public int getAbility(String key) {
        Integer v = abilities.get(key);
        return v != null ? v : 10;
    }

    public void setAbility(String key, int value) {
        abilities.put(key, Math.max(1, Math.min(30, value)));
    }

    public int getSkillRank(String key) {
        Integer v = skillProfs.get(key);
        return v != null ? v : 0;
    }

    public static int getProficiencyBonus(int lvl) {
        int clamped = Math.max(1, Math.min(20, lvl));
        return (clamped - 1) / 4 + 2;
    }

    public static int getAbilityMod(int score) {
        return (int) Math.floor((score - 10) / 2.0);
    }

    public static String formatSigned(int n) {
        return n >= 0 ? "+" + n : String.valueOf(n);
    }

    public static String getTierLabel(int lvl) {
        if (lvl <= 4) return "Palier 1 (Apprentis)";
        if (lvl <= 10) return "Palier 2 (Héros locaux)";
        if (lvl <= 16) return "Palier 3 (Maîtres du royaume)";
        return "Palier 4 (Maîtres du monde)";
    }

    public JSONObject toJson() {
        JSONObject obj = new JSONObject();
        try {
            obj.put("id", id);
            obj.put("name", name);
            obj.put("class", clazz);
            obj.put("subclass", subclass);
            obj.put("level", level);
            obj.put("background", background);
            obj.put("playerName", playerName);
            obj.put("race", race);
            obj.put("alignment", alignment);
            obj.put("xp", xp);
            obj.put("inspiration", inspiration);
            obj.put("abilities", new JSONObject(abilities));
            obj.put("saveProfs", new JSONObject(saveProfs));
            obj.put("skillProfs", new JSONObject(skillProfs));
            obj.put("ac", ac);
            obj.put("speed", speed);
            obj.put("hp", new JSONObject().put("max", hpMax).put("current", hpCurrent).put("temp", hpTemp));
            obj.put("hitDiceTotal", hitDiceTotal);
            obj.put("hitDiceCurrent", hitDiceCurrent);
            obj.put("coins", new JSONObject(coins));
            obj.put("proficiencies", proficiencies);
            obj.put("rp", new JSONObject()
                .put("traits", traits).put("ideals", ideals).put("bonds", bonds).put("flaws", flaws));
            obj.put("appearance", appearance);
            obj.put("backstory", backstory);
            obj.put("spellcastingClass", spellcastingClass);
            obj.put("spellAbility", spellAbility);

            JSONArray slotsArr = new JSONArray();
            for (int i = 0; i < 9; i++) {
                slotsArr.put(new JSONObject().put("max", spellSlotsMax[i]).put("used", spellSlotsUsed[i]));
            }
            obj.put("spellSlots", slotsArr);

            JSONArray atkArr = new JSONArray();
            for (AttackItem a : attacks) {
                atkArr.put(new JSONObject().put("name", a.name).put("bonus", a.bonus).put("damage", a.damage));
            }
            obj.put("attacks", atkArr);

            JSONArray eqArr = new JSONArray();
            for (EquipmentItem e : equipment) {
                eqArr.put(new JSONObject().put("name", e.name).put("qty", e.qty));
            }
            obj.put("equipment", eqArr);

            JSONArray featArr = new JSONArray();
            for (FeatureItem f : features) {
                featArr.put(new JSONObject().put("name", f.name).put("source", f.source).put("desc", f.desc));
            }
            obj.put("features", featArr);

            JSONArray spArr = new JSONArray();
            for (SpellItem s : spells) {
                spArr.put(new JSONObject()
                    .put("level", s.level).put("name", s.name).put("school", s.school).put("notes", s.notes));
            }
            obj.put("spells", spArr);
        } catch (JSONException ignored) {
        }
        return obj;
    }

    public static CharacterSheet fromJson(JSONObject obj) {
        CharacterSheet c = new CharacterSheet(obj.optString("id", "char_" + System.currentTimeMillis()));
        c.name = obj.optString("name", "Personnage");
        c.clazz = obj.optString("class", "Guerrier");
        c.subclass = obj.optString("subclass", "");
        c.level = Math.max(1, Math.min(20, obj.optInt("level", 1)));
        c.background = obj.optString("background", "");
        c.playerName = obj.optString("playerName", "");
        c.race = obj.optString("race", "");
        c.alignment = obj.optString("alignment", "");
        c.xp = obj.optString("xp", "0");
        c.inspiration = obj.optBoolean("inspiration", false);
        c.ac = obj.optInt("ac", 10);
        c.speed = obj.optString("speed", "9 m");
        c.hitDiceTotal = obj.optString("hitDiceTotal", "1d10");
        c.hitDiceCurrent = obj.optString("hitDiceCurrent", "1");
        c.proficiencies = obj.optString("proficiencies", "");
        c.appearance = obj.optString("appearance", "");
        c.backstory = obj.optString("backstory", "");
        c.spellcastingClass = obj.optString("spellcastingClass", "");
        c.spellAbility = obj.optString("spellAbility", "none");

        JSONObject hpObj = obj.optJSONObject("hp");
        if (hpObj != null) {
            c.hpMax = hpObj.optInt("max", 10);
            c.hpCurrent = hpObj.optInt("current", 10);
            c.hpTemp = hpObj.optInt("temp", 0);
        }

        JSONObject abObj = obj.optJSONObject("abilities");
        if (abObj != null) {
            for (String k : ABILITY_KEYS) c.abilities.put(k, abObj.optInt(k, 10));
        }

        JSONObject spObj = obj.optJSONObject("saveProfs");
        if (spObj != null) {
            for (String k : ABILITY_KEYS) c.saveProfs.put(k, spObj.optBoolean(k, false));
        }

        JSONObject skObj = obj.optJSONObject("skillProfs");
        if (skObj != null) {
            for (String[] sk : SKILLS_META) c.skillProfs.put(sk[0], skObj.optInt(sk[0], 0));
        }

        JSONObject coinsObj = obj.optJSONObject("coins");
        if (coinsObj != null) {
            for (String coin : Arrays.asList("cp", "sp", "ep", "gp", "pp")) {
                c.coins.put(coin, coinsObj.optInt(coin, 0));
            }
        }

        JSONObject rpObj = obj.optJSONObject("rp");
        if (rpObj != null) {
            c.traits = rpObj.optString("traits", "");
            c.ideals = rpObj.optString("ideals", "");
            c.bonds = rpObj.optString("bonds", "");
            c.flaws = rpObj.optString("flaws", "");
        }

        JSONArray slotsArr = obj.optJSONArray("spellSlots");
        if (slotsArr != null) {
            for (int i = 0; i < Math.min(9, slotsArr.length()); i++) {
                JSONObject sl = slotsArr.optJSONObject(i);
                if (sl != null) {
                    c.spellSlotsMax[i] = sl.optInt("max", 0);
                    c.spellSlotsUsed[i] = sl.optInt("used", 0);
                }
            }
        }

        JSONArray atkArr = obj.optJSONArray("attacks");
        if (atkArr != null) {
            for (int i = 0; i < atkArr.length(); i++) {
                JSONObject a = atkArr.optJSONObject(i);
                if (a != null) c.attacks.add(new AttackItem(a.optString("name", ""), a.optString("bonus", "+0"), a.optString("damage", "")));
            }
        }

        JSONArray eqArr = obj.optJSONArray("equipment");
        if (eqArr != null) {
            for (int i = 0; i < eqArr.length(); i++) {
                JSONObject e = eqArr.optJSONObject(i);
                if (e != null) c.equipment.add(new EquipmentItem(e.optString("name", ""), e.optInt("qty", 1)));
            }
        }

        JSONArray featArr = obj.optJSONArray("features");
        if (featArr != null) {
            for (int i = 0; i < featArr.length(); i++) {
                JSONObject f = featArr.optJSONObject(i);
                if (f != null) c.features.add(new FeatureItem(f.optString("name", ""), f.optString("source", ""), f.optString("desc", "")));
            }
        }

        JSONArray spellsArr = obj.optJSONArray("spells");
        if (spellsArr != null) {
            for (int i = 0; i < spellsArr.length(); i++) {
                JSONObject s = spellsArr.optJSONObject(i);
                if (s != null) c.spells.add(new SpellItem(s.optInt("level", 1), s.optString("name", ""), s.optString("school", ""), s.optString("notes", "")));
            }
        }
        return c;
    }

    public static CharacterSheet createEsyPreset() {
        CharacterSheet c = new CharacterSheet("pdf_esy_lekalbar");
        c.name = "Esy Allah Lekalbar";
        c.clazz = "Thanatomancer Artificer";
        c.subclass = "Thanatomancer";
        c.level = 3;
        c.background = "Criminel (Tueur à gages)";
        c.race = "Lié à l'ombre";
        c.alignment = "Chaotique mauvais";
        c.xp = "882";

        c.abilities.put("str", 8);
        c.abilities.put("dex", 14);
        c.abilities.put("con", 16);
        c.abilities.put("int", 16);
        c.abilities.put("wis", 12);
        c.abilities.put("cha", 10);

        c.saveProfs.put("str", false);
        c.saveProfs.put("dex", false);
        c.saveProfs.put("con", true);
        c.saveProfs.put("int", true);
        c.saveProfs.put("wis", false);
        c.saveProfs.put("cha", false);

        c.skillProfs.put("arcana", 1);
        c.skillProfs.put("stealth", 1);
        c.skillProfs.put("investigation", 1);
        c.skillProfs.put("nature", 1);
        c.skillProfs.put("religion", 1);

        c.ac = 18;
        c.speed = "9 m";
        c.hpMax = 41;
        c.hpCurrent = 41;
        c.hitDiceTotal = "3d8";
        c.hitDiceCurrent = "3";

        c.coins.put("cp", 100);
        c.coins.put("sp", 45);
        c.coins.put("ep", 0);
        c.coins.put("gp", 95);
        c.coins.put("pp", 0);

        c.attacks.add(new AttackItem("Trait de feu", "+4", "1d10 feu"));
        c.attacks.add(new AttackItem("Scalpel", "+4", "1d4+2 perforant"));
        c.attacks.add(new AttackItem("Catapulte", "DC12", "3d8 contondant"));
        c.attacks.add(new AttackItem("Arbalète légère", "+4", "1d8+2 perforant"));
        c.attacks.add(new AttackItem("Dague +1", "+5", "1d4+3"));

        c.equipment.add(new EquipmentItem("Sac à dos", 1));
        c.equipment.add(new EquipmentItem("Kit d'empoisonneur", 1));
        c.equipment.add(new EquipmentItem("Thieves' Tools", 1));
        c.equipment.add(new EquipmentItem("Tinker's Tools", 1));
        c.equipment.add(new EquipmentItem("Alchemist's Supplies", 1));
        c.equipment.add(new EquipmentItem("Torche", 10));
        c.equipment.add(new EquipmentItem("Scalpel", 2));
        c.equipment.add(new EquipmentItem("Vêtements communs sombres avec une capuche", 1));
        c.equipment.add(new EquipmentItem("Carreaux d'arbalète", 180));
        c.equipment.add(new EquipmentItem("Rations", 11));
        c.equipment.add(new EquipmentItem("Boîte d'allume-feu", 1));
        c.equipment.add(new EquipmentItem("Bouclier", 1));
        c.equipment.add(new EquipmentItem("Arbalète légère", 6));
        c.equipment.add(new EquipmentItem("Armure d'écailles", 1));
        c.equipment.add(new EquipmentItem("Corde en chanvre (15 m)", 1));
        c.equipment.add(new EquipmentItem("Fiole", 3));
        c.equipment.add(new EquipmentItem("Gourde", 1));
        c.equipment.add(new EquipmentItem("Cruche alchimique", 1));
        c.equipment.add(new EquipmentItem("Sac sans fond", 1));
        c.equipment.add(new EquipmentItem("Cimeterres", 4));
        c.equipment.add(new EquipmentItem("Armure de cuir cloutée", 1));
        c.equipment.add(new EquipmentItem("Lance", 12));
        c.equipment.add(new EquipmentItem("Épée courte", 6));
        c.equipment.add(new EquipmentItem("Épée longue", 4));
        c.equipment.add(new EquipmentItem("Dague +1", 1));

        c.proficiencies = "OUTIL: Alchemist's Supplies, Thieves' Tools, Tinker's Tools\nARMURE: Armures légères, Armures intermédiaires, Boucliers\nARME: Simple weapons";
        c.traits = "« Une mort propre exige la même précision qu'une greffe réussie. »";
        c.ideals = "Pragmatisme. « La morale est un luxe de ceux qui ont encore un cœur qui bat. L'efficacité et le contrat sont les seules vraies lois. »";
        c.bonds = "Le Maître de l'Ombre. « Je retrouverai ceux qui m'ont transformé. Que ce soit pour les remercier ou pour disséquer leurs créations. »";
        c.flaws = "Perfectionnisme Macabre. « Je refuse de laisser un corps rare intact sur un champ de bataille s'il contient des composants d'exception, même si cela me ralentit ou choque mes soi-disant alliés. »";
        c.appearance = "Lié à l'ombre vêtu de vêtements communs sombres avec une capuche et d'une armure d'écailles.";
        c.backstory = "Thanatomancer Artificer niv. 3. Points Mortis : 2 max (DD 12). Imprégnations : Sac sans fond, Baguette des secrets, Baguette de détection de la magie, Cruche alchimique.";

        c.features.add(new FeatureItem("Voile d'ombre", "Lié à l'ombre", "En lumière faible ou obscurité, action bonus pour devenir invisible jusqu'à attaque, sort ou lumière vive (1/repos long)."));
        c.features.add(new FeatureItem("Fantôme dans la machine", "Lié à l'ombre", "Maîtrise de la compétence Discrétion."));
        c.features.add(new FeatureItem("Amélioration mécanique", "Lié à l'ombre", "Robustesse améliorée (+1 PV/niv), Force augmentée (+2 FOR), Mobilité améliorée (+1,50 m, +1 DEX) ou Sens étendus (vision noir 18 m)."));
        c.features.add(new FeatureItem("Accointances avec la pègre", "Criminel", "Contact fiable servant d'agent de liaison avec un réseau criminel."));
        c.features.add(new FeatureItem("Wraith's Reflex (1 Mortis, réaction)", "Thanatomancer", "Quand touché au CaC, réaction + 1 Mortis : téléportation 4,50 m sans attaque d'opportunité."));
        c.features.add(new FeatureItem("Artificiel vivant", "Artificier", "Avantage JDS poison, résistance poison, immunité maladies, pas besoin de manger/boire/respirer, repos long en 4h."));
        c.features.add(new FeatureItem("Veil Techniques (Mortis)", "Thanatomancer", "Points Mortis : 2 max (+1/niv dès niv. 3), récupérés au repos long, 1/tour, DD 12."));
        c.features.add(new FeatureItem("Bricolage magique", "Artificier", "Action sur objet TP non magique : lumière, message 6 s, odeur/son 3 m ou effet visuel/texte."));
        c.features.add(new FeatureItem("Corrupting Essence (1 Mortis)", "Thanatomancer", "+3 dégâts nécrotiques (mod. INT) et +2 dégâts nécrotiques (maîtrise) au coup suivant avant fin du prochain tour."));
        c.features.add(new FeatureItem("Précision du prédateur", "Trait", "1/tour contre cible surprise ou n'ayant pas agi au round 1 : +mod. DEX + maîtrise dégâts nécrotiques et pas de réactions."));

        c.spellcastingClass = "Thanatomancer Artificer";
        c.spellAbility = "int";
        c.spellSlotsMax[0] = 3;
        c.spells.add(new SpellItem(0, "Réparation", "Transmutation", "1 min • Contact • VSM • Répare fissure <= 30 cm"));
        c.spells.add(new SpellItem(0, "Malcorith's Grim Gaze", "Divination", "1 min • VS • JDS Sag DD 12 : pensées + avantage"));
        c.spells.add(new SpellItem(0, "Trait de feu", "Évocation", "1 action • 36 m • VS • 1d10 feu"));
        c.spells.add(new SpellItem(0, "Toll the Dead", "Nécromancie", "18 m • VS • JDS Sag DD 12 : 1d8 ou 1d12 nécrotique"));
        c.spells.add(new SpellItem(0, "Soul Scythe", "Nécromancie", "1 action • 9 m • VS • JDS Cha DD 12 : 1d8 nécrotique, -3 m vitesse"));
        c.spells.add(new SpellItem(1, "Identification", "Divination", "1 min • Contact • VSM • Propriétés et sorts d'un objet"));
        c.spells.add(new SpellItem(1, "Catapulte", "Transmutation", "1 action • 60 ft • S • Objet 500 g-2,5 kg sur 27 m : 3d8 contondant"));
        c.spells.add(new SpellItem(1, "Alarme", "Abjuration", "1 min • 9 m • VSM • 8 h • Alerte mentale 1,5 km ou audible 18 m"));
        c.spells.add(new SpellItem(1, "Graisse", "Conjuration", "1 action • 60 ft • VSM • 1 min • Carré 3 m terrain difficile + JDS Dex"));
        c.spells.add(new SpellItem(1, "False Life", "Nécromancie", "1 action • VSM • 1 h • +1d4+4 PV temporaires"));
        c.spells.add(new SpellItem(1, "Inflict Wounds", "Nécromancie", "1 action • VS • Attaque mêlée (+4) : 3d10 nécrotiques"));
        return c;
    }

    public static CharacterSheet createZurvekPreset() {
        CharacterSheet c = new CharacterSheet("pdf_zurvek_voidcarve");
        c.name = "Zurvek Voidcarve (copy)";
        c.clazz = "Pugiliste";
        c.level = 3;
        c.background = "Chasseur de primes urbain";
        c.race = "Greffé";
        c.alignment = "Neutre";
        c.xp = "882";

        c.abilities.put("str", 16);
        c.abilities.put("dex", 12);
        c.abilities.put("con", 16);
        c.abilities.put("int", 10);
        c.abilities.put("wis", 10);
        c.abilities.put("cha", 8);

        c.saveProfs.put("str", true);
        c.saveProfs.put("dex", false);
        c.saveProfs.put("con", true);
        c.saveProfs.put("int", false);
        c.saveProfs.put("wis", false);
        c.saveProfs.put("cha", false);

        c.skillProfs.put("athletics", 1);
        c.skillProfs.put("insight", 2);

        c.ac = 16;
        c.speed = "9 m";
        c.hpMax = 28;
        c.hpCurrent = 28;
        c.hitDiceTotal = "3d8";
        c.hitDiceCurrent = "3";

        c.coins.put("cp", 100);
        c.coins.put("sp", 94);
        c.coins.put("ep", 44);
        c.coins.put("gp", 47);
        c.coins.put("pp", 0);

        c.attacks.add(new AttackItem("Frappe à main nue", "+5", "1d6+3 contondant"));
        c.attacks.add(new AttackItem("Queue de scorpion", "+5", "1d4 perforant + poison"));
        c.attacks.add(new AttackItem("Enchaînement", "+5", "1d6+3 contondant"));

        c.equipment.add(new EquipmentItem("Armure de cuir", 1));
        c.equipment.add(new EquipmentItem("Outils de forgeron", 1));
        c.equipment.add(new EquipmentItem("Sac de couchage", 1));
        c.equipment.add(new EquipmentItem("Torches", 10));
        c.equipment.add(new EquipmentItem("Outre d'eau", 1));
        c.equipment.add(new EquipmentItem("Boîte à amadou", 1));
        c.equipment.add(new EquipmentItem("Vêtements de chasseur de primes", 1));
        c.equipment.add(new EquipmentItem("Bandages de combat", 1));
        c.equipment.add(new EquipmentItem("Ration", 10));
        c.equipment.add(new EquipmentItem("Gamelle", 1));
        c.equipment.add(new EquipmentItem("Corde de chanvres (15 m)", 1));
        c.equipment.add(new EquipmentItem("Sac à dos", 1));
        c.equipment.add(new EquipmentItem("Potion de soin", 0));

        c.proficiencies = "OUTIL: Cornemuse, Smith's Tools, Trousse de déguisement, Échecs draconiques\nLANGUE: Commun, Orc\nARMURE: Armures légères\nARME: Arbalète de poing, Armes courantes, Armes improvisées, Fouet";
        c.traits = "« Je résous la plupart de mes problèmes en frappant très fort dessus. Si ça ne marche pas, c'est juste que je n'ai pas frappé assez fort. »";
        c.ideals = "Loyauté envers la meute. « La vraie force ne se mesure pas à ce que l'on peut détruire, mais à ceux que l'on est capable de garder en vie. »";
        c.bonds = "Les compagnons d'armes. « Mes alliés sont ma seule vraie famille; je raserais une ville entière si l'un d'eux était en danger. »";
        c.flaws = "Impulsivité brutale. « La réflexion m'est étrangère: face à un choix, une énigme ou une insulte, mon premier réflexe est toujours la violence. »";
        c.appearance = "Posture imposante et voûtée vers l'avant, épaules larges massives. Torse nu balaffré de cicatrices, bandages de combat usés serrés autour des mains et poignets, pantalon de toile renforcée.";
        c.backstory = "Greffé Pugiliste niv. 3, chasseur de primes urbain jovial en paix mais d'une férocité absolue au combat.";

        c.features.add(new FeatureItem("Résilience cousue dans la chair", "Greffé", "Résistance dégâts poison, immunité maladies. Sans armure : CA = 13 + mod. CON (16)."));
        c.features.add(new FeatureItem("Type de créature (Créature artificielle)", "Greffé", "Considéré également comme Créature artificielle (Construct)."));
        c.features.add(new FeatureItem("Tête Dure (Iron Chin)", "Pugiliste", "Armure légère ou sans armure, sans bouclier : CA = 12 + mod. CON (15 ; 16 via Résilience)."));
        c.features.add(new FeatureItem("Reconstruction adaptative", "Greffé", "Remplace un membre par celui d'une créature de même taille jusqu'à fin du repos long."));
        c.features.add(new FeatureItem("Harmonisation symbiotique", "Greffé", "Détache une greffe magique sans rituel ; max harmonisations réduit de 1 pendant 30 jours."));
        c.features.add(new FeatureItem("Intention masquée", "Greffé", "Maîtrise kit de déguisement + Tromperie, Intuition, Intimidation ou Persuasion."));
        c.features.add(new FeatureItem("Origines disparates", "Greffé", "Queue de scorpion (action bonus, 1,5 m) : 1d4 perforant + JDS CON ou 1d4 poison (mod. FOR/repos long)."));
        c.features.add(new FeatureItem("Pugilat", "Pugiliste", "Frappes à mains nues / armes de pugiliste : 1d6+3 contondant + frappe/lutte en action bonus."));
        c.features.add(new FeatureItem("Connexion", "Historique", "Contact dans toute ville visitée pour obtenir des informations."));
        c.features.add(new FeatureItem("Connaissance des rue", "Pugiliste (Niv. 2)", "Faire la fête/boxer compte comme activité légère ; après 8h de fête, impossible de se perdre en ville."));
        c.features.add(new FeatureItem("Amoché mais debout", "Pugiliste", "Sous la moitié des PV max : PV temp = niveau + mod. CON et récupère tous les points Cran (1/repos court ou long)."));
        return c;
    }

    public static CharacterSheet createMaelorPreset() {
        CharacterSheet c = new CharacterSheet("pdf_maelor_relique");
        c.name = "Maelor";
        c.clazz = "Domaine de la Relique vivante";
        c.subclass = "Domaine de la Relique vivante";
        c.level = 3;
        c.background = "Sage (Bibliothécaire)";
        c.race = "Éthérien Lumineux";
        c.alignment = "Loyal bon";
        c.xp = "882";

        c.abilities.put("str", 8);
        c.abilities.put("dex", 8);
        c.abilities.put("con", 14);
        c.abilities.put("int", 14);
        c.abilities.put("wis", 16);
        c.abilities.put("cha", 14);

        c.saveProfs.put("str", false);
        c.saveProfs.put("dex", false);
        c.saveProfs.put("con", true);
        c.saveProfs.put("int", false);
        c.saveProfs.put("wis", true);
        c.saveProfs.put("cha", true);

        c.skillProfs.put("arcana", 1);
        c.skillProfs.put("history", 1);
        c.skillProfs.put("insight", 1);
        c.skillProfs.put("medicine", 1);
        c.skillProfs.put("perception", 1);
        c.skillProfs.put("religion", 1);

        c.ac = 15;
        c.speed = "9 m";
        c.hpMax = 20;
        c.hpCurrent = 20;
        c.hitDiceTotal = "3d8";
        c.hitDiceCurrent = "3";

        c.coins.put("cp", 100);
        c.coins.put("sp", 44);
        c.coins.put("ep", 37);
        c.coins.put("gp", 13);
        c.coins.put("pp", 0);

        c.attacks.add(new AttackItem("Blessure", "+5", "3d10 nécrotique"));
        c.attacks.add(new AttackItem("Flamme sacrée", "DC13", "1d8 radiant"));
        c.attacks.add(new AttackItem("Trait de décomposition", "DC13", "1d8 nécrotique"));
        c.attacks.add(new AttackItem("Soins", "+5", "1d8+3 soins"));
        c.attacks.add(new AttackItem("Éclair traçant", "+5", "4d6 radiant"));
        c.attacks.add(new AttackItem("Flamme lugubre", "+5", "2d8 nécrotique"));
        c.attacks.add(new AttackItem("Prayer of Healing", "+5", "2d8+3 Healing"));
        c.attacks.add(new AttackItem("Mot de guérison", "+5", "1d4+3 soins"));
        c.attacks.add(new AttackItem("Masse d'armes", "+3", "1d6+1 contondant"));
        c.attacks.add(new AttackItem("Dague", "+3", "1d4+1 perforant"));
        c.attacks.add(new AttackItem("Arbalète légère", "+3", "1d8+1"));

        c.equipment.add(new EquipmentItem("Petit couteau", 1));
        c.equipment.add(new EquipmentItem("Boîte d'allume-feu", 1));
        c.equipment.add(new EquipmentItem("Dague", 1));
        c.equipment.add(new EquipmentItem("Habits de cérémonie", 1));
        c.equipment.add(new EquipmentItem("Gourde", 1));
        c.equipment.add(new EquipmentItem("Carreaux", 20));
        c.equipment.add(new EquipmentItem("Encensoir", 1));
        c.equipment.add(new EquipmentItem("Sac d'ecclésiastique", 1));
        c.equipment.add(new EquipmentItem("Bouteille d'encre noire", 1));
        c.equipment.add(new EquipmentItem("Symbole sacré", 1));
        c.equipment.add(new EquipmentItem("Plume d'écriture", 1));
        c.equipment.add(new EquipmentItem("Lettre d'un collègue mort", 1));
        c.equipment.add(new EquipmentItem("Bouclier", 1));
        c.equipment.add(new EquipmentItem("Couverture", 1));
        c.equipment.add(new EquipmentItem("Boîte pour l'aumône", 1));
        c.equipment.add(new EquipmentItem("Bâtonnet d'encens", 2));
        c.equipment.add(new EquipmentItem("Vêtements communs", 1));
        c.equipment.add(new EquipmentItem("Armure d'écailles", 1));
        c.equipment.add(new EquipmentItem("Bourse", 1));
        c.equipment.add(new EquipmentItem("Sac à dos", 1));
        c.equipment.add(new EquipmentItem("Rations", 2));
        c.equipment.add(new EquipmentItem("Bougie", 10));
        c.equipment.add(new EquipmentItem("Masse d'armes", 1));
        c.equipment.add(new EquipmentItem("Arbalète légère", 1));

        c.proficiencies = "OUTIL: Matériel de calligraphe, Outils de potier\nLANGUE: Commun, Draconique, Elfique, Sylvestre\nARMURE: Armures intermédiaires, Armures légères, Boucliers\nARME: Armes courantes";
        c.traits = "J'ai lu tous les livres des plus grandes bibliothèques du monde, ou du moins je me vante de l'avoir fait. Je suis habitué à aider ceux qui ne sont pas aussi intelligents que moi, et j'explique patiemment tout et n'importe quoi aux autres.";
        c.ideals = "Beauté. Ce qui est beau nous montre au-delà de cela ce qui est vrai (Bon).";
        c.bonds = "J'ai cherché toute ma vie la réponse à une question.";
        c.flaws = "La plupart des gens crient et courent quand ils voient un démon. Moi je m'arrête et je prends des notes sur son anatomie.";
        c.appearance = "Éthérien Lumineux en armure d'écailles et habits de cérémonie, portant symbole sacré et encensoir.";
        c.backstory = "Sage bibliothécaire du Domaine de la Relique vivante (niv. 3), cherchant la réponse à une question posée par un collègue défunt.";

        c.features.add(new FeatureItem("Vision dans le noir", "Éthérien Lumineux", "Vision dans le noir à 36 m (nuances de gris)."));
        c.features.add(new FeatureItem("Ouïe éthérée", "Éthérien Lumineux", "Entend ce qui se passe sur le plan Éthéré dans un rayon de 9 m."));
        c.features.add(new FeatureItem("Résilience lunaire", "Éthérien Lumineux", "Maîtrise Arcanes et avantage JDS contre l'état charmé."));
        c.features.add(new FeatureItem("Rayonnement lunaire", "Éthérien Lumineux (Niv. 3)", "Lance rayon de lune (Cha) 1/repos long ou via emplacement de sort."));
        c.features.add(new FeatureItem("Réapprovisionnement divin", "Domaine", "Action bonus + Conduit divin : récupère un emplacement de sort <= moitié bonus maîtrise arrondi sup. (1/repos long)."));
        c.features.add(new FeatureItem("Héritage sacré", "Domaine", "Maîtrise JDS Constitution + 2 outils d'artisan."));
        c.features.add(new FeatureItem("Conduit divin : vague de pureté", "Domaine", "Purge jusqu'à 3 créatures à <= 9 m d'un état (aveuglé, assourdi, paralysé, pétrifié, empoisonné, charmé), maladie ou malédiction."));
        c.features.add(new FeatureItem("Affinité avec l'énergie négative", "Domaine", "Avantage JDS contre les effets de vieillissement."));
        c.features.add(new FeatureItem("Conduit divin : renvoi des morts-vivants", "Clerc", "Action + symbole sacré à <= 9 m : JDS Sag ou mort-vivant renvoyé 1 min."));
        c.features.add(new FeatureItem("Chercheur", "Sage", "Sait où et auprès de qui trouver une information ou un savoir."));
        c.features.add(new FeatureItem("Conduit divin", "Clerc (Niv. 2)", "Récupéré sur repos court ou long ; DD égal au DD de sorts."));
        c.features.add(new FeatureItem("Rituel", "Clerc", "Peut lancer en rituel tout sort de clerc préparé portant la mention rituel."));
        c.features.add(new FeatureItem("Incarnation divine", "Domaine", "Corps comme symbole sacré/focaliseur et avantage Persuasion avec les dévots."));
        c.features.add(new FeatureItem("Incorporel", "Éthérien Lumineux", "Action : incorporel jusqu'à la fin du tour (1/repos long)."));

        c.spellcastingClass = "Clerc";
        c.spellAbility = "wis";
        c.spellSlotsMax[0] = 4;
        c.spellSlotsMax[1] = 2;
        c.spells.add(new SpellItem(0, "Thaumaturgie", "Transmutation", "Action • 9 m • V • 1 min (3 effets max)"));
        c.spells.add(new SpellItem(0, "Flamme sacrée", "Évocation", "Action • 18 m • VS • JDS Dex : 1d8 radiant (ignore abris)"));
        c.spells.add(new SpellItem(0, "Assistance", "Divination", "1 action • Contact • VS • Conc. 1 min • +1d4 test carac."));
        c.spells.add(new SpellItem(1, "Bénédiction", "Enchantement", "Action • 9 m • VSM • Conc. 1 min • 3 créatures : +1d4 attaques/JDS"));
        c.spells.add(new SpellItem(1, "Mot de guérison", "Évocation", "Bonus • 18 m • V • 1d4 + mod. soins"));
        c.spells.add(new SpellItem(1, "Flamme lugubre", "Nécromancie", "1 action • 9 m • VS • 2d8 + mod. nécrotique (ou soin mort-vivant)"));
        c.spells.add(new SpellItem(1, "Fléau", "Enchantement", "Action • 9 m • VSM • Conc. 1 min • JDS Cha : -1d4 attaques/JDS"));
        c.spells.add(new SpellItem(1, "Soins", "Évocation", "Action • Contact • VS • 1d8 + mod. soins"));
        c.spells.add(new SpellItem(1, "Cérémonie", "Abjuration", "1 h • Contact • VSM • Rites religieux"));
        c.spells.add(new SpellItem(1, "Sanctuaire", "Abjuration", "Bonus • 9 m • VSM • 1 min • JDS Sag pour cibler"));
        c.spells.add(new SpellItem(1, "Purify Food and Drink", "Transmutation", "Action • 10 ft • VS • Purifie nourriture et boisson"));
        c.spells.add(new SpellItem(1, "Bouclier de la foi", "Abjuration", "Bonus • 18 m • VSM • Conc. 10 min • +2 CA"));
        c.spells.add(new SpellItem(1, "Trait de décomposition", "Évocation", "1 action • 36 m • VSM • Conc. 1 min • 1d8 + 1d4/tour nécrotique"));
        c.spells.add(new SpellItem(1, "Detect Evil and Good", "Divination", "1 action • Self • VS • Conc. 10 min • Détection à 30 ft"));
        c.spells.add(new SpellItem(1, "Détection de la magie", "Divination", "1 action • Perso • VS • Conc. 10 min • Détecte magie 9 m"));
        c.spells.add(new SpellItem(1, "Blessure", "Nécromancie", "Action • Contact • VS • Attaque mêlée sort : 3d10 nécrotique"));
        c.spells.add(new SpellItem(1, "Éclair traçant", "Évocation", "1 action • 120 ft • VS • 4d6 radiant + avantage prochaine attaque"));
        c.spells.add(new SpellItem(2, "Calm Emotions", "Enchantement", "Action • 60 ft • VS • Conc. 1 min • JDS Cha (sphère 20 ft)"));
        c.spells.add(new SpellItem(2, "Silence", "Illusion", "1 action • 120 ft • VS • Conc. 10 min • Sphère 20 ft silencieuse"));
        c.spells.add(new SpellItem(2, "Hold Person", "Enchantement", "1 action • 60 ft • VSM • Conc. 1 min • JDS Sag : paralysie"));
        c.spells.add(new SpellItem(2, "Prayer of Healing", "Évocation", "10 min • 30 ft • V • Jusqu'à 6 créatures : 2d8 + mod. soins"));
        return c;
    }
}
