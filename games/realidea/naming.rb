# Realidea's events where the editor's own name misleads or says nothing: the cast under shorthand ("jere", "owen2",
# "terepiano"), Metis's members, crowds named by a joke, scenery filed as people, and the Sableye that lie in wait as a
# glint, named as trainers. The cast goes by the name box of its lines (\tg[Name]), then by its sheet.
module PokeAccess
  module RealideaNaming
    # The cast by the sheet that draws them, as the name boxes write them.
    CAST = {
      "owen" => "Owen", "owenmorido" => "Owen", "Owenatado" => "Owen", "A owen se le mueve" => "Owen",
      "Elliot" => "Elliot", "Simon" => "Simon", "Jeremiah" => "Jeremiah", "Jerebuzo" => "Jeremiah",
      "Tetareza" => "Teresa", "Teresilla" => "Teresa", "AlbaSinTetis" => "Alba", "Tetis3" => "Lilliana",
      "Lilianapeque" => "Lilliana", "LillianaVillana aunque siempre lo ha sido" => "Lilliana",
      "Sarajajaaajajaajajaja" => "Sara", "Sarapeque" => "Sara", "beatriz" => "Bea", "HayaLlorando" => "Haya",
      "HayaAsustada" => "Haya", "aster" => "Aster", "atenea" => "Atenea", "Atlaswapo" => "Atlas", "ciara" => "Ciara",
      "edward" => "Edward", "silver" => "Silver", "Natasha" => "Natasha", "Natasha2" => "Natasha", "Bik_dik" => "Kenn",
      "lider_bicho_shota NUMBER ONE" => "Abi", "oooooooooooooowoooooooooooooooo" => "Aimi", "viejareana" => "Dhara",
      "RogerMetelo" => "Roger", "wallyani" => "Roger", "M-metelo_ya" => "Roger", "MespritWAIFU" => "Hisia",
      "prims" => "Prims", "Elena_tuh_ereh_muh_wapa_uwu" => "Elenya", "Magearna" => "Magearna", "Faemie" => "Faemie",
      "Darmanitan" => "Darmanitan", "CarnivineConSombrero" => "Carnivine", "megasteelix" => "Steelix",
      "charizard morto" => "Charizard", "magikarpio" => "Magikarp", "Ballena GORDA" => "Kyogre",
      "Heatran chungo" => "Heatran", "Bien_metida" => "Celesteela", "rowletdurmiendo" => "Rowlet",
      "lionel" => "Lionel", "lionelpose" => "Lionel", "simp" => "Prims",
      "LiderUltimo" => "Bay", "SobreMantine" => "Mantine", "archencaido" => "Archen", "dewgong2" => "Dewgong",
      "snorla" => "Snorlax", "erbichotest" => "Faemie", "erbichotestbrillo" => "Faemie", "Albita volando" => "Alba",
      "abracho" => "Lilliana", "beatrizlaugh" => "Bea", "JeremiahCayendo" => "Jeremiah",
      "JerebuzoPantallaca" => "Jeremiah", "Owenanimacion" => "Owen", "owenanimacion2" => "Owen",
      "Owensegundo" => "¿Owen?", "Terebaby" => "Teresa", "Haya" => "Haya", "camuss" => "Camus",
      "Sarajajaaajajaajajaja CAIDA JAJAJAJAJA" => "Sara", "Cintia" => "Cintia", "hielitolider" => "Douglas",
      "Bien_metidaBrillo" => "Celesteela", "Sacada" => "Celesteela", "SacadaBrillo" => "Celesteela"
    }
    # Pokemon whose sheet neither numbers nor names them, by species.
    SPECIES = { "besito" => 370, "gastlymaldito" => 92, "jynx" => 124 }
    # Things, not people, by their sheet: the word each goes by.
    THINGS = {
      "Cofre" => :loc_chest, "tele" => :loc_sign_tv, "ventana" => :loc_sign_window, "niebla" => :rea_ev_fog,
      "arenita" => :rea_ev_dust, "brillosableye" => :rea_ev_glint, "lucecita" => :rea_ev_glint,
      "distorsion" => :rea_ev_distortion,
      "metro" => :rea_ev_train, "metropostes" => :rea_ev_post, "fuenteMR" => :rea_ev_fountain,
      "fuenteMRAgata" => :rea_ev_fountain, "fuenteMR inv" => :rea_ev_fountain, "BarcoCarga" => :rea_ev_ship,
      "Barco" => :rea_ev_ship, "Antorchitas" => :rea_ev_torch, "Pantallitas" => :rea_ev_screen,
      "pantallagigante" => :rea_ev_screen, "llama" => :rea_ev_flame, "Hoguerita" => :rea_ev_bonfire,
      "Puertita" => :rea_ev_door, "Silla" => :rea_ev_chair, "Camas" => :rea_ev_bed, "camaarmario" => :rea_ev_wardrobe,
      "cristalito" => :rea_ev_crystal, "escrituras" => :rea_ev_inscription, "Railes" => :rea_ev_rail,
      "Railes2" => :rea_ev_rail, "Verjas" => :rea_ev_gate, "terepiano" => :rea_ev_piano, "terepiano2" => :rea_ev_piano,
      "foco" => :rea_ev_spotlight, "cajas" => :rea_ev_box, "Cajita manaphy" => :rea_ev_box, "escudo" => :rea_ev_shield,
      "Escudo2" => :rea_ev_shield, "Espada" => :rea_ev_sword, "EspadaFix" => :rea_ev_sword,
      "Hieloflotando" => :rea_ev_ice, "hielo" => :rea_ev_ice, "Inundacion1" => :rea_ev_water,
      "Inundacion2" => :rea_ev_water, "Inundacion3" => :rea_ev_water, "susmarino" => :rea_ev_submarine,
      "elikopterus" => :rea_ev_helicopter, "elikopterus2" => :rea_ev_helicopter, "elikopterus3" => :rea_ev_helicopter,
      "Lamparas edward" => :rea_ev_lamp, "AparatoQueDaLuz" => :rea_ev_lamp, "Botoncitos" => :rea_ev_button,
      "Gacha" => :rea_ev_gacha, "PAPELERA_MAL" => :loc_sign_bin, "Monumento" => :rea_ev_monument,
      "abduscan2" => :rea_ev_ufo, "transmisor" => :rea_ev_transmitter, "Manaphyegg" => :rea_ev_egg,
      "Silbato" => :rea_ev_whistle, "Follantasma69" => :rea_ev_shadow, "teleports" => :rea_ev_teleporter,
      "PuertasOtakas" => :rea_ev_door, "MetisPuertas" => :rea_ev_door, "MetisPuertas2" => :rea_ev_door,
      "puerta gimnasio" => :rea_ev_door, "puertatemplo" => :rea_ev_door, "lucesalcantarilla" => :rea_ev_lamp,
      "SustitutoOW" => :rea_ev_decoy, "AguaGrifo" => :rea_ev_sink, "susmarino2" => :rea_ev_submarine,
      "BarcoEdward" => :rea_ev_ship, "Barrera2" => :rea_ev_barrier, "LigaBotones" => :rea_ev_button,
      "OrbeBlancoNegro" => :rea_ev_orb
    }
    # More sheets of things, which a puzzle or the editor names already: filed as objects, not people.
    OBJECTS = /\A(?:pinchos|chorro4|Vag|Palancas|cristalrojo|Cristal|LAVITA|Reliquias|Escaleras|BolaLUZ)/
    # Lights and sparkles with nothing to them, left out of the lists where their page runs nothing.
    DECOR = /\A(?:AntorchitasLucecitas|candel|lucecitasnavide|lucesalcantarilla|Lucierganas)/
    # What the editor's shorthand stands for on people no line of theirs names, by the start of the name.
    WORDS = [
      [/\Aest\d*\z/i, :rea_ev_student], [/\A100tifico/i, :rea_ev_scientist], [/\Aninyo/i, :rea_ev_boy],
      [/\Aninya/i, :rea_ev_girl], [/\Ale+niador/i, :rea_ev_woodcutter], [/\Aconsejorro/i, :rea_ev_gym_guide],
      [/\Acashier/i, :loc_shopkeeper], [/\Amontanero/i, :rea_ev_hiker], [/\Aguarda/i, :rea_ev_guard],
      [/\Avieja/i, :rea_ev_old_woman], [/\Aviejo/i, :rea_ev_old_man], [/\A(?:chica)?fantasma/i, :rea_ev_ghost_girl],
      [/\Asombrariendo/i, :rea_ev_shadow], [/\Abuzo/i, :rea_ev_diver], [/\Aprof\z/i, :rea_ev_teacher],
      [/\Ae?s?caleras/i, :rea_ev_stairs], [/\Achacha\z/i, :rea_ev_gym_guide], [/\Ani.{1,2}oturbio/i, :rea_ev_boy],
      [/\Apilademetis/i, :rea_ev_metis]
    ]
    # What people no line of theirs names are, by the sheet that draws them.
    ROLES = { "nadadora" => :rea_ev_swimmer, "nadadora2" => :rea_ev_swimmer, "BW065" => :rea_ev_police }
    # Someone lying unconscious after the last fight, named for it ("simontumbado").
    FALLEN = /\A([a-z]+)tumbad[oa]\z/i
    # Sheets that show no one the game has named: a boy the editor put in for anyone, Metis's people in disguise, someone
    # seen from behind in a chair, whoever takes the gift codes and will not say who they are, and people left floating.
    STRANGERS = /\A(?:Shota|incogmetis|Sillasenor\d|Yurint|azazaza\w*|lider\sardilla2?|BW\d+\sflotando)\z/
    # Metis's members, in uniform or in disguise.
    METIS = /\A(?:MetisTi[ao]|Buzometis)\z/
    # Names without a sheet, drawn by the map's own tiles.
    TILES = { "town map right" => :rea_ev_town_map, "frigo" => :rea_ev_fridge, "la hora" => :rea_ev_clock,
              "silla del reloj" => :rea_ev_chair, "item" => :loc_object, "macaco" => :rea_ev_plush,
              "maquina refresco" => :rea_ev_vending }
    # Those of the sunken ship, all named "Iman" by the editor, by map and event; the rest of them give an object.
    SHIP = { [278, 10] => :rea_ev_music_box, [279, 4] => :rea_ev_telegraph, [281, 12] => :rea_ev_magnet }
    # Names left on what goes by the object it gives.
    GIVEN = /\A(?:iman|coso\scon\sagua)\z/i
    # The event that stands in for the Mankey at the piano.
    MANKEY = [/\Aevento\smankey\z/i, 56]
    # Shorthand and jokes that name no one: core says who stands there by what they say and wear.
    LABELS = /\A(?:JJJJ|simp|versus|moza|man|sus|evento|chano|tioauxili|npc\skarate|g\suarda|s\sARA|girar|bola|prota|\\pn|
                senyorenfermo|seniorlider|Senyorita|Trainerr?|rival|contrincante|lider|Member|agg|aeg|emp|skar|stee|
                regala\shuevo|ciara\snpc|se.{1,2}or\s(?:bribeado|rompe.*))\z/xi

    # The common event that opens the shop (TIENDA).
    SHOP_COMMON_EVENT = 39

    # The name of an event that leads nowhere, fights no one for its sight and that no puzzle names; nil for core's.
    def self.event_name(ev)
      locator = PokeAccess::Locator
      return nil if locator.transfer_event?(ev) || PokeAccess::Puzzles.piece_name(ev)
      sheet = ev.character_name.to_s
      own = locator.own_name(ev)
      return PokeAccess::I18n.t(:loc_shopkeeper) if clerk?(ev)
      return tile_name(ev, own) if sheet.empty?
      return PokeAccess::I18n.t(thing(ev, sheet)) if THINGS[sheet]
      return PokeAccess::Data.species_name(SPECIES[sheet]) if SPECIES[sheet]
      return nil if locator.trainer_named?(own) || unnamed?(ev, sheet, own)
      species = own =~ /\Asombra/i ? nil : locator.sprite_species(sheet)
      return species if species
      person(ev, sheet, own)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # True for who opens the shop by its common event, whatever the editor called them.
    def self.clerk?(ev)
      list = PokeAccess.ivar(ev, :@list)
      list.is_a?(Array) && !ev.character_name.to_s.empty? &&
        list.any? { |c| (c.code rescue 0) == 117 && c.parameters[0] == SHOP_COMMON_EVENT }
    end

    # True for an event the editor left without a name, unless its sheet or its first line says who it is.
    def self.unnamed?(ev, sheet, own)
      return false unless PokeAccess::Locator.placeholder_name?(own)
      CAST[sheet].nil? && !(sheet =~ STRANGERS) && !(sheet =~ METIS) && !hidden_speaker?(ev)
    end

    # The word for a thing: a glint that opens a book is that book.
    def self.thing(ev, sheet)
      return THINGS[sheet] unless sheet == "lucecita"
      book = PokeAccess::Locator.script_call_find(ev, [PokeAccess.ivar(ev, :@list) || []]) { |s| s =~ /pbBook/ }
      book ? :rea_ev_book : THINGS[sheet]
    end

    # A person's name: the one in the box of their first line, an unknown one where it hides it ("???"), the cast by its
    # sheet, Metis's members, then what the shorthand stands for.
    def self.person(ev, sheet, own)
      return PokeAccess::I18n.t(:msg_speaker_unknown) if hidden_speaker?(ev) && !thing?(ev)
      known = CAST[sheet]
      return PokeAccess::Locator.text_speaker(ev) || known if known
      return PokeAccess::I18n.t(:rea_ev_metis) if sheet =~ METIS
      said = PokeAccess::Locator.text_speaker(ev)
      return said if said
      return PokeAccess::Util.capitalized($1) if own =~ FALLEN
      return PokeAccess::I18n.t(:msg_speaker_unknown) if sheet =~ STRANGERS
      word = WORDS.find { |re, _key| own =~ re }
      key = word ? word[1] : ROLES[sheet]
      key ? PokeAccess::I18n.t(key) : nil
    end

    # True when the live page's first line, or any other page's where that one says nothing, comes in a box that hides who
    # speaks.
    def self.hidden_speaker?(ev)
      live = first_line(PokeAccess.ivar(ev, :@list))
      lines = live ? [live] : (PokeAccess.ivar(ev, :@event).pages rescue []).map { |pg| first_line((pg.list rescue nil)) }
      lines.any? { |line| line =~ /\A\\tg\[\?+\]/ }
    end

    # The first line of text of a list of commands that has a name box, else its first line, or nil.
    def self.first_line(list)
      return nil unless list.is_a?(Array)
      lines = list.select { |c| (c.code rescue 0) == 101 }.map { |c| c.parameters[0].to_s }
      lines.find { |line| line =~ /\A\\tg\[/ } || lines[0]
    end

    # What an event drawn by the map's own tiles goes by, or nil.
    def self.tile_name(ev, own)
      key = SHIP[[($game_map.map_id rescue 0), ev.id]] || TILES[own.to_s.downcase]
      return PokeAccess::I18n.t(key) if key
      return PokeAccess::Locator.item_name(ev) if own =~ GIVEN
      own =~ MANKEY[0] ? PokeAccess::Data.species_name(MANKEY[1]) : nil
    end

    # True for a thing's sheet.
    def self.thing?(ev)
      sheet = ev.character_name.to_s
      THINGS[sheet] || sheet =~ OBJECTS ? true : false
    end

    # True for a light with no command on its page, for the whirl the clearing of the fog throws and for the Poke Balls
    # set on a Pokemon Center's machine as it heals.
    def self.hidden?(ev)
      sheet = ev.character_name.to_s
      return true if sheet == "despejar" || sheet == "pokeballscentropokemon"
      sheet =~ DECOR && !PokeAccess::Locator.has_commands?(ev) ? true : false
    end
  end
end

PokeAccess::Game.define("realidea") do
  override("PokeAccess::Locator", :placeholder_name?) do |_mod, original, args|
    args[0].to_s.strip =~ PokeAccess::RealideaNaming::LABELS ? true : original.call
  end
  override("PokeAccess::Locator", :sheet_words) do |_mod, original, args|
    next nil if args[0].to_s =~ PokeAccess::RealideaNaming::STRANGERS
    args[0].to_s =~ PokeAccess::RealideaNaming::METIS ? PokeAccess::I18n.t(:rea_ev_metis) : original.call
  end
  name_event(:rea_ev_rocket, :sprite => "rocketgal")
  name_event(:rea_decidueye_member, :sprite => "Bandecidueyes")
  name_event(:rea_decidueye_member, :sprite => "Bandecidueyes2")
  event_name { |ev| PokeAccess::RealideaNaming.event_name(ev) }
  event_category(:objects) { |ev| PokeAccess::RealideaNaming.thing?(ev) }
  event_hidden { |ev| PokeAccess::RealideaNaming.hidden?(ev) }
end
