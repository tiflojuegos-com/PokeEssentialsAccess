module PokeAccess
  # Tectonic's event names: an editor name is a list of the flags its scripts read in it (resetfollower,
  # resettrainer(4), update, stinkable, timelinked, size(2,1), DARKBLOCK, timeteleporterfake, ...) with the mapper's
  # note after a dash ("update -- flying bird"), none of them a name. The flags and the note go, so the locator names
  # the event as core does one with no name of its own (its speaker, its trainer's battle, its sheet); a trainer flag
  # leaves the stock Trainer, which names it by its battle, whatever the mapper wrote beside it ("resettrainer(4)ace",
  # "trainer(4) factory nerd 1"), and a follower(...) flag leaves nothing of the mapper's label ("imogeneAbattle --
  # follower(...)"). A Pokemon the game sets up to cry when talked to (a trainer's, which followerEventGraphicSwap puts
  # in place of the placeholder its follower(...) flag marks, or one on its own), or one a follower's sheet shows
  # ("vespfollower", "Overworld Eevee"), is named by its species and its trainer; a trainer the editor name gives by
  # class and name, an avatar by its species, and the objects some flags stand for by them. One of the cast is named
  # without what the mapper added ("Farid true", "Candy after meeting"), and whoever the mapper calls by what they are for
  # or what he makes of them ("Goldeen trade") names no one: the class of their sheet does. A PokEstate box
  # placeholder still wearing its placeholder sheet and a fake wall that still looks like wall are left out (hidden?).
  module TecNaming
    # The mapper's note: what follows a dash set apart by spaces, or one the flags before it left first.
    NOTE = /(?:\A|\s+)-{1,2}\s.*\z/
    # The flags the game's scripts read in an event's name (Game_Event and the Chasm event helpers), and the mapper's
    # words for what an event hides, which no sighted player reads.
    FLAGS = /(?:reset)?(?:cursed|villain|paged|randomnpc)?follower(?:pkmn|\([^)]*\))?|PHA\([^)]*\)|
             (?:distant)?trainer\s*\(\s*\d+\s*\)|distanttrainer|reset|update|stinkable|timelinked|
             darkblock(?:invert)?|timeteleporter(?:fake)?|ambushable|trippable|turnstile|sewageflip|erodable|
             passablemult|regulartone|offset|noxray|(?:outdoor|abyss|condensed)light|goldenglow|lighteffect|
             hiddenitem|\Ahidden\s+(?:ladder\s+center|strike\s+tutor)\z|\Asecret\s+switch\z|
             counter\s*\(\s*\d+\s*\)|reflection\s*\(\s*\d+\s*\)|sizec?\s*\(\s*\d+\s*,\s*\d+\s*\)/ix
    # The flag that marks a trainer by its sight range.
    TRAINER = /trainer\s*\(\s*\d+\s*\)/i

    # The mapper's notes that only say what the event shows (never one that tells what it hides, as "Fake wall"), and the
    # objects an editor name's flag stands for, by the flag: the words they are said by.
    SHOWN = [[/-\s*One way gate\z/i, :tec_one_way_gate], [/-\s*Growing Sunflower\z/i, :tec_sunflower],
             [/-\s*Binoculars\z/i, :tec_binoculars]]
    OBJECTS = [[/candyrock/i, :tec_candy_rock], [/crystalglow/i, :tec_warp_crystal], [/pushboulder/i, :loc_big_rock],
               [/boulderhole/i, :tec_boulder_hole], [/dragoncandle/i, :tec_dragon_candle], [/newstv/i, :loc_sign_tv],
               [/\Aspacetimeshard\z/i, :tec_space_time_shard]]
    # The light an event with no sheet casts; on one with a sheet it only falls on who or what stands there.
    LIGHT = /\A(?:outdoor|abyss|condensed)?light(?:\(\w+\))?\z/i
    # The sheets of objects whose name no flag gives, by the sheet: the words they are said by.
    SHEETS = [[/\AObject_\w*Brazier\z/i, :tec_brazier], [/\AObject_PlayerBoat\z/i, :tec_boat],
              [/\AObject_LoosePaper/i, :rv_thing_paper]]
    # The game's own sheets of townsfolk, by what each draws: the word => the sheets.
    LOOKS = {
      :loc_look_man => %w[NPC01 NPC02 NPC04 NPC07 NPC10 NPC11 NPC21 NPC25 NPC28 NPC30 NPC31 NPC36 NPC37 NPC40 NPCClerk NPCMan
                          NPCMan_1 NPCMan_2 NPC_050 NPC_091 NPC_096 NPC_102 NPC_106 NPC_109 NPC_110 NPC_111 NPC_119
                          DP_Beta015 DP_Beta016 DP_Beta017],
      :loc_look_woman => %w[NPC05 NPC13 NPC14 NPC15 NPC16 NPC17 NPC19 NPC20 NPC22 NPC23 NPC24 NPC33 NPC39 NPCWoman NPCWoman_1
                            NPC_052 NPC_092 NPC_097 NPC_103 NPC_107 NPC_108 NPC_112 NPC_116 NPC_117 DP_Beta011 DP_Beta012
                            DP_Beta013],
      :loc_look_old_man => %w[NPC_074 NPC_075 NPC_100 DP_Beta018],
      :loc_look_old_woman => %w[NPC03 NPC_076 NPC_077 NPC_101 DP_Beta019],
      :loc_look_boy => %w[NPC12 NPC_093 NPC_094 NPC_095 NPC_104 DP_Beta002 DP_Beta003 DP_Beta006 DP_Beta008 DP_Beta009 DP_Beta014],
      :loc_look_girl => %w[NPC_090 NPC_098 NPC_105 DP_Beta005 DP_Beta007],
      :loc_look_little_boy => %w[NPC09 NPC_059 NPC_060 DP_Beta000],
      :loc_look_little_girl => %w[NPC_061 NPC_062 DP_Beta001],
      :loc_look_officer => %w[NPC06], :loc_look_captain => %w[NPC38 NPC_118],
      :loc_look_nurse => %w[NPC08 NPC_115_Nurse_1 NPC_115_Nurse_2], :loc_shopkeeper => %w[NPC_113_Mart_M NPC_114_Mart_F]
    }
    # A crystal reservoir, whose glow and hidden-item flags name nothing (revealCrystalClimb), and the crystals it makes
    # grow, by whether they bear a climber yet.
    RESERVOIR = /crystalglowsize/i
    CLIMB = /\ARCC\b/
    # The Crumbling Canyon's soil for a Latent Seed: bare by its sheet, else grown.
    LATENT_SOIL = /\Alatentsoil\z/i
    BARE_SOIL = /\Aberrytreewet\z/i
    # An item the event hands over, whose flags (a glow) name nothing.
    ITEM = /hiddenitem|\bitem\s*:/i
    # The sheet the PokEstate's box placeholders wear until the game dresses them as a Pokemon of the boxes.
    PLACEHOLDER = /\A00Overworld Placeholder\z/i
    # A fake wall, by its note and the sheet it wears while it shows as wall, and the unseen trigger beside one.
    FAKE_WALL = /-\s*Fake wall\z/i
    WALL_SHEET = /\AObject_IllusoryWall\z/i
    FAKE_TRIGGER = /-\s*Fake wall trigger\z/i
    # An avatar's sheet, zAvatar_<SPECIES> (a form's number after it).
    AVATAR = /\AzAvatar_([A-Z0-9]+)/
    # A follower's sheet, Followers/<SPECIES> or the shiny folder's (a form's number after it).
    FOLLOWER_SHEET = /\AFollowers(?: shiny)?\/([A-Z0-9]+)(?:_\d+)?\z/

    # A sheet of one of the cast's own, the name after its kind: "Trainer_Yezera", "Leader_Lambert", "CHALLENGER_Vanya".
    CAST_SHEET = /\A(?:Trainer|TRAINER|Leader|CHALLENGER|CHAMPION|FORMERCHAMP|SEEKER)_([A-Z][a-z]+|[A-Z]+)/
    # The rest of the cast, who wear a sheet others wear too, by the word of theirs in the editor's name.
    CAST = /\b(Tamarind|Jovan|Farid|Connor)\b/i
    # The sheets of the masked villains, whoever hides under them, whom only the editor's name and one sheet's file tell:
    # they go by the name of their class.
    MASKED = /\AMASKEDVILLAIN|_Masked\z/
    MASKED_CLASS = :MASKEDVILLAIN
    # What the mapper added to a name that is one: where a fight is held, a copy's number.
    PREFIX = /\AFight\sClub\s/
    COPY_NUMBER = /([^\d\s])\s\d{1,2}\z/
    # Editor names that only note what someone is for or what the mapper makes of them: they name no one.
    NOTES = /\b(?:trade|trae|sale|purchase|gift(?:er)?|giver|wanter|bounty|quest|tutor|tutorializer|explainer|NPC|event|
             fallback|choice|finder|fan|fanboy|hater|lover|admirer|enjoyer|appreciator|preferrer|curious|complainer|spoiler|
             spotter|wonderer|fearer|user|shill|lesbian|guy|gal|bro|seller|vendor|filterer)\z|
             \A(?:Personality|Scummy|Scalping|Abusive|Terrible|Sus|Jealous|Indecisive|Annoyed|larper)\b/xi

    # The cry a Pokemon's live page plays (createPokemonInteractionEventPage writes it): its species.
    CRY = /Pokemon\.play_cry\(\s*:(\w+)/
    # The trainer a follower flag names (follower, cursedfollower, resetcursedfollower: (:CLASS, "Name", ...)).
    FOLLOWER = /follower\(\s*:\w+\s*,\s*"([^"]+)"/i
    # An editor name that is a trainer class and a name ("COOLTRAINER_F3 Leah").
    CLASS_AND_NAME = /\A([A-Z][A-Z0-9]*(?:_[A-Z0-9]+)*)\s+([A-Z][\w'.-]*)\z/
    # The avatar command the compiler reads in an editor name (PHA(SPECIES, ...)).
    PHA = /PHA\(\s*([A-Z][A-Z0-9_]*)/

    # A Pokemon by the cry its page plays or the sheet a follower shows (with its trainer, for a follower), a trainer
    # by the class and name its editor name gives, a masked villain by the class alone, an avatar's species by its sheet or command, or the words for an
    # object its editor name flags; nil for any other event.
    def self.name(ev)
      mon = pokemon(ev) || follower_sheet(ev)
      return mon if mon
      own = ev.name.to_s.strip
      who = own =~ CLASS_AND_NAME ? trainer(own) : nil
      return who if who
      return PokeAccess::Locator.trainer_class_name(MASKED_CLASS) if ev.character_name.to_s =~ MASKED
      sp = ev.character_name.to_s =~ AVATAR || own =~ PHA ? species($1) : nil
      return sp if sp
      grown = growth(ev, own)
      return PokeAccess::I18n.t(grown) if grown
      drawn = SHEETS.find { |re, _k| ev.character_name.to_s =~ re }
      return PokeAccess::I18n.t(drawn[1]) if drawn
      shown = SHOWN.find { |re, _k| own =~ re }
      return PokeAccess::I18n.t(shown[1]) if shown
      return nil if own =~ ITEM
      hit = OBJECTS.find { |re, _k| own =~ re }
      return PokeAccess::I18n.t(hit[1]) if hit
      own =~ LIGHT && ev.character_name.to_s.empty? ? PokeAccess::I18n.t(:tec_light) : nil
    end

    # An own name less what the mapper added to it: one of the cast by the name of theirs alone, "" for a note that names
    # no one, else without a copy's number.
    def self.person(own, sheet)
      return "" if sheet =~ MASKED
      who = sheet =~ CAST_SHEET ? PokeAccess::Util.capitalized($1) : nil
      return who if who && own =~ /\b#{who[0, 3]}/i
      return PokeAccess::Util.capitalized($1) if own =~ CAST
      own =~ NOTES ? "" : own.sub(PREFIX, "").sub(COPY_NUMBER, '\1')
    end

    # The word for a crystal reservoir, a crystal climb or a latent soil, as it stands now; nil for any other event.
    def self.growth(ev, own)
      return :tec_mirror_reservoir if own =~ RESERVOIR
      if own =~ CLIMB
        return $game_self_switches[[$game_map.map_id, ev.id, "A"]] ? :tec_crystal_climb : :tec_crystal_buds
      end
      return nil unless own =~ LATENT_SOIL
      ev.character_name.to_s =~ BARE_SOIL ? :tec_latent_soil : :tec_latent_seedling
    end

    # The Pokemon whose cry the event's live page plays, as "Machop de Johnate" when a follower flag names its
    # trainer; nil for an event that plays none.
    def self.pokemon(ev)
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array)
      sym = nil
      list.each { |c| sym ||= $1 if (c.code rescue nil) == 355 && c.parameters[0].to_s =~ CRY }
      return nil if sym.nil?
      owned(ev, species(sym) || PokeAccess::Util.capitalized(sym))
    end

    # The Pokemon a follower's sheet shows, with its trainer where a flag names one; nil for any other sheet, and for a
    # trainer's event, which its battle names.
    def self.follower_sheet(ev)
      return nil if ev.name.to_s.sub(NOTE, "") =~ TRAINER || ev.character_name.to_s !~ FOLLOWER_SHEET
      name = species($1)
      name ? owned(ev, name) : nil
    end

    # A Pokemon's name with the trainer a follower flag names ("Machop de Johnate"), or alone without one.
    def self.owned(ev, name)
      ev.name.to_s =~ FOLLOWER ? PokeAccess::I18n.t(:tec_follower_of, :pokemon => name, :trainer => $1) : name
    end

    # A species' name as the game spells it, or nil.
    def self.species(sym)
      n = (PokeAccess::Data.species_name(sym.to_sym) rescue nil)
      n.nil? || n.to_s.empty? ? nil : n.to_s
    end

    # A trainer the editor name gives by class and name: the class as the game names it, then the name; nil where the
    # game has no such class (a "PC Box" is no trainer).
    def self.trainer(own)
      own =~ CLASS_AND_NAME
      who = $2
      cls = (PokeAccess::Locator.trainer_class_name($1) rescue nil)
      cls.nil? || cls.to_s.empty? ? nil : "#{cls} #{who}"
    end

    # Whether the locator leaves the event out: a PokEstate box placeholder still wearing its placeholder sheet, a
    # fake wall while it shows as wall, by its sheet or the tile it is drawn with (once opened it shows neither and is
    # listed as what it is then), and a fake wall's unseen trigger no hidden-item flag marks. A sighted player sees
    # nothing there, or only wall.
    def self.hidden?(ev)
      n = ev.name.to_s.strip
      g = ev.character_name.to_s
      return true if n =~ /\ABoxPlaceholder/i && g =~ PLACEHOLDER
      return true if n =~ FAKE_WALL && (g =~ WALL_SHEET || (g.empty? && (ev.tile_id rescue 0).to_i > 0))
      n =~ FAKE_TRIGGER && n !~ ITEM && g.empty? ? true : false
    end

    # An own name less the game's flags and the mapper's note and additions (person); "Trainer" for one whose editor name
    # flags a trainer before its note, none for one with a follower(...) flag anywhere.
    # param editor the editor name whole, before core's cleaning turns "trainer(4)" into a word
    def self.own(name, editor = name, sheet = "")
      return "Trainer" if editor.to_s.sub(NOTE, "") =~ TRAINER
      return "" if editor.to_s =~ FOLLOWER
      person(name.to_s.sub(NOTE, "").gsub(FLAGS, " ").strip.gsub(/\s{2,}/, " "), sheet.to_s)
    end
  end
end

PokeAccess::Game.define("tectonic") do
  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::TecNaming.own(original.call, args[0].name, args[0].character_name)
  end
  PokeAccess::TecNaming::LOOKS.each { |word, sheets| sheets.each { |sheet| sheet_names(sheet => word) } }
  event_name { |ev| PokeAccess::TecNaming.name(ev) }
  # The healing machines of two houses, drawn by the map under an event with no name.
  name_event(:loc_healing_machine, :map => 235, :event => 1)
  name_event(:loc_healing_machine, :map => 259, :event => 3)
  event_hidden { |ev| PokeAccess::TecNaming.hidden?(ev) }
end
