# What Desolation's other sheets draw. The editor leaves its things unnamed, so they were said by their file's name
# ("httt", "light1") and filed with people, and names many a Pokemon by the scene it was copied from ("Garchomp" on a
# Hydreigon): here a thing is said and filed as what is drawn, and a Pokemon by the species its sheet shows.
module PokeAccess
  module DesolationThings
    # Sheet, less its copy mark => what it draws.
    SHEETS = {
      "11Firea" => :deso_fire, "Cellia East Boat" => :deso_boat, "Cres Boat" => :deso_boat, "Discoball" => :deso_disco_ball,
      "Healing balls left" => :deso_healing_balls, "Healing balls right" => :deso_healing_balls,
      "PortalC" => :deso_portal, "PortalD" => :deso_portal, "Rafflesia Blooms" => :deso_giant_flower,
      "RosettaDigitalBanner1L" => :deso_big_screen, "RosettaDigitalBanner1R" => :deso_big_screen,
      "SURGERED" => :deso_surge_sign, "ScarMirror" => :deso_mirror, "SunshellMart" => :deso_mart_stall,
      "TeleporterGraphic" => :deso_teleporter, "Whirlpool" => :deso_portal, "campfire1" => :deso_campfire,
      "campfire2" => :deso_campfire_out, "chef2" => :deso_duck_chef, "climb2" => :deso_climb_wall,
      "crystals" => :deso_silver_crystal,
      "cuttree2" => :deso_tree, "httt (1)" => :deso_light, "itemball - Copy" => :deso_torch,
      "kaboom" => :deso_red_box, "largetreeboi" => :deso_insight_shine, "relic_frag" => :deso_shard,
      "relic_ow" => :deso_relic, "scaffold2" => :deso_scaffold, "shadow" => :deso_shadow,
      "sparkle" => :deso_insight_shine, "sqcrystal" => :deso_silver_crystal
    }
    # The families whose sheets draw one thing.
    FAMILIES = [[/\Alight1/, :deso_light], [/\Aegg\d+\z/, :deso_egg]]
    # The Pokemon sheets whose file name says neither the species' constant nor its number alone.
    SPECIES = { "586-wt" => "SAWSBUCK", "1Moltres" => "MOLTRES", "307sleep" => "MEDITITE", "481a" => "MESPRIT" }
    # The healing machine, and the sheets of the item balls (the copy of one draws a torch).
    HEALING_KIT = "HealBell"
    BALL = /\A(?:Object ball(?: \(2\))?|itemball\d*(?:\.png)?)\z/
    # The sheets the game no longer ships, which draw nothing.
    MISSING = %w[mosswaternumbers trchar235_creepy2]
    # The battles with Kuiki the maps keep walled in on a bare tile, by map and event: nothing a player sees or reaches.
    LEFTOVERS = [[56, 22], [92, 35]]
    # The arcade's machines, by the call that opens them.
    MACHINES = [[/\bpbVoltorbFlip\b/, :deso_voltorb_flip], [/\bpbSlotMachine\b/, :deso_slot_machine],
                [/\bpbRoulette\b/, :deso_roulette]]
    # The sheet of a rocky wall to climb, one event per tile of it, of which only the two ends do anything.
    CLIMB = "climb2"
    # The things the map's own tiles draw, by the editor's name.
    TILES = { "Town Map left" => :deso_town_map, "Town Map right" => :deso_town_map, "x" => :deso_buzzer,
              "Buzzer" => :deso_buzzer, "DL" => :deso_analyser, "Vending machine 1" => :deso_vending }

    # The editor's name on what the player searches: the rubbish of Cellia North, a pillow in the prison.
    SEARCHED = /\A(?:Hidden)?Item\d*\z/

    # What the locator calls a thing or a Pokemon, by its sheet, or by what it does where the map's tiles draw it; nil
    # where a puzzle names it, for an exit, a lever, an obstacle or a player's sheet the core names, and for any other.
    def self.event_name(ev)
      return nil if PokeAccess::Puzzles.piece_name(ev)
      sheet = ev.character_name.to_s
      return drawn_by_tiles(ev) if sheet.empty?
      loc = PokeAccess::Locator
      return healing_kit(ev) if sheet == HEALING_KIT
      return loc.gift_line(ev) || PokeAccess::I18n.t(:loc_object) if sheet =~ BALL
      return nil if loc.transfer_event?(ev) || loc.item_ball?(ev)
      key = thing(sheet)
      key ? PokeAccess::I18n.t(key) : pokemon(sheet)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The key of what a thing's sheet draws, or nil.
    def self.thing(sheet)
      return SHEETS[sheet] if SHEETS.key?(sheet)
      bare = PokeAccess::DesolationPeople.plain(sheet)
      SHEETS[bare] || (FAMILIES.find { |re, _k| bare =~ re } || [])[1]
    end

    # The species a Pokemon's sheet draws, whatever the editor called it, while the player has species named.
    def self.pokemon(sheet)
      return nil unless PokeAccess::Config.name_species
      loc = PokeAccess::Locator
      return nil if PokeAccess::DesolationPeople::CHARACTERS.key?(sheet)
      if SPECIES.key?(sheet)
        key = loc.species_key(SPECIES[sheet])
        return key && PokeAccess::Data.species_name(key)
      end
      loc.sprite_species(sheet) || (sheet =~ /\Apkmn_/i ? loc.sprite_species_named(sheet) : nil)
    end

    # The healing kits scattered over the maps; one of them is a teleporter.
    def self.healing_kit(ev)
      PokeAccess::I18n.t(PokeAccess::Locator.transfers?(ev) ? :deso_teleporter : :deso_healing_kit)
    end

    # An event the map's tiles draw: a machine of the arcade by the call that opens it, what the player searches by its
    # text (SEARCHED), or an editor's shorthand (TILES).
    def self.drawn_by_tiles(ev)
      loc = PokeAccess::Locator
      own = loc.own_name(ev)
      return PokeAccess::I18n.t(TILES[own]) if TILES.key?(own)
      return PokeAccess::I18n.t(loc.sign_kind_of(loc.live_text(ev)) || :loc_object) if own =~ SEARCHED && loc.shows_text?(ev)
      return nil unless loc.placeholder_name?(own)
      machine = nil
      loc.script_call_find(ev) { |s| machine = MACHINES.find { |re, _k| s =~ re } }
      machine && PokeAccess::I18n.t(machine[1])
    end

    # True for an event left out of the lists: a sheet the game lost, a leftover battle or the middle of a wall to climb.
    def self.nothing?(ev)
      sheet = ev.character_name.to_s
      return true if sheet == CLIMB && !PokeAccess::Locator.has_commands?(ev)
      MISSING.include?(sheet) || LEFTOVERS.include?([($game_map.map_id rescue nil), ev.id])
    end

    # True for a sheet that draws a thing.
    def self.thing_sheet?(sheet)
      sheet == HEALING_KIT || !thing(sheet).nil?
    end

    # True for a sheet that draws a Pokemon by its number, which the core files with the things.
    def self.numbered_pokemon?(sheet)
      SPECIES.key?(sheet) || (sheet =~ /\A\d{3}(?:_\d+)?\z/ ? true : false)
    end
  end
end

PokeAccess::Game.define("desolation") do
  things = PokeAccess::DesolationThings
  event_name { |ev| things.event_name(ev) }
  event_category(:objects) { |ev| things.thing_sheet?(ev.character_name.to_s) }
  event_category(:people) { |ev| things.numbered_pokemon?(ev.character_name.to_s) }
  event_hidden { |ev| things.nothing?(ev) }
end
