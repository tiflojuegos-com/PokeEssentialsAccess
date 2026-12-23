# Soulstones' events where the editor's own name misleads: Pokemon under the name of a scene, a quest or a sound, quest
# givers under their quest's title, sleeper agents and traps given away, copies told apart by numbers, and notes on what
# someone gives or where they stand.
module PokeAccess
  module Soulstones1Naming
    # A Pokemon's sheet, its species in $1 less a form number; an epoch species opens with a D ("pkmn_dgeodude").
    POKEMON_SHEET = /\Apkmn_([a-z]+)/i
    # What may stay before a species in an editor name, as the sheet shows it or the dialogue says it: whose it is, an
    # epoch, a region, a sex.
    QUALIFIED = /\A(?:Epoch|Alolan|Baby|Male|Female|.+(?:'s|s'))\s/i
    # Names that are a title in the story, kept on whatever sheet.
    TITLED = /\bFallen\b|\AOrb\sof\b/
    # The sheets that draw a flock under a name of their own, by the species they draw.
    FLOCKS = {
      "Bird Ambience 1" => %w[PELIPPER WINGULL], "Bird Ambience 2" => %w[PIDGEOT PIDGEY],
      "Bird Ambience 3" => %w[PIDOVE], "Butterfly Ambience 1" => %w[VIVILLON],
      "Butterfly Ambience 2" => %w[VIVILLON], "Butterfly Ambience 3" => %w[VIVILLON],
      "Cosmic Ambience 1" => %w[SOLROCK LUNATONE], "Torkoal Ambience" => %w[TORKOAL]
    }
    # The sheet every Time Wraith wears, whoever the editor's name says it was.
    WRAITH_SHEET = "trchar214"
    # Editor names that say what a thing hides, does or is for, by what a sighted player sees there: a mushroom, a pile
    # of leaves or a train car whether a Pokemon waits in it or not, and whoever sells, some through a common event.
    THINGS = {
      "deception" => :loc_object, "hidden grotto event" => :loc_object, "hiddenitem" => :loc_hidden_item,
      "false mushroom" => :ss1_mushroom, "danger zone mushroom" => :ss1_mushroom,
      "hidden mushroom pokemon" => :ss1_mushroom, "buried treasure" => :ss1_mound, "lost possession" => :ss1_mound,
      "pile of leaves" => :ss1_leaves, "jumpluff leaves" => :ss1_leaves, "sunflora leaves" => :ss1_leaves,
      "sawsbuck leaves" => :ss1_leaves, "bellossom leaves" => :ss1_leaves, "scrap metal" => :ss1_train_car,
      "scrap pokemon" => :ss1_train_car, "pot" => :ss1_jade_pot, "banette booby trap" => :ss1_jade_pot,
      "gengar booby trap" => :ss1_jade_pot, "clauncher rock" => :loc_big_rock, "treasure rock" => :loc_big_rock,
      "flavour text - tv" => :loc_sign_tv, "flavour text - sink" => :ss1_sink,
      "electrical barrier" => :ss1_agency_barrier_wall, "prevent entry" => :ss1_agency_barrier_wall,
      "mart" => :loc_shopkeeper, "rogue epoch aron" => :ss1_burrow, "rogue epoch lairon" => :ss1_burrow,
      "lost bracelet" => :ss1_leaves, "gardening tools" => :ss1_glint, "book" => :ss1_book,
      "map to shaymin's shrine" => :ss1_book
    }
    # Sheets that show one thing whatever the editor's name says.
    SHEETS = { "object_ballofenergy" => :ss1_matrix_barrier, "object_blood" => :ss1_blood, "object_blood1" => :ss1_blood }
    # The blood sheet turned to another hue: what a Vessel or a parasite leaves, a "translucent spectral goop".
    REMAINS_SHEET = "object_blood"
    # The shelves of first Pokemon of both headquarters, by the type constant each asks for.
    STARTERS = { "choose grass starter" => :GRASS, "choose fire starter" => :FIRE, "choose water starter" => :WATER }
    # Whoever the player let win the war of Sirius City, one event for both: Tyrone while this switch is on.
    WAR_NAME = "Marcus or Tyrone"
    WAR_SWITCH = 74
    # People the editor calls by what they do in the plot or by a code, by the name the game gives them.
    PEOPLE = { "murderer" => "Victor", "sc" => "Shadow Council", "khronus or uther" => "Khronus" }
    # Editor names that only note what someone is for: they name no one, and are said by the speaker, the class or the
    # sheet.
    NOTES = /NPC|\bQuest\d*\z|Trade\d*\z|\ASleeper\d+\z|Giver\z|\AGift\s|(?:Delibird|Spiritomb)\sGift\z|
             Turn-In\z|\AMarooned|\ATriple\sTriad\sduel|\ADouble\strainer|\AGate\s(?:entrance|keeper)\z|\AFerry\b|
             \ABlock(?:ing\sNPC.*)?\z|\ABroken\sStreet\sLights\z|\ACable\sCar\s(?:up|down)\z|\AFodder(?:\s?\d+)?\z|
             \ASpecific\sEgg\z|\AFlavou?r\sText\z|\ASpare\sDialogue\z|\AMassage\z|\AOld\z|\bStory(?:\s\d+)?\z/xi
    # Editor names of the scenes a step starts, which some ways out carry too.
    SCENE = /\A(?:Story|ScytherMiniQuest)\z/
    # The two services whose names end like a note and are none.
    SERVICES = /\A(?:Wonder|Mystery)\s/i
    # What the editor added to a name that is one: a copy's word or number, a side, a note after a dash.
    PREFIX = /\A(?:New|Replacement|Asleep|Rescued|Alive|Fodder|Battling)\s/i
    SUFFIX = /\s(?:Fight|Duplicate|Backup|appears|Fodder|without\sanimation|left|right|middle)\z|\s-\s.+\z/i
    COPY_NUMBER = /\A(.*[^\d\s])\s*(?:\s[MF])?\d{1,2}\z/
    # The script a quest giver takes the quest with.
    QUEST_CALL = /pb(?:Add|Set)Quest\(\s*(\d+)/
    # Sheets of things the core would file with people.
    THING_SHEET = /\A(?:rock[B-E]?2?|elevatorwall|electricky|fossil(?:_1)?|Weight_\d|obelisk|trapped_terrakion\w*|
                   breloom_9000|invisible)\z/x

    # The map the portals of the Time Matrix and of the realms pass through on the way to the place chosen.
    PLACEHOLDER_MAP = 282

    # The name for an event no puzzle names and that leads nowhere, or for a portal that asks where to go; nil to leave it
    # to the core.
    def self.event_name(ev)
      locator = PokeAccess::Locator
      return PokeAccess::I18n.t(:awk_n_portal) if locator.transfer_command_dest(ev) == PLACEHOLDER_MAP
      own = locator.own_name(ev)
      return nil if locator.trainer_named?(own) || locator.transfer_event?(ev) || locator.pc_event?(ev)
      return nil if PokeAccess::Puzzles.piece_name(ev)
      sheet = ev.character_name.to_s
      return "Time Wraith" if sheet == WRAITH_SHEET
      return species_names(FLOCKS[sheet]) if FLOCKS[sheet]
      return nil if own =~ TITLED
      return pokemon_name(own, $1) if sheet =~ POKEMON_SHEET
      said = trimmed(own)
      thing = sheet_thing(ev, sheet) || THINGS[own.downcase] || THINGS[said.downcase]
      return PokeAccess::I18n.t(thing) if thing
      return berry_plot(ev) if own.downcase == "berryplant"
      return starters(STARTERS[own.downcase]) if STARTERS[own.downcase]
      return $game_switches[WAR_SWITCH] ? "Tyrone" : "Marcus" if own == WAR_NAME
      return speaker(ev) if note?(own)
      return speaker(ev) || PokeAccess::I18n.t(:ap_ev_move_tutor) if own =~ /Tutor\z/
      person = PEOPLE[said.downcase]
      return person if person
      said == own || locator.placeholder_name?(said) ? nil : locator.said_name(said)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # What a sheet that shows one thing shows (SHEETS), a turned hue counted, or nil.
    def self.sheet_thing(ev, sheet)
      return :ss1_remains if sheet == REMAINS_SHEET && PokeAccess.ivar(ev, :@character_hue).to_i != 0
      SHEETS[sheet]
    end

    # A berry plant with what grows in it, or its bare ground, the farmers' own included, whose words the core takes for
    # someone's.
    def self.berry_plot(ev)
      bare = ev.character_name.to_s =~ PokeAccess::Berry::BLANK_SHEET_RE && PokeAccess::Berry.state_suffix(ev).empty?
      bare ? PokeAccess::I18n.t(:loc_berry_patch) : PokeAccess::Berry.label(ev)
    end

    # A shelf of first Pokemon, with the game's own name for its type.
    def self.starters(type)
      PokeAccess::I18n.t(:ss1_starters, :type => PokeAccess::Data.type_name(PBTypes.const_get(type)))
    end

    # Whether an unseen event is a scene (SCENE) that is no way out.
    def self.scene?(ev)
      ev.name.to_s =~ SCENE && ev.character_name.to_s.empty? && !way_out?(ev) ? true : false
    end

    # Whether an event's page takes the player elsewhere with nothing said before, or opens by asking whether to go.
    def self.way_out?(ev)
      return false unless PokeAccess::Locator.transfer_event?(ev)
      codes = PokeAccess.ivar(ev, :@list).map { |c| c.code }
      said = codes.index(101)
      return true if said.nil? || (codes.index(201) || codes.length) < said
      codes[(said + 1)..-1].find { |code| code != 401 } == 102
    end

    # Whether an editor name is a note that names no one (NOTES).
    def self.note?(name)
      n = name.to_s
      n =~ NOTES && n !~ SERVICES ? true : false
    end

    # An editor name less what the editor added to it.
    def self.trimmed(own)
      name = own.sub(PREFIX, "").sub(SUFFIX, "")
      name =~ COPY_NUMBER ? $1 : name
    end

    # A Pokemon as its sheet shows it: the editor name less its copy number where that is the species with whose it is
    # or what sort (QUALIFIED), else the species; the editor name where the game has no such species.
    def self.pokemon_name(own, key)
      name = trimmed(own.sub(/\s+Ambience(?:\s+\d+)?\z/i, ""))
      word = name.downcase.gsub(/[^a-z]/, "")
      kin = key.downcase
      return name if name =~ QUALIFIED && [kin, kin[1..-1]].any? { |k| word.length > k.length && word.end_with?(k) }
      species_names([key.upcase]) || PokeAccess::Locator.said_name(name)
    end

    # The names of some species by their constants, or nil for none the game has.
    def self.species_names(keys)
      names = keys.map { |k| PokeAccess::Locator.sprite_species_named("pkmn_#{k}") }.compact
      names.empty? ? nil : names.join(", ")
    end

    # Who someone under a note is: the giver the quest log names for the quest they hand out, else the first speaker of
    # their pages who is not the player; nil for neither.
    def self.speaker(ev)
      locator = PokeAccess::Locator
      locator.verdict(ev, :ss1_speaker) { quest_giver(ev) || first_speaker(ev) }
    end

    # The name the quest log gives the giver of the quest an event starts, or nil.
    def self.quest_giver(ev)
      id = PokeAccess::Locator.script_call_find(ev) { |s| s =~ QUEST_CALL ? $1.to_i : nil }
      quest = id && QUESTS.find { |q| q.id == id }
      npc = quest ? PokeAccess.clean(quest.npc.to_s) : ""
      npc.empty? ? nil : npc
    end

    # The first name an event's texts open with ("<b>Ken:</b> ..."), the player's left out.
    def self.first_speaker(ev)
      locator = PokeAccess::Locator
      locator.event_command_lists(ev).each do |list|
        locator.list_texts(list).each do |text|
          return locator.said_name($1) if locator.sign_head(text) =~ PokeAccess::Locator::SPEAKER_RE
        end
      end
      nil
    end
  end
end

PokeAccess::Game.define("soulstones1") do
  stock_crowd
  override("PokeAccess::Locator", :placeholder_name?) do |_mod, original, args|
    PokeAccess::Soulstones1Naming.note?(args[0]) || original.call
  end
  # Amity Coast's mounds of sand, three of which hide a Pokemon under a clam's name, and the logs of Stonecrest Woods.
  name_event(:ss1_mound, :map => 385, :event => 23..25)
  name_event(:ss1_log, :map => 83, :event => 53..56)
  name_event(:ss1_log, :map => 83, :event => 76..79)
  # Two who give a fossil and say who they are with no name before their words.
  name_event("Baron von Schinkel", :map => 98, :event => 30)
  name_event("Daphne Alfredsson", :map => 304, :event => 21)
  # Scenes that start on a bare floor, which the core would list as a passage for the transfer inside them.
  event_hidden { |ev| PokeAccess::Soulstones1Naming.scene?(ev) }
  event_name { |ev| PokeAccess::Soulstones1Naming.event_name(ev) }
  event_category(:objects) { |ev| ev.character_name.to_s =~ PokeAccess::Soulstones1Naming::THING_SHEET }
end
