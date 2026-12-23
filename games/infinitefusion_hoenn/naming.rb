# Hoenn's map events by what the game draws, where the editor's own name is a note, a code or someone else's: people by
# their class, their looks or the character they are, Pokemon by the species of their sheet, things as what they are,
# filed with the objects.
module PokeAccess
  module HoennNaming
    # A character's sheet: NPC_<look>, most of them NPC_Hoenn_<look>.
    PERSON = /\ANPC_(?:Hoenn_)?([A-Za-z]\w*?)\d*\z/
    # The trainer class of the looks that are not its own constant.
    CLASSES = {
      "ACETRAINER_M" => "COOLTRAINER_M", "ACETRAINER_F" => "COOLTRAINER_F", "AQUA_GRUNT_M" => "TEAM_AQUA_GRUNT_M",
      "AQUA_GRUNT_F" => "TEAM_AQUA_GRUNT_F", "AQUA_GRUNT_FISHING" => "TEAM_AQUA_GRUNT_F",
      "MAGMA_GRUNT_M" => "TEAM_MAGMA_GRUNT_M", "MAGMA_GRUNT_F" => "TEAM_MAGMA_GRUNT_F", "BATTLEGIRL" => "CRUSHGIRL",
      "KARATE" => "BLACKBELT", "KARATE_M" => "BLACKBELT", "KARATE_F" => "CRUSHGIRL", "BREEDER_F" => "POKEMONBREEDER_F",
      "BREEDER_M" => "POKEMONBREEDER_M", "POKEMAN_F" => "POKEFAN_F", "SCHOOLMATE_SENIOR" => "SCHOOLMATE_SR",
      "SCHOOLMATE_JUNIOR" => "SCHOOLMATE_JR", "TRIATHLETE_F" => "TRIATHLETE_RUN_F",
      "TRIATHLETE_M" => "TRIATHLETE_RUN_M", "TRIATHLETE_F_BIKE" => "TRIATHLETE_BIKE_F",
      "TRIATHLETE_M_BIKE" => "TRIATHLETE_BIKE_M", "RANGER_M" => "POKEMONRANGER_M", "RANGER_F" => "POKEMONRANGER_F",
      "TRUMPET" => "MUSICIAN", "ORRE" => "RIDER", "UMBRELLA" => "PARASOLLADY", "PYRO" => "PYROMANIAC"
    }
    # The looks no trainer class has.
    LOOKS = {
      "OLDMAN" => :if_old_man, "OLDWOMAN" => :if_old_woman, "FAT" => :if_man, "BUSINESSMAN" => :if_businessman,
      "BUSINESSWOMAN" => :if_businesswoman, "TECH_F" => :if_ho_staff, "TECH_M" => :if_ho_staff, "MAID" => :if_ho_maid,
      "BUTLER" => :if_ho_butler, "POSTMAN" => :if_ho_postman, "CLERK_F" => :loc_shopkeeper, "CLERK_M" => :loc_shopkeeper,
      "SHOPKEEPER_F" => :loc_shopkeeper, "MART" => :loc_shopkeeper, "GYMMAN" => :if_ho_gym_guide,
      "UPDATE" => :if_ho_suited_man, "UNCLE" => :if_ho_uncle
    }
    # The characters a sheet is drawn for, by the name the game's data has them under.
    CHARACTERS = {
      "AQUA_EXEC_F" => "Shelly", "MAGMA_EXEC_M" => "Tabitha", "AQUA_ARCHIE" => "Archie", "MAGMA_MAXIE" => "Maxie",
      "MRSTONE" => "Mr. Stone", "BIRCH" => "Birch", "BRINEY" => "Briney", "STEVEN" => "Steven", "WALLY" => "Wally",
      "LANETTE" => "Lanette", "WALLACE" => "Wallace", "E4_SIDNEY" => "Sidney", "LEADER_NORMAN" => "Norman",
      "LEADER_ROXANNE" => "Roxanne", "LEADER_BRAWLY" => "Brawly", "LEADER_WATTSON" => "Wattson"
    }
    # Those the editor calls by their role alone, in lower case; a Gym's guide cuts hair too once its Leader is beaten,
    # which the core would take for a shop.
    ROLES = {
      "day care man" => :if_ho_day_care_man, "daycare woman" => :if_day_care_woman,
      "receptionist" => :if_receptionist, "chairman" => :if_ho_chairman, "gymhypeman" => :if_ho_gym_guide
    }
    # Editor names that name nobody, or somebody else, in lower case: roles of a scene, teams, notes on a side.
    NOTES = Regexp.new('\A(?:(?:aqua|magma|magam)[\s_]?(?:grunt|quest|exec)\w*|aqua_invaded|magma|grunt|captain|ace|' \
                       'breeder|ranger|lass|schoolgirl|devon|grill|shoedown|flowelady|karate(?:\sguy)?|winstrate_\d|' \
                       'tv_npc\d|customer\d|interviewee|assistant|reporter|cameran|contest_organizer|firstinline|cutter|' \
                       'flasher|rocksmashguy|secretbaseguy|move\s?relearner|movetutor|lotterynpc|hairstylistnpc|shirtnpc|' \
                       'hairstyle|tutorial|trendguy|trumpeter|beachballkid|gymleader|nurse|mart|blocking|dad|' \
                       'kid|trade|butler|npc\strade|exotic\spokemon\squests|(?:crowd|mc|contesttrainer|judge)_\d|' \
                       'mom_(?:male|female)|rival_brother|shroomish\d?|timetrial|dock|deliveryman|update\sman|sign|' \
                       'viewing|uncle)\z',
                       Regexp::IGNORECASE)
    # What an editor name ends in that is no part of it: when its event shows, or where it stands.
    TAIL = /_(?:after|temp|left|right)\z/i
    # The travellers of each region, whose clothes are theirs.
    ADVENTURER = /\AADVENTURER_([A-Z])([A-Z]*)\z/
    # The Pokemon of the Day Care's yard, on land or in its pond, by its slot.
    DAY_CARE = /\ADayCare(?:_water)?(\d)\z/
    # Two-Pokemon fusions, by the sheet; another "fusion_" sheet does not say which it is.
    FUSION = /\Afusion_([A-Za-z]+)_([A-Za-z]+)\z/
    # The things of a sheet of their own, in lower case.
    SHEETS = {
      "lilypad" => :if_lilypad, "mushroom" => :if_mushroom, "sandcastle" => :if_ho_sandcastle, "cake" => :if_cake,
      "switches" => :loc_lever, "tv" => :loc_sign_tv, "barrel" => :if_ho_barrel, "cavestuff" => :if_ho_boulder,
      "plant" => :if_ho_plant, "red_chair" => :if_ho_chair, "deco_3x5couch_skitty" => :if_ho_sofa, "pc" => :loc_pc,
      "pc_laptop" => :loc_pc, "fountain" => :if_fountain, "pokemon_oddish_hiding" => :if_ho_leaves,
      "pokemon_oddish_hiding2" => :if_ho_leaves, "electricity_h" => :if_jh_fence, "electricity_v" => :if_jh_fence
    }
    # The sheets of the things a puzzle names, filed as things too.
    PIECES = %w[lighting_button mudslide mudslide2 floorhole bw154 beachball]
    VEHICLES = [[/\Aboat_/i, :if_ho_boat], [/\Atruck/i, :if_ho_truck]]
    # The things a map tile draws, by the editor's name in lower case.
    TILES = {
      "trash" => :if_ho_trash, "shell" => :if_ho_shell, "shell hiddenitem" => :if_ho_shell, "book" => :if_ho_book,
      "creditsbook" => :if_ho_book, "pipe" => :if_ho_pipe, "meteorite" => :if_meteorite,
      "note" => :if_ho_note, "letter" => :if_ho_note, "hiddenitem" => :if_ho_note, "bag" => :if_bag,
      "backpack" => :if_bag, "computer" => :loc_sign_computer
    }

    # The undrawn events that stand for someone drawn beside them, [map, event] => the sheet of whom: the two recruits
    # making up a song at the Magma camp.
    STAND_INS = { [90, 15] => "NPC_Hoenn_Magma_Grunt_M" }

    # The editor's name for an event less what is no name of its own (NOTES, TAIL).
    def self.own_name(name)
      n = name.to_s.sub(TAIL, "")
      n =~ NOTES ? "" : n
    end

    # What an event shows, or nil to leave it to the core: nothing that leads elsewhere, nor a piece of a puzzle.
    def self.event_name(ev)
      return nil if PokeAccess::Locator.transfer_event?(ev) || PokeAccess::Puzzles.piece_name(ev)
      whose = STAND_INS[[(ev.map_id rescue nil), ev.id]]
      return person_class(whose) if whose
      own = PokeAccess::Locator.own_name(ev)
      return region_name($1 + $2.downcase) if own =~ ADVENTURER
      key = thing_key(ev) || ROLES[own.downcase]
      return PokeAccess::I18n.t(key) if key
      sheet = ev.character_name.to_s
      character(sheet) || family(sheet) || creature(ev, own)
    end

    # The character a sheet is drawn for (CHARACTERS), in the game's language, or nil.
    def self.character(sheet)
      name = CHARACTERS[look_of(sheet)]
      return nil unless name
      respond_to?(:get_hoenn_character_name, true) ? (get_hoenn_character_name(name) || name).to_s : name
    rescue StandardError => e
      PokeAccess.swallowed(e)
      name
    end

    def self.region_name(region)
      PokeAccess::I18n.t(:if_ho_adventurer, :region => region)
    end

    # The key of the thing an event is, or nil for someone.
    def self.thing_key(ev)
      sheet = ev.character_name.to_s.downcase
      return TILES[PokeAccess::Locator.own_name(ev).downcase] if sheet.empty? || sheet == "objects_hoenn"
      hit = VEHICLES.find { |re, _key| sheet =~ re }
      hit ? hit[1] : SHEETS[sheet] || frame_key(sheet, ev.direction, (ev.pattern rescue 0).to_i)
    end

    # Whether an event is a thing: one named as such, or a puzzle's (PIECES).
    def self.thing?(ev)
      PIECES.include?(ev.character_name.to_s.downcase) || !thing_key(ev).nil?
    end

    # The key of a thing whose sheet draws another state or shape on each row or column.
    def self.frame_key(sheet, row, column)
      case sheet
      when "nests" then row == 2 || row == 6 ? :if_nest_egg : :if_nest_empty
      when "nests2"
        return :if_ho_egg if row == 4 || (row == 6 && column == 2)
        row == 6 && column == 1 ? :if_nest_empty : :if_nest_egg
      when "birthday" then row == 6 ? :if_ho_garland : :if_ho_balloons
      when "beachball_special" then row == 4 ? :if_ho_ball_pile : :if_ho_ball
      when "graffiti_logo" then row == 2 || row == 8 ? :if_ho_logo_aqua : :if_ho_logo_magma
      end
    end

    # The player's mother, the rival's and the rival's brother, whose sheets the two families share out by the player's
    # gender; nil for anyone else.
    def self.family(sheet)
      return rival_kin(:if_ho_rival_brother) if sheet == "NPC_Hoenn_Max"
      return nil unless sheet =~ /\ANPC_Hoenn_(Brendan|May)Mom\z/
      mine = (isPlayerFemale ? "May" : "Brendan") == $1
      mine ? PokeAccess::I18n.t(:if_mom) : rival_kin(:if_rival_mom)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    def self.rival_kin(key)
      name = PokeAccess::IF2Rival.current_name
      name ? PokeAccess::I18n.t(key, :name => name) : nil
    end

    # The Pokemon an event's sheet shows: one dressed as the route's wild ones as those are said, else its species, and a
    # fusion by the two it joins; nil for one the game calls by a name (Briney's Peeko) or a sheet of no Pokemon.
    def self.creature(ev, own)
      sheet = ev.character_name.to_s
      return nil if own =~ /\Apeeko\z/i || (defined?(::OverworldPokemonEvent) && ev.is_a?(::OverworldPokemonEvent))
      return day_care_name($1.to_i) if own =~ DAY_CARE
      wild = PokeAccess::IF2Overworld.sheet_name(sheet)
      return wild if wild
      if sheet =~ FUSION
        pair = [$1, $2].map { |w| PokeAccess::Locator.sprite_species_named(w.upcase) }
        return PokeAccess::I18n.t(:if_ho_fusion, :a => pair[0], :b => pair[1]) if pair.compact.length == 2
      end
      return PokeAccess::I18n.t(:if_ho_fusion_any) if sheet =~ /\Afusion_/
      PokeAccess::Locator.sprite_species_named(sheet)
    end

    # The name of the player's Pokemon left in a slot of the Day Care, which walks about its yard, or nil.
    def self.day_care_name(slot)
      pk = ($PokemonGlobal.daycare[slot - 1][0] rescue nil)
      pk ? PokeAccess.clean(pk.name.to_s) : nil
    end

    # The class or look of a person's sheet: the game's name for the class, nil with none.
    def self.person_class(sheet)
      look = look_of(sheet)
      return nil if look.nil? || LOOKS[look] || CHARACTERS[look]
      key = CLASSES[look] || look
      loop do
        name = PokeAccess::Locator.trainer_class_name(key)
        return name if name
        return nil unless key =~ /_[^_]*\z/
        key = key.sub(/_[^_]*\z/, "")
      end
    end

    # A person's sheet as words: a look the classes lack (LOOKS), else the name the sheet carries less the game's marks.
    def self.person_words(sheet)
      look = look_of(sheet)
      return nil unless look
      return PokeAccess::I18n.t(LOOKS[look]) if LOOKS[look]
      yield(sheet.sub(/\ANPC_Hoenn_/, "NPC_"))
    end

    def self.look_of(sheet)
      m = PERSON.match(sheet.to_s)
      m ? m[1].upcase : nil
    end
  end
end

PokeAccess::Game.define("infinitefusion_hoenn") do
  naming = PokeAccess::HoennNaming
  override("PokeAccess::Locator", :own_name) { |_mod, original, _args| naming.own_name(original.call) }
  override("PokeAccess::Locator", :sprite_trainer_class) do |_mod, original, args|
    naming.person_class(args[0]) || original.call
  end
  override("PokeAccess::Locator", :sheet_words) do |mod, original, args|
    next original.call unless naming.look_of(args[0])
    naming.person_words(args[0]) { |s| s == args[0] ? original.call : mod.sheet_words(s) }
  end
  event_name { |ev| naming.event_name(ev) }
  event_category(:objects) { |ev| naming.thing?(ev) }
end
