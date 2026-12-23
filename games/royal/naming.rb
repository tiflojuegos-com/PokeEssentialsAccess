# Royal's events by what their sheets draw and their lines say. Its mapper left notes in the editor names ("Paul post
# restaurante", "Random 1", "ç", "Papelera obj"), drew its things on sheets the locator takes for people, and wrote what
# the furniture says in script calls.
module PokeAccess
  module RoyalNaming
    # The characters by their sheet, less its number, as the game's name box writes them.
    CHARACTERS = {
      "NPC_Paul" => "Paul", "NPC_Lionel" => "Lionel", "NPC_Sonia" => "Sonia", "NPC_Magnolia" => "Magnolia",
      "NPC_Olivia" => "Olivia", "NPC_Roxy" => "Roxy", "NPC_Berto" => "Berto", "NPC_Rose" => "Rose",
      "NPC_Rose_incognit" => "Rose", "NPC_Madre_de_Pol" => "Madre de Paul", "NPC_Madre" => "Mamá",
      "NPC_Dargo" => "Dargo", "NPC_Tizonio" => "Tizonio", "NPC_Team_Yell_Lider" => "Hazel",
      "NPC_Team_Yell_M" => "Team Yell", "NPC_Team_Yell_F" => "Team Yell", "NPC_Paco_Legiado" => "Paco Legiado"
    }
    LEADER = /\ANPC_Lider_([A-Z][a-z]+)/
    # Leaders met on the road, who give their name as they talk for the first time, by [map, event].
    STRANGERS = [[108, 41], [139, 17], [153, 26]]
    # The photographer, and the switch on once he has said he is Casimiro.
    PHOTOGRAPHER = "NPC_Fotos"
    PHOTOGRAPHER_MET = 109
    # Editor names that say nothing of who wears the sheet.
    NOTES = /\A(?:\d+|Random\ \d|Mujer\ \d|ç|chaval|Nurse|Condo\ sign|Operario\ corte\ paso|Señor\ cuadro|
              Guarda\ puerta\.?|Trabajador\ liga\ oeste|Bloqueo\ Hotel|Cuidador\ Corviknight|Recepción|
              Objeto(?:\.noshadow)?)(?:\z|\ size\()/x
    # What an event is, by the editor name that tells it best: the words to say.
    ROLES = {
      "Tornos" => :royal_n_turnstile, "Máquina de billetes" => :royal_n_tickets, "CURRY" => :royal_n_curry,
      "Curry lateral" => :royal_n_curry, "Tocon" => :royal_n_stump, "Tocón lateral" => :royal_n_stump,
      "Panal" => :royal_n_beehive, "Manzano" => :royal_n_apple_tree, "Compostadora" => :royal_n_composter,
      "Incubadora" => :royal_n_incubator, "Treparocas" => :royal_n_rock_wall, "Bloqueo" => :royal_n_taxi,
      "Tendero Muebles" => :royal_n_furniture, "Tendero Paredes Suelos" => :royal_n_walls_floors,
      "Door" => :royal_n_door, "Home door" => :royal_n_door, "ExitArrow" => :loc_exit,
      "TV" => :loc_sign_tv, "Round TV" => :loc_sign_tv, "Cute TV" => :loc_sign_tv,
      "Breakable Door" => :royal_n_weak_door, "Mud Ball" => :royal_n_mud_ball, "Red Balloon" => :royal_n_balloon,
      "Blue Balloon" => :royal_n_balloon, "Yellow Balloon" => :royal_n_balloon
    }
    # The things by their sheet. The sheet of the Poke Balls and bins and the Pokemon's own are told apart below.
    THINGS = [
      [/\AOBJ_Humo/, :royal_n_smoke], [/\AOBJ_Rueda/, :royal_n_wheel], [/\AOBJ_AscensorPiston/, :royal_n_lift],
      [/\AOBJ_Tren/, :royal_n_train], [/\AOBJ_Barco/, :royal_n_boat], [/\AOBJ_Taxi/, :royal_n_taxi],
      [/\AOBJ_Vagoneta/, :royal_mine_cart], [/\AOBJ_varios_2/, :royal_n_cone], [/\AOBJ_varios_3/, :royal_n_rocks],
      [/\AOBJ_roca/, :royal_n_rock], [/\AOBJ_Hoguera/, :royal_n_fire], [/\AMOLINO/, :royal_n_windmill],
      [/\AOBJ_brill_mina/, :royal_n_mining], [/\AOBJ_sombra/, :royal_n_shadow], [/\AOBJ_Flores/, :royal_n_flowers],
      [/\A(?:OBJ_Pantalla|Pantalla Estadio)/, :royal_n_screen], [/\AHEAL_/, :royal_n_healer]
    ]
    THING_SHEET = /\A(?:OBJ_|HEAL_|MOLINO|Pantalla Estadio|poppables|breakables)/
    # The rails that turn in the Chromatic Mine wear the lift's sheet: their switch, by event.
    RAILS = { 1 => :royal_mine_switch1, 2 => :royal_mine_switch2, 3 => :royal_mine_switch3 }
    # What the map itself draws at an event, by the words its script call says: [regexp, words].
    SPOKEN = [
      [/papelera est(?:á|a) vac/, :loc_sign_bin], [/chimenea/, :royal_n_fireplace],
      [/libros|revistas/, :loc_sign_shelf], [/cuarto de mam/, :royal_n_mum_door], [/\bcama\b/, :royal_n_bed],
      [/nevera/, :royal_n_fridge], [/La cocina/, :royal_n_kitchen], [/fregadero/, :royal_n_sink],
      [/escritorio/, :royal_n_desk],
      [/Nintendo Switch|videoconsola/, :royal_n_console], [/peluche/, :royal_n_plush],
      [/\btele\b|gran televisi/, :loc_sign_tv], [/trofeos/, :royal_n_trophies], [/p(?:ó|o)ster/, :royal_n_poster],
      [/estatua de Croagunk/, :royal_n_croagunk], [/gorras/, :royal_n_caps], [/saco de boxeo/, :royal_n_punchbag],
      [/mancuernas/, :royal_n_dumbbells], [/planta de aroma/, :royal_n_plant], [/cosm(?:é|e)ticos/, :royal_n_cosmetics],
      [/corcho/, :royal_n_corkboard], [/verja antigua/, :royal_n_gate], [/subirte al elevador/, :royal_n_lift],
      [/paso est(?:á|a) cortado/, :royal_n_barrier], [/quedan m(?:á|a)s setas/, :royal_n_mushrooms],
      [/peque(?:ñ|n)a cueva/, :royal_n_cave], [/m(?:á|a)quina arcade/, :royal_n_arcade]
    ]
    # Of those, what is part of the landscape and no piece of furniture.
    LANDSCAPE = [:royal_n_gate, :royal_n_lift, :royal_n_barrier, :royal_n_mushrooms, :royal_n_cave, :royal_n_arcade]
    MESSAGE_CALL = /pbMessageBlack\s*\((.*)/m
    # The sheet that draws Poke Balls, bins and balls half buried in the sand, by its row and frame.
    BALL_SHEET = "OBJ_Pokeball"
    BALL_FRAMES = { [2, 2] => :loc_sign_bin, [2, 3] => :loc_sign_bin,
                    [4, 2] => :royal_n_buried_ball, [4, 3] => :royal_n_buried_dots }
    # Balls whose editor name tells the Pokemon inside.
    STARTER_BALL = /\A(?:Poke\d [A-Z]+|Pokeball \d|Starter a mama)\z/
    # A Pokemon someone looks for, which its name tells from the rest.
    LOST = /perdido/
    # A drawing of the player the scenes move, by its sheet.
    DOUBLE = /\A(?:trainer_POKEMONTRAINER_|Victor\d|Gloria\d)/
    # Events with nothing to show: triggers, helpers and the machines of a room no one enters, by [map, event].
    UNSEEN = [[85, 109], [89, 57], [133, 1], [133, 90], [133, 91], [133, 92], [133, 101], [133, 102], [133, 107]]
    # The day-care staff, by [map, event].
    STAFF = { [132, 2] => :royal_n_daycare, [132, 10] => :royal_n_leveler, [144, 73] => :royal_n_incense }

    # An editor name as the locator takes it: empty for the mapper's notes, so that the sheet names the event.
    def self.own_name(name)
      n = PokeAccess::Util.utf8(name.to_s)
      n =~ NOTES ? "" : n
    end

    # The name of an event before core's, or nil to leave it to core: a trainer to fight, a locked door and one a
    # puzzle declares are core's.
    def self.name(ev)
      loc = PokeAccess::Locator
      own = loc.own_name(ev)
      return nil if loc.trainer_named?(own) || PokeAccess::Puzzles.piece_name(ev) || loc.locked_door?(ev)
      return lift_exit(ev) if loc.transfer_event?(ev)
      sheet = PokeAccess::Util.utf8(ev.character_name.to_s)
      label = who(ev, sheet) || what(ev, sheet, own)
      label.is_a?(Symbol) ? PokeAccess::I18n.t(label) : label
    end

    # A lift that leaves the map, named as one with where core says it leads; nil for any other exit.
    def self.lift_exit(ev)
      return nil unless spoken(ev) == :royal_n_lift
      "#{PokeAccess::I18n.t(:royal_n_lift)}, #{PokeAccess::Locator.event_name(ev)}"
    end

    # A character by their sheet, a person by their post or the player's double, or nil.
    def self.who(ev, sheet)
      return STAFF[place(ev)] if STAFF.key?(place(ev))
      return PokeAccess::Locator.stranger_name(sheet) if STRANGERS.include?(place(ev)) && !met?(ev)
      return ($game_switches[PHOTOGRAPHER_MET] ? game_word("Casimiro") : :royal_n_photographer) if sheet == PHOTOGRAPHER
      return player_name if sheet =~ DOUBLE
      name = CHARACTERS[sheet.sub(/_\d+\z/, "")] || (sheet =~ LEADER ? $1 : nil)
      name && game_word(name)
    end

    # The player's name, which their double is said by, or a person before they have one.
    def self.player_name
      name = PokeAccess::Util.utf8(($player.name rescue "").to_s)
      name.empty? ? :loc_person : name
    end

    # What a thing or a Pokemon is: by its sheet, by the editor name that tells it (ROLES) or by what it says.
    def self.what(ev, sheet, own)
      return ball(ev, own) if sheet == BALL_SHEET
      return RAILS[ev.id] if RAILS.key?(ev.id) && place(ev)[0] == PokeAccess::RoyalMine::MAP
      return species(sheet) if sheet =~ /\APOKE_/ && own !~ LOST
      return PokeAccess::Berry.label(ev) if own == "Planta Bayas"
      told = spoken(ev) || ROLES[own.sub(/\s*size\(.*\z/, "")]
      return told if told
      drawn = THINGS.find { |re, _words| sheet =~ re }
      drawn && drawn[1]
    end

    # An event on the ball sheet that is not a plain item: a bin, a ball half buried or one a starter is in; else nil.
    def self.ball(ev, own)
      frame = BALL_FRAMES[picture(ev)]
      return frame if frame
      own =~ STARTER_BALL ? ((PokeAccess::Data.item_id(:POKEBALL)[1] rescue nil) || "Poké Ball") : nil
    end

    # The species a Pokemon's sheet draws, its form number and the f and s that mark a female and a shiny left out.
    def self.species(sheet)
      base = sheet.sub(/\APOKE_\s*/, "").sub(/_(?:\d+|RODAR|shiny)\z/i, "")
      [base, base.sub(/[fs]+\z/, "")].each do |name|
        key = PokeAccess::Locator.species_key(name.upcase)
        said = key && PokeAccess::Data.species_name(key)
        return said.to_s if said && !said.to_s.empty?
      end
      nil
    end

    # What the first message of the live page's script calls says the event is (SPOKEN), or nil.
    def self.spoken(ev)
      return nil unless ev.character_name.to_s.empty?
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array)
      PokeAccess::Locator.script_calls(list).each do |call|
        next unless PokeAccess::Util.utf8(call) =~ MESSAGE_CALL
        text = $1.gsub(/\s+/, " ")
        hit = SPOKEN.find { |re, _words| text =~ re }
        return hit && hit[1]
      end
      nil
    end

    # The row and frame its live page draws an event with, as [direction, pattern].
    def self.picture(ev)
      g = (PokeAccess.ivar(ev, :@page).graphic rescue nil)
      g ? [g.direction, g.pattern] : nil
    end

    # Whether a leader met on the road has given their name: their event keeps it in a self switch.
    def self.met?(ev)
      map, id = place(ev)
      ["A", "B"].any? { |ch| PokeAccess::World::Flags.self_switch([map, id, ch]) }
    end

    # An event's [map, id].
    def self.place(ev)
      [PokeAccess.ivar(ev, :@map_id) || ($game_map.map_id rescue nil), ev.id]
    end

    # A name the game writes, in the language it is played in.
    def self.game_word(text)
      PokeAccess.clean((_INTL(text) rescue text).to_s)
    end

    # Whether an event is drawn as a thing.
    def self.thing?(ev)
      ev.character_name.to_s =~ THING_SHEET ? true : false
    end

    # Whether the map draws a piece of furniture at the event, which tells what it is when looked at, as a sign does.
    def self.furniture?(ev)
      label = spoken(ev)
      label && !LANDSCAPE.include?(label) ? true : false
    end

    # Whether an event is one of the unseen ones: UNSEEN, the camera flashes, whose frame is blank, and the taxi's
    # drawing, which has nothing to say beside the taxi one talks to.
    def self.unseen?(ev)
      sheet = ev.character_name.to_s
      return true if UNSEEN.include?(place(ev))
      return true if sheet =~ /\AOBJ_varios_2/ && picture(ev) != [2, 0]
      sheet =~ /\AOBJ_Taxi/ && !PokeAccess::Locator.has_commands?(ev) ? true : false
    end
  end
end

PokeAccess::Game.define("royal") do
  names = PokeAccess::RoyalNaming
  name_event(:royal_n_staff, :sprite => "NPC_Staff_Gym_M")
  name_event(:royal_n_staff, :sprite => "NPC_Staff_Gym_F")
  name_event(:royal_n_cameraman, :sprite => "NPC_Camara")
  # An item on a page with no picture, the one on the ground nobody sees.
  name_event(:loc_hidden_item, :map => 131, :event => 27)
  override("PokeAccess::Locator", :own_name) { |_mod, original, _args| names.own_name(original.call) }
  event_name { |ev| names.name(ev) }
  event_category(:objects) { |ev| names.thing?(ev) }
  override("PokeAccess::Locator", :sign_event_uncached?) do |_mod, original, args|
    names.furniture?(args[0]) || original.call
  end
  event_hidden { |ev| names.unseen?(ev) }
end
