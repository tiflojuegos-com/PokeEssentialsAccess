# Awakening's events where the editor's name or the sheet's file name says something else than what is drawn: the cast
# under another's name after a scene was copied, crowds and things named by their file ("NPC Cleriga", "Brilli brilli"),
# "Jefe" on every strong Pokemon, the sparkles and lights whose name tells who waits in them, and the wild Pokemon that
# walk the map ("vanishingEncounter").
module PokeAccess
  module AwakeningNaming
    # The cast by the sheet that draws them, as the name boxes write them.
    CAST = {
      "Abar" => "Abar", "Abarne" => "Abarne", "Abarne desmayada" => "Abarne", "Addae" => "Addae", "Aidan" => "Aidan",
      "Aidan_desmayaoh" => "Aidan", "Aline" => "Aline", "Aline_a" => "Aline", "Armonia" => "Morgan", "Arya" => "Arya",
      "Arya2" => "Arya", "Astrid" => "Astrid", "Astrid_2" => "Astrid", "Bart" => "Bart", "Bayonetta" => "Bayonetta",
      "Bernadetta" => "Bernadetta", "Billy" => "Billy", "Bizarre" => "Blanca", "Blas" => "Blas", "Cariel" => "Cariel",
      "Claude" => "Claude", "Clive" => "Clive", "Cometry" => "Cometry", "Corus" => "Corus", "Corus_a" => "Corus",
      "Daren" => "Daren", "Daren2" => "Daren", "Demi Fiend" => "SemiOscuro", "Dimitri" => "Dimitri",
      "Edelgard" => "Edelgard", "Futaba" => "Futaba", "Gea Intro" => "Gea", "Hilda" => "Hilda", "Holly" => "Holly",
      "Holly sleep" => "Holly", "Joker" => "Joker", "Joker2" => "Joker", "Kaelah" => "Kaelah", "Khara" => "Khara",
      "Khara desmayada" => "Khara", "Kid" => "Kid", "Lana child" => "Lana", "Liam child" => "Liam",
      "Lilith" => "Lilith", "Linhardt" => "Linhardt", "Luck" => "Pitulio", "LyraP" => "Lira",
      "Marianne" => "Marianne", "Mary" => "Mary", "Maximiliana" => "Maximiliana", "Mercedes" => "Mercedes",
      "Michael" => "Michael", "Nerissa" => "Nerissa", "Nerissa_a" => "Nerissa", "Nina" => "Nina", "Noah" => "Noah",
      "Noah humana" => "Noah", "Noah humana2" => "Noah", "Odette" => "Odette", "OliviaA" => "Olivia",
      "Patty" => "Patty", "Pixi" => "Pixi", "Pixi humana" => "Pixi", "Pixi humana desmayo" => "Pixi",
      "Pixie" => "Pixie", "Realidea" => "Fátima", "Rehjat" => "Rehjat", "Rehjat morido" => "Rehjat",
      "Reivenger" => "Monic", "Rimere" => "Rimere", "Rojo" => "Rojo", "Sakura" => "Sakura", "Sakura_a" => "Sakura",
      "Sejmet1" => "Sejmet", "Sheron" => "Sheron", "Silene" => "Silene", "Sothis" => "Sothis", "SphinxBlu" => "Blu",
      "SphinxHilda" => "Hilda", "SphinxLuka" => "Luka", "Sylvain" => "Sylvain", "Tartiana" => "Tartiana",
      "Trevenant Dafne" => "Trevenant", "Valuar" => "Valuar", "Valuar_a" => "Valuar", "Vesna" => "Vesna",
      "Zart" => "Zart", "protaperseida" => "Perséfone", "trchar000" => "Liam", "trchar000_1" => "Liam",
      "trchar000_60" => "Liam", "trchar001" => "Lana", "trchar001_1" => "Lana", "trchar001_60" => "Lana",
      "trchar002" => "Gea", "trchar003" => "D"
    }
    # The crowd by its sheet: the word for its clothes, or for whom a numbered sheet shows.
    CROWD = {
      "NPC Cleriga" => :awk_n_cleric, "NPC novicia" => :awk_n_novice, "NPC PirataM" => :awk_n_pirate,
      "NPC PirataF" => :awk_n_pirate, "NPC BailarinA" => :awk_n_dancer_m, "NPC BailarinB" => :awk_n_dancer_m,
      "NPC BailarinC" => :awk_n_dancer_m, "NPC BailarinaA" => :awk_n_dancer_f, "NPC BailarinaB" => :awk_n_dancer_f,
      "NPC BailarinaC" => :awk_n_dancer_f, "NPC mago" => :awk_n_mage_m, "NPC maga" => :awk_n_mage_f,
      "trchar094a" => :awk_n_mage_f, "knight_npc" => :awk_n_knight, "NPCMarinero" => :awk_n_sailor_m,
      "NPCMarinera" => :awk_n_sailor_f, "NPCMarinerodesmayado" => :awk_n_sailor_out, "NPCMinero" => :awk_n_miner_m,
      "NPCMinera" => :awk_n_miner_f, "MercaderA" => :awk_n_merchant, "MercaderB" => :awk_n_merchant,
      "MercaderC" => :awk_n_merchant, "Chofer" => :awk_n_driver, "Encapuchado enemigo" => :awk_n_hooded,
      "NPC_angel" => :awk_n_angel, "NPC_angel female" => :awk_n_angel, "silueta" => :awk_n_silhouette,
      "Hadas petrificadas" => :awk_n_stone_fairy, "Cariel congelado" => :awk_n_frozen,
      "trchar0097" => :awk_n_spirit, "trchar096_1" => :awk_n_spirit,
      "NPC 03" => :awk_n_boy, "NPC 05" => :awk_n_girl, "NPC 39" => :awk_n_girl, "NPC 45" => :awk_n_old_man,
      "NPCEdelweiss1" => :awk_n_old_man, "NPC 46" => :awk_n_old_woman, "NPCVerbena4" => :awk_n_old_woman,
      "NPC 04" => :awk_n_woman, "NPC 06" => :awk_n_woman, "NPC 07" => :awk_n_woman, "NPC 09" => :awk_n_woman,
      "NPC 10" => :awk_n_woman, "NPC 11" => :awk_n_woman, "NPC 12" => :awk_n_woman, "NPC 14" => :awk_n_woman,
      "NPC 15" => :awk_n_woman, "NPC 17" => :awk_n_woman, "NPC 37" => :awk_n_woman, "NPC 40" => :awk_n_woman,
      "NPC 42" => :awk_n_woman, "NPC 43" => :awk_n_woman, "NPC 49" => :awk_n_woman, "NPCEdelweiss2" => :awk_n_woman,
      "NPCVerbena1" => :awk_n_woman, "NPC 18" => :awk_n_man, "NPC 21" => :awk_n_man, "NPC 23" => :awk_n_man,
      "NPC 24" => :awk_n_man, "NPC 28" => :awk_n_man, "NPC 29" => :awk_n_man, "NPC 30" => :awk_n_man,
      "NPC 32" => :awk_n_man, "NPC 35" => :awk_n_man, "NPC 41" => :awk_n_man, "NPC 48" => :awk_n_man,
      "NPCEdelweiss3" => :awk_n_man, "NPCVerbena3" => :awk_n_man, "NPC Zelda trapo" => :awk_n_man,
      "NPC 20" => :loc_person, "NPCVerbena2" => :loc_person
    }
    # Things by their sheet, whatever the editor named them or who speaks as they are used.
    THINGS = {
      "Brillo" => :awk_n_sparkles, "Cositos de fuego" => :awk_n_torch,
      "Cositos de fuego1" => :awk_n_torch, "Cositos sin fuego" => :awk_n_torch_out, "FuegoAnim" => :awk_n_fire,
      "FuegoAnimb" => :awk_n_fire, "BolaFuego" => :awk_n_orb, "Luz purgatorio" => :awk_n_flame,
      "Luz purgatorio 2" => :awk_n_flame, "MT pedestales" => :awk_n_spell_stone, "Pedestal" => :awk_orb_pedestal,
      "Carromata" => :awk_n_cart, "Mercader Jaula" => :awk_n_cage, "Remolinos" => :awk_n_whirl,
      "Remolinos chikitos" => :awk_n_whirl, "Umbral" => :awk_n_portal, "Teleport" => :awk_n_portal,
      "Teleport dungeon" => :awk_n_portal, "fiends portal" => :awk_n_grim_light, "tumbas" => :awk_n_grave,
      "tronco cae" => :awk_n_log, "Piedra_curativa" => :awk_n_healing_stone, "Social Link" => :awk_n_meeting,
      "Estatua Gea" => :awk_n_statue_gea, "Estatua Gea2" => :awk_n_statue_gea, "Tetas estatua" => :awk_n_statue,
      "Tetas estatua encendida" => :awk_n_statue_lit, "Armario" => :awk_n_wardrobe
    }
    # The cast's sheets that draw them lying down, and those that draw them turned to stone.
    DOWN = ["Abarne desmayada", "Aidan_desmayaoh", "Daren2", "Holly sleep", "Joker2", "Khara desmayada", "Noah humana2",
            "Pixi humana desmayo", "Rehjat morido", "Valuar_a", "trchar000_60", "trchar001_60"]
    STONE = ["Aline_a", "Corus_a", "Nerissa_a", "Sakura_a"]
    # The sparkle, by the way it faces: each row of its sheet has a colour of its own.
    GLINT = "Brilli brilli"
    GLINTS = { 2 => :awk_n_glint_gold, 4 => :awk_n_glint_violet, 6 => :awk_n_glint_blue, 8 => :awk_n_glint_pale }
    # The shrines' pedestals, whose orb is grey while they face down and coloured once they work.
    PEDESTALS = /\ASantuario (?:Awa|Fuego|Viento|Purgatorio)\z/
    # The two idol sheets, and the idol each editor name stands for.
    IDOLS = { "idolos apagados" => :awk_n_idol_off, "idolos encendidos" => :awk_n_idol_on }
    ELEMENTS = { "idolo agua" => :awk_idol_water, "idolo fuego" => :awk_idol_fire, "idolo tierra" => :awk_idol_earth,
                 "idolo viento" => :awk_idol_wind }
    # The chest sheets and the way each faces once open.
    CHESTS = { "Cofre" => 4, "Chest01" => 8 }
    # The door sheets, which core says by where they lead or as closed, and by this word otherwise.
    DOORS = /\A(?:doors?\d*|Door combretum|verbena puerta|puertas magikas)\z/
    # Editor names on a species's sheet that say no species: a strong Pokemon, copies told apart by place.
    NO_SPECIES = /\A(?:jefe|might(?:yena)? ?\w+|eevee \w+)\z/i
    # The Tauros that draw the wagons, drawn by the map under an unseen event of another species.
    WAGON_TEAM = ["TauroCarro", 128]
    # Bayonetta before she tells her name, on her first map (map => events).
    UNNAMED = { 308 => [3] }
    # The name the wild encounters the map spawns are given, and the sheet of a shiny one ("025s").
    SPAWNED = "vanishingEncounter"
    SHINY_SHEET = /\A\d+f?s(?:_\d+)?\z/
    # A name box that hides who speaks.
    HIDDEN_BOX = /\A\\(?:js|xn)\[[^\]\w\\]*\]/i
    # What the line of an item on the ground says as it is picked up.
    PICKED_UP = /\brecogi/
    # Scripts an unseen event runs for something a player does see: a written page and the Taberna's machines.
    SCRIPTS = [[/\bcarteles\s*\(/, :awk_n_writing], [/\bpbVoltorbFlip\b/, :awk_n_voltorb_flip]]
    # What the map's tiles draw where an unseen event is read, by the words read there or, where they do not tell, by
    # map and event: the goddess's statues, which heal, the hexagrams on the floor, tombs and shut doors.
    READ_THERE = [[/\bestatua de la diosa\b/i, :awk_n_statue_goddess], [/\A(?:la|una) estatua\b/i, :awk_n_statue],
                  [/\binscripciones de la tumba\b/i, :awk_n_grave],
                  [/\Ahabitación reservada|\Asolo personal autorizado|\binvadir la privacidad\b/i, :loc_sign_locked]]
    DRAWN_THERE = { 22 => { 25 => :awk_n_hexagram }, 24 => { 2 => :awk_n_hexagram, 19 => :awk_n_hexagram },
                    26 => { 13 => :awk_n_hexagram }, 290 => { 5 => :awk_n_statue }, 436 => { 15 => :awk_n_hexagram },
                    521 => { 31 => :awk_n_statue_goddess } }
    # Ways that open later with no door drawn: a seal, a cave's mouth and a machine on the floor.
    DOORLESS = { 31 => [13], 56 => [21], 556 => [20] }
    # Events with no graphic and nothing drawn where they stand that the author left to test things, by map: they open a
    # menu, hand over an item or a Pokemon, turn story switches on or ask something and do nothing.
    TEST_EVENTS = {
      24 => [12], 31 => [25], 59 => [19], 88 => [44, 48], 94 => [8, 17], 97 => [10], 98 => [21, 22, 23], 99 => [18],
      117 => [4], 118 => [17], 122 => [18], 155 => [21], 157 => [19, 20, 21, 22, 24], 225 => [10], 231 => [22],
      287 => [16], 298 => [10], 317 => [17], 386 => [9], 400 => [11], 410 => [14], 463 => [5], 466 => [28], 520 => [8],
      560 => [22, 28, 29, 32]
    }

    # The name of an event that leads nowhere and that no puzzle names; nil for core's.
    def self.event_name(ev)
      locator = PokeAccess::Locator
      return spawned(ev) if ev.name.to_s == SPAWNED
      return nil if PokeAccess::Puzzles.piece_name(ev)
      sheet = ev.character_name.to_s
      return lens_name(ev, sheet) if locator.lens_tile?(ev)
      return nil if locator.transfer_event?(ev) || board?(ev)
      return unseen(ev) if sheet.empty?
      own = locator.own_name(ev)
      thing(ev, sheet, own) || species(sheet, own) || person(ev, sheet, own)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A wild Pokemon the map spawned, by the species its sheet draws, with the shiny word for a shiny sheet.
    def self.spawned(ev)
      sheet = ev.character_name.to_s
      name = PokeAccess::Locator.sprite_species(sheet)
      return nil unless name
      wild = PokeAccess::I18n.t(:loc_wild, :name => name)
      sheet =~ SHINY_SHEET ? "#{wild}, #{PokeAccess::I18n.t(:pk_shiny)}" : wild
    end

    # What the lens is showing, once it has drawn it: the thing, the Pokemon or the person; nil while it is unseen, for
    # core's hidden spot, and for a way out, which core names by where it leads.
    def self.lens_name(ev, sheet)
      return nil unless PokeAccess::World::Lens.on? && PokeAccess::World::Lens.kind(ev) == :show && ev.opacity.to_i > 0
      return nil if sheet.empty? || PokeAccess::Locator.transfer_event?(ev)
      thing(ev, sheet, "") || PokeAccess::Locator.sprite_species(sheet) || person(ev, sheet, "") ||
        PokeAccess::Locator.sprite_trainer_class(sheet)
    end

    # What an unseen event is for, by the script its page runs (SCRIPTS), or what is drawn where it is read.
    def self.unseen(ev)
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array)
      hit = SCRIPTS.find { |re, _key| PokeAccess::Locator.script_call_find(ev, [list]) { |s| s =~ re } }
      key = hit ? hit[1] : drawn_there(ev)
      key ? PokeAccess::I18n.t(key) : nil
    end

    # The key of what the map draws where an unseen event is read (DRAWN_THERE, READ_THERE), a shut door for one that
    # leads somewhere once another of its pages runs; nil for one with nothing to read.
    def self.drawn_there(ev)
      return nil unless PokeAccess::Locator.examinable?(ev)
      known = (DRAWN_THERE[($game_map.map_id rescue nil)] || {})[ev.id]
      return known if known
      text = PokeAccess::Locator.sign_head(first_line(ev)).to_s.strip
      hit = READ_THERE.find { |re, _key| text =~ re }
      return hit[1] if hit
      text.empty? || !leads_later?(ev) ? nil : :loc_sign_locked
    end

    # True for a door, by one of its pages taking the player to another place (DOORLESS aside).
    def self.leads_later?(ev)
      return false if (DOORLESS[($game_map.map_id rescue nil)] || []).include?(ev.id)
      PokeAccess::Locator.event_command_lists(ev).any? { |l| l.any? { |c| (c.code rescue 0) == 201 } }
    end

    # The word for a thing, with the state its sheet draws.
    def self.thing(ev, sheet, own)
      return chest(ev, sheet) if CHESTS[sheet]
      return PokeAccess::I18n.t(GLINTS[ev.direction] || GLINTS[2]) if sheet == GLINT
      return PokeAccess::I18n.t(ev.direction == 2 ? :awk_n_pedestal_off : :awk_n_pedestal_on) if sheet =~ PEDESTALS
      return idol(sheet, own) if IDOLS[sheet]
      THINGS[sheet] ? PokeAccess::I18n.t(THINGS[sheet]) : nil
    end

    # A chest, closed or open as it is drawn.
    def self.chest(ev, sheet)
      state = ev.direction == CHESTS[sheet] ? :loc_container_open : :loc_container_closed
      "#{PokeAccess::I18n.t(:loc_chest)}, #{PokeAccess::I18n.t(state)}"
    end

    # An idol, by its element where the editor tells it, dimmed or glowing.
    def self.idol(sheet, own)
      element = ELEMENTS[own.downcase] || :awk_n_idol
      PokeAccess::I18n.t(IDOLS[sheet], :name => PokeAccess::I18n.t(element))
    end

    # The species a sheet draws where the editor's name tells none ("Jefe", "Mightyena izquierda").
    def self.species(sheet, own)
      return PokeAccess::Data.species_name(WAGON_TEAM[1]) if own == WAGON_TEAM[0]
      return nil unless own =~ NO_SPECIES && sheet =~ /\A(\d+)/
      PokeAccess::Locator.sprite_species(sheet) || PokeAccess::Locator.sprite_species($1)
    end

    # Who stands there: a stranger while their first line hides the name, whoever that line names when it is no one of
    # the cast, the cast by their sheet, then the crowd by its clothes. Someone named for their sight, a shopkeeper or a
    # healer is left to core, and so is the crowd's trainer class.
    def self.person(ev, sheet, own)
      locator = PokeAccess::Locator
      known = CAST[sheet]
      return known if known && boss?(ev)
      return nil if locator.trainer_named?(own) || locator.shop_event?(ev) || locator.healing_attendant?(ev)
      return PokeAccess::I18n.t(:msg_speaker_unknown) if stranger?(ev, known)
      said = first_line(ev) =~ HIDDEN_BOX ? nil : locator.text_speaker(ev)
      return said if said && !CAST.values.include?(said)
      return posed(known, sheet) if known
      return PokeAccess::I18n.t(CROWD[sheet]) if CROWD[sheet]
      sheet =~ /\Atrchar\d+\z/ ? locator.sprite_trainer_class(sheet) : nil
    end

    # One of the cast, said lying down or turned to stone where the sheet draws them so.
    def self.posed(name, sheet)
      key = DOWN.include?(sheet) ? :awk_n_down : (STONE.include?(sheet) ? :awk_n_stone : nil)
      key ? PokeAccess::I18n.t(key, :name => name) : name
    end

    # True for a fight against one of the cast by the game's own boss call.
    def self.boss?(ev)
      PokeAccess::Locator.script_call_find(ev) { |s| s =~ /\bpbBossFight\b/ } ? true : false
    end

    # True when the first line of the live page comes in a box that hides who speaks, unless the line itself names them,
    # and for someone who has not told their name yet (UNNAMED).
    def self.stranger?(ev, known)
      return true if (UNNAMED[($game_map.map_id rescue nil)] || []).include?(ev.id)
      line = first_line(ev)
      line =~ HIDDEN_BOX && !(known && line.include?(known)) ? true : false
    end

    # The first line of text of the live page, or an empty one.
    def self.first_line(ev)
      list = PokeAccess.ivar(ev, :@list)
      first = list.is_a?(Array) ? list.find { |c| (c.code rescue 0) == 101 } : nil
      first ? PokeAccess::Util.utf8(first.parameters[0].to_s) : ""
    end

    # True for a board on a post, which someone reads though the script it runs shows no text command.
    def self.board?(ev)
      ev.character_name.to_s == "carteles" && !PokeAccess::Locator.transfers?(ev)
    end

    # True for a thing or a Pokemon that leads nowhere.
    def self.object?(ev)
      sheet = ev.character_name.to_s
      return false if PokeAccess::Locator.transfer_event?(ev)
      return true if THINGS[sheet] || CHESTS[sheet] || IDOLS[sheet] || sheet == GLINT
      sheet =~ PEDESTALS || sheet =~ /\A(?:baldosa |\d+[a-z_]\d*\z)/ ? true : false
    end

    # True for what a sighted player has no sign of: the author's test events, and an errand's item whose sparkle the
    # game has not lit yet.
    def self.unseen?(ev)
      return false unless ev.character_name.to_s.empty?
      return true if (TEST_EVENTS[($game_map.map_id rescue nil)] || []).include?(ev.id)
      return false unless PokeAccess::Locator.live_text(ev) =~ PICKED_UP
      pages = (PokeAccess.ivar(ev, :@event).pages rescue nil) || []
      pages.any? { |pg| (pg.graphic.character_name rescue nil) == GLINT }
    end
  end
end

PokeAccess::Game.define("awakening") do
  naming = PokeAccess::AwakeningNaming
  override("PokeAccess::Locator", :sheet_words) do |_mod, original, args|
    args[0].to_s =~ naming::DOORS ? PokeAccess::I18n.t(:awk_n_door) : original.call
  end
  event_name { |ev| naming.event_name(ev) }
  override("PokeAccess::Locator", :sign_event?) { |_mod, original, args| naming.board?(args[0]) || original.call }
  event_category(:signs) { |ev| naming.board?(ev) }
  event_category(:objects) { |ev| naming.object?(ev) }
  event_hidden { |ev| naming.unseen?(ev) }
end
