# Vitro's events by what a sighted player sees. Many keep a name of the editor's own (a copied event, a joke, "Trade", "P1 2",
# the English "Kris" and "Silver") or their sheet's file name without its accents: the cast is said by the name the game gives
# them, in its language, a Pokemon by its species, anyone else and each thing by what their sheet draws, and what the map's
# tiles draw by what it does. A disguise says only what it looks like (Petrel as the Director or as his boss, a Malamar as the
# player's friend).
module PokeAccess
  module VitroNaming
    # The cast by sheet, less its pose ("trchar077_1"), as the Spanish text names them.
    CAST = {
      "trchar003" => "Verde", "trchar061" => "Lt. Surge", "trchar063" => "Sachiko", "trchar064" => "Sabrina",
      "trchar067" => "Mento", "trchar068" => "Koga", "trchar069" => "Bruno", "trchar070" => "Karen", "trchar071" => "Lance",
      "trchar072" => "Pegaso", "trchar073" => "Antón", "trchar074" => "Blanca", "trchar075" => "Morti",
      "trchar076" => "Yasmina", "trchar077" => "Aníbal", "trchar078" => "Fredo", "trchar079" => "Débora",
      "trchar080" => "Protón", "trchar081" => "Petrel", "trchar082" => "Atenea", "trchar083" => "Atlas",
      "trchar085" => "Eusine", "trchar086" => "Tamao", "trchar087" => "Umeko", "trchar088" => "Sakura",
      "trchar089" => "Komomo", "trchar090" => "Satsuki", "trchar213" => "Manati", "trchar244" => "Rika",
      "trchar271" => "Cintia", "Cesar" => "César", "FOtto" => "F.Otto", "Elm" => "Elm", "Oak" => "Oak", "Bill" => "Bill",
      "Buena" => "Buena", "Rosa" => "Rosa", "Nardo" => "Nardo", "Madre" => "Mamá", "Castor" => "Cástor",
      "Director" => "Director", "sabio" => "Eulogio"
    }
    # The variable that keeps the name of who wears a sheet: the player's friend, a boy or a girl, and the rival.
    NAMED_IN = { "trchar000" => 14, "trchar001" => 14, "trchar004" => 12 }
    # The Kimono Girls, one of whom has not given her name when she first speaks (map 68): her line's name box goes first.
    KIMONO = /\Atrchar0(?:8[6-9]|90)\z/
    # Those who give their names on a sheet many wear, by the editor's own.
    GIVEN = { "sem" => "Marta", "vicky" => "Vicki", "sabbino" => "Sabino", "domingo" => "Domingo", "flora" => "Flora",
              "josué" => "Josué", "miguel" => "Miguel", "lisi" => "Lisi", "luna" => "Luna" }
    # What the editor calls someone by what they are there for, less a number or a mark after it.
    ROLES = { "organizador" => :vitro_n_host, "encargado" => :vitro_n_attendant, "criadora" => :vitro_n_daycare_lady,
              "asistente" => :vitro_n_assistant, "carbonero" => :vitro_n_charcoal, "rey del karate" => :vitro_n_karate_king,
              "move tutor" => :vitro_n_move_tutor, "tutor movimientos" => :vitro_n_move_tutor,
              "quita movimiento" => :vitro_n_move_deleter }
    # Who a sheet of a person shows, less its number.
    PEOPLE = {
      "Senor" => :vitro_n_man, "Senora" => :vitro_n_woman, "Chico" => :vitro_n_boy, "Chica" => :vitro_n_girl,
      "Nino" => :vitro_n_little_boy, "Nina" => :vitro_n_little_girl, "Preschooler_M" => :vitro_n_little_boy,
      "Anciano" => :vitro_n_old_man, "Anciana" => :vitro_n_old_woman, "Recepcionista" => :vitro_n_receptionist,
      "Repartidor" => :vitro_n_courier, "Nurse_Joy" => :vitro_n_nurse, "Tendero" => :loc_shopkeeper,
      "Tendera" => :loc_shopkeeper, "Musician" => :vitro_n_musician, "Rich_Boy" => :vitro_n_rich_boy,
      "Worker" => :vitro_n_worker, "Scientist_F" => :vitro_n_scientist_f, "Clerk_F" => :vitro_n_clerk_f,
      "Clerk_M" => :vitro_n_clerk_m, "Maid" => :vitro_n_maid, "Doctor" => :vitro_n_doctor, "Hombre" => :vitro_n_man_in_black,
      "Janitor" => :vitro_n_janitor, "Waitress" => :vitro_n_waitress, "Backpacker_M" => :vitro_n_backpacker,
      "Consejitos" => :vitro_n_man_glasses
    }
    # The guide of a Gym, who wears "Consejitos" too, by the maps of the Gyms.
    GYMS = [30, 35, 47, 48, 57, 75, 86, 97]
    # The sheets that draw one of the game's trainer classes under another name, by the class's number.
    CLASSES = { "Roughneck" => 13, "Policeman" => 24, "Breeder_M" => 23, "Ranger" => 40 }
    # Things by the sheet that draws them.
    THINGS = {
      "Estatua Persian" => :vitro_n_persian_statue, "Fuente" => :vitro_n_fountain, "arbol" => :vitro_n_tree,
      "Obra" => :vitro_n_works_fence, "Railes" => :vitro_n_rails, "Gym_Tubo" => :vitro_n_pipe, "Tuberia" => :vitro_n_pipe,
      "Gym_block" => :vitro_n_block, "Gym_Gear" => :vitro_cianwood_wheel, "Gym_cascada" => :vitro_cianwood_waterfall,
      "TeatroCortina" => :vitro_n_curtain, "LienzoRika" => :vitro_n_canvas, "Triangulo" => :vitro_n_triangle,
      "Huevo" => :vitro_n_egg, "balls" => :vitro_n_poke_balls, "Object ball" => :vitro_n_poke_ball,
      "electric" => :vitro_n_electric_fence, "puertas" => :vitro_n_door, "doors8" => :vitro_n_door, "Fuego Vela" => :vitro_n_candle,
      "Turbina" => :vitro_n_turbine, "Pilar" => :vitro_n_pillar, "Cartel giratorio" => :vitro_n_spinning_sign,
      "Armario" => :vitro_n_wardrobe, "Paredes" => :vitro_n_wall, "ObjectShine" => :vitro_n_sparkle
    }
    # The sheets of THINGS an event may wear and still go by a name of its own or by what it holds.
    HOLDERS = ["Object ball", "ObjectShine", "puertas", "doors8"]
    # A sheet named by a species' number, whatever is said after it ("245_a", "130s_swimming"), less the editor's own marker,
    # "001"; and the two legends drawn larger.
    SPECIES = /\A(\d{3,4})(?:f?s?)(?:_\w+)?\z/
    MARKER = "001"
    LEGENDS = { "Ho-oH Anim" => "250", "Lugia Anim" => "249" }
    # What the map's tiles draw, by the common event it runs, and by the script it calls.
    SPOTS = { 6 => :vitro_n_bed, 7 => :loc_sign_tv, 8 => :loc_sign_bin, 32 => :loc_sign_vending }
    SPOT_CALLS = [[/\bpbShowMap\b/, :vitro_n_town_map], [/\bpb(?:TradeLog|ShowBattleTowerRank)\b/, :loc_sign_computer],
                  [/\bpbBerryBlender\b/, :vitro_n_blender], [/\bpbSlotMachine\b/, :vitro_n_slots],
                  [/\bpbSetPokemonCenter\b/, :loc_healing_machine]]
    # What only its makers use, on tiles that draw nothing to look at.
    MAKERS = /\bpbCompileTrainerLists\b|\bpbDebugSurfTile\b|\bKeyboardText\.diagnose\b/
    # A trainer whose sight the editor left without its closing parenthesis ("Trainer(1").
    OPEN_RANGE = /\ATrainer\(\d+\z/

    # The event's name before core's, or nil: none for one that leads elsewhere, that a puzzle names or that is named for its
    # sight.
    def self.event_name(ev)
      locator = PokeAccess::Locator
      return nil if PokeAccess::Puzzles.piece_name(ev)
      own = PokeAccess::Util.utf8(locator.own_name(ev))
      return locator.trainer_name(ev) if own =~ OPEN_RANGE
      return nil if locator.transfer_event?(ev) || (locator.trainer_named?(own) && locator.sight_role(ev) != :plain)
      return spot(ev) if ev.character_name.to_s.empty?
      return nil unless locator.visible?(ev)
      seen(ev, PokeAccess::Util.utf8(ev.character_name.to_s), own)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # What a sheet shows: a Pokemon, a thing or someone.
    def self.seen(ev, sheet, own)
      species(sheet) || thing(ev, sheet, own) || person(ev, sheet, own)
    end

    # The species of a sheet named by its number, or nil.
    def self.species(sheet)
      return nil if sheet == MARKER
      number = LEGENDS[sheet] || (sheet =~ SPECIES ? $1 : nil)
      number && PokeAccess::Locator.sprite_species(number)
    end

    # The word for a sheet that draws a thing; nil for one of HOLDERS that core names.
    def self.thing(ev, sheet, own)
      key = THINGS[sheet]
      return nil unless key
      locator = PokeAccess::Locator
      return nil if HOLDERS.include?(sheet) && (locator.lens_tile?(ev) || locator.item_ball?(ev) || own =~ /\A(?:Item|Puerta)/)
      PokeAccess::I18n.t(key)
    end

    # Whether an event is filed under objects by what its sheet draws.
    def self.object?(ev)
      sheet = PokeAccess::Util.utf8(ev.character_name.to_s)
      THINGS[sheet] || species(sheet) ? true : false
    end

    # Someone, by the name the game gives them, their role or their sheet; nil leaves it to core.
    def self.person(ev, sheet, own)
      base = sheet =~ /\Atrchar/ ? sheet.sub(/_\d+\z/, "") : sheet.sub(/_?\d+\z/, "")
      locator = PokeAccess::Locator
      return named_in(NAMED_IN[base]) || locator.text_speaker(ev) || PokeAccess::I18n.t(:loc_person) if NAMED_IN[base]
      return locator.text_speaker(ev) || game_name(CAST[base]) if base =~ KIMONO
      return game_name(CAST[base]) if CAST[base]
      given = GIVEN[own.downcase]
      return game_name(given) if given
      role = ROLES[own.downcase.sub(/[\s\d!]+\z/, "")]
      return PokeAccess::I18n.t(role) if role
      locator.text_speaker(ev) || (locator.shop_event?(ev) ? PokeAccess::I18n.t(:loc_shopkeeper) : look(base))
    end

    # Who a sheet of a person shows: the class of the game that it draws, the Gym's guide or a word for it.
    def self.look(base)
      locator = PokeAccess::Locator
      return locator.trainer_class_name(CLASSES[base]) if CLASSES[base]
      return PokeAccess::I18n.t(:vitro_n_gym_guide) if base == "Consejitos" && GYMS.include?($game_map.map_id)
      PEOPLE[base] ? PokeAccess::I18n.t(PEOPLE[base]) : locator.sprite_trainer_class(base)
    end

    # The name kept in a game variable, or nil until it holds one.
    def self.named_in(id)
      name = $game_variables[id]
      name.is_a?(String) && !name.strip.empty? ? PokeAccess::Util.utf8(name) : nil
    end

    # A name of the cast in the language the game is played in, which translates it among its trainers' or its scripts'.
    def self.game_name(name)
      said = (pbGetMessageFromHash(MessageTypes::TrainerNames, name) rescue name).to_s
      said = _INTL(name) if said == name
      PokeAccess::Util.utf8(said)
    end

    # What the map's tiles draw where an event with no sheet runs one of the game's common events or screens, or nil; one with
    # words of its own is a sign, which core names by them.
    def self.spot(ev)
      list = PokeAccess.ivar(ev, :@list)
      return nil if !list.is_a?(Array) || PokeAccess::Locator.sign_event?(ev)
      called = list.find { |c| (c.code rescue 0) == PokeAccess::EventPages::COMMON_EVENT }
      key = called && SPOTS[called.parameters[0]]
      hit = key ? nil : SPOT_CALLS.find { |re, _k| PokeAccess::Locator.script_calls(list).any? { |s| s =~ re } }
      key ||= hit && hit[1]
      key ? PokeAccess::I18n.t(key) : nil
    end

    # Whether an event is one its makers left for themselves, with nothing drawn.
    def self.makers?(ev)
      return false unless ev.character_name.to_s.empty?
      list = PokeAccess.ivar(ev, :@list)
      list.is_a?(Array) && PokeAccess::Locator.script_calls(list).any? { |s| s =~ MAKERS }
    end
  end
end

PokeAccess::Game.define("vitro") do
  event_name { |ev| PokeAccess::VitroNaming.event_name(ev) }
  event_category(:objects) { |ev| PokeAccess::VitroNaming.object?(ev) }
  event_hidden { |ev| PokeAccess::VitroNaming.makers?(ev) }
end
