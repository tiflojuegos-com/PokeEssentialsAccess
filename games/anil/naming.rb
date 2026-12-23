# Anil's events by what their sheets and lines show. Its mapper left tags of his own as editor names ("cienta", "asi",
# "Poke Lider", "MEW" on a truck, "Ball falsa" on a Pokemon that looks like an item) and names each sheet after who
# wears it: the tags are dropped and the sheets said in the game's spelling, the characters by the name the game gives
# them, once their lines have given it.
module PokeAccess
  module AnilNaming
    # A tag the mapper wrote for himself: it starts with a small letter ("ç" too), a size mark, a cuttable tree and a
    # breakable rock aside, and the opponent of the Battle Tower, whose sheet changes with each fight.
    TAG = /\A(?!size\(|cuttree|smashrock|oponente)(?:[a-z]|ç)[^_]*\z/
    # Other editor names that say less than the sheet.
    NOTES = ["Arbitro", "Asistenta", "Ash / Arceus", "Fotografo", "Gabriel legendarios", "Herminia",
             "NPC", "Niña bloqueo", "Oak escena Hoopa", "Poke Lider", "Psico", "Trader - Basic",
             "Urano / Yveltal"]
    # A species' own symbol for a name ("RAGINGBOLT"), and the sheets that draw a species: its number or symbol.
    SYMBOL = /\A[A-Z]+\z/
    SPECIES_SHEET = /\A(?:\d{3}(?:_\d+)?|[A-Z]{3,})\z/
    # Events copied from another Pokemon's, with its name still on, by [map, event].
    COPIED = [[25, 83], [105, 50]]
    # What people and machines do, by the editor name that tells it in short.
    ROLES = {
      "Asistente Centro Pokemon" => :anil_center_assistant, "Move Deleter" => :anil_center_assistant,
      "Cambiador Balls" => :anil_ball_changer, "Coin seller" => :anil_coin_seller,
      "Day Care Man" => :anil_daycare_man, "Day Care Lady" => :anil_daycare_lady,
      "Fossil reviver" => :anil_fossil_reviver, "MEW" => :anil_truck, "Slot Machine 4" => :anil_slot_machine,
      "Tienda PB" => :anil_bp_shop, "Tutor Huevo" => :anil_egg_tutor
    }
    # The characters, by sheet, as their own lines call them.
    CHARACTERS = {
      "Lider 1 bw" => "Brock", "Lider 2 bw" => "Misty", "Lider 4 bw" => "Erika", "Lider 6 bw" => "Sabrina",
      "Lider 6 bw 2" => "Sabrina", "Lider 7 bw" => "Blaine", "agatha" => "Agatha", "agenteMara" => "Agente Mara",
      "ash" => "Ash", "atenea" => "Comandante Atenea", "atlas" => "Comandante Atlas", "bill" => "Bill",
      "billPokemon" => "Bill", "blaine" => "Blaine", "bruno" => "Bruno", "bruno2" => "Bruno",
      "capitan" => "Capitán", "cintia" => "Cintia", "dalia" => "Dalia Oak", "erika" => "Erika",
      "fuji" => "Sr. Fuji", "gabriel" => "Gabriel Oak", "giovanni" => "Giovanni", "hoennAlana" => "Alana",
      "hoennCandela" => "Candela", "hoennErico" => "Erico", "hoennLeti" => "Leti", "hoennMarcial" => "Marcial",
      "hoennNorman" => "Norman", "hoennPetra" => "Petra", "hoennPlubio" => "Plubio", "hoennVito" => "Vito",
      "koga" => "Koga", "lance" => "Lance", "lorelei" => "Lorelei", "mama" => "Mamá",
      "maximo" => "Máximo", "mirto" => "Mirto", "oak" => "Prof. Oak", "presidente" => "Presidente",
      "prisma" => "Prisma", "prodigio" => "Don Prodigio", "sachiko" => "Sachiko", "surge" => "Teniente Surge",
      "surya" => "Surya", "trchar000" => "Rojo", "trchar001" => "Hoja", "urano" => "Urano", "urano2" => "Urano",
      "YVELTAL" => "Yveltal"
    }
    # The rival's sheets, and the variable that holds the name the player gives him.
    RIVAL_SHEETS = %w[azul azul2]
    RIVAL_NAME = 12
    # The sheets of what is no person nor Pokemon.
    THINGS = {
      "nubehumo" => :phen_cave, "chapoteo" => :anil_splash, "humo" => :anil_smoke, "luz" => :anil_light,
      "hoguera" => :anil_bonfire, "fuente" => :anil_fountain, "minicascada" => :anil_waterfall,
      "estatuaPersian" => :anil_persian_statue, "sombrita" => :anil_shadow, "bolaEnergia" => :anil_energy_ball,
      "huevosAves" => :pty_egg, "ascensorLiga" => :anil_lift, "silArticuno" => :anil_bird_silhouette,
      "silZapdos" => :anil_bird_silhouette, "silMoltres" => :anil_bird_silhouette,
      "Helice lab" => :anil_windmill, "Molino electrico" => :anil_windmill, "Molino electrico 2" => :anil_windmill,
      "Molino electrico sombra" => :anil_windmill_shadow, "Molino electrico sombra 2" => :anil_windmill_shadow,
      "nidoIncursion" => "Nido Alfa", "nidoIncursionPrisma" => "Nido Alfa", "masterBall" => "Master Ball"
    }
    # More sheets of things, named elsewhere.
    OBJECT_SHEETS = %w[Ultraportal rayosBarrera libro nevera microondas ventilador lavadora cortacesped]
    # What an event drawn by the map itself is, by the first words it says (the starters' Poke Balls, the doors of Silph
    # Co., the walls to climb), and the nurse's desk cup by the common event it runs.
    SPOKEN = [
      [/como Pokémon inicial/, :anil_starter_ball], [/puerta magnética/, :anil_magnetic_door],
      [/profundamente dormido/, "Snorlax"], [/máquina expendedora/, :anil_vending_machine],
      [/usar el Equipo de Escalada/, :loc_rock_climb], [/repicar la campana/, :anil_bell],
      [/ascensor está inoperativo/, :anil_lift], [/\A<b>Diario:/, :anil_diary], [/\AEs la tumba/, :anil_tomb],
      [/Nintendo Switch/, "Nintendo Switch"], [/restos de una especie de incubadora/, :anil_incubator],
      [/\AHay una interfaz/, :anil_control_panel],
      [/\A(?:Restos (?:cerámicos|fosilizados)|Reliquias antiguas|Son fragmentos de instrumentos|El cohete espacial)/,
       :anil_exhibit]
    ]
    CUP_COMMON_EVENT = 6
    # Unseen events that only move the backdrop or set the healing place, by [map, event].
    UNSEEN = [[23, 31], [199, 21]]

    # An editor name as the locator takes it: empty for the mapper's tags and copies and for a species' symbol, so that
    # the sheet names the event.
    def self.own_name(name, ev)
      n = PokeAccess::Util.utf8(name.to_s)
      return "" if n =~ TAG || NOTES.include?(n)
      return "" if ev && n =~ SYMBOL && ev.character_name.to_s =~ SPECIES_SHEET
      ev && COPIED.include?(place(ev)) ? "" : n
    end

    # An event's [map, id].
    def self.place(ev)
      [PokeAccess.ivar(ev, :@map_id) || ($game_map.map_id rescue nil), ev.id]
    end

    # The name of an event that leads nowhere: what it is by its sheet, who wears it (core's while their line hides them)
    # or the role its editor name tells.
    def self.event_name(ev)
      locator = PokeAccess::Locator
      return nil if locator.transfer_event?(ev) || PokeAccess::Puzzles.piece_name(ev)
      thing = thing(ev)
      return thing.is_a?(Symbol) ? PokeAccess::I18n.t(thing) : thing if thing
      who = character(ev.character_name.to_s)
      return locator.stranger?(ev, ev.character_name.to_s) ? nil : who if who
      role = ROLES[locator.own_name(ev)]
      role && PokeAccess::I18n.t(role)
    end

    # The character a sheet draws, the rival by the name the player gave him, or nil.
    def self.character(sheet)
      return CHARACTERS[sheet] unless RIVAL_SHEETS.include?(sheet)
      given = ($game_variables[RIVAL_NAME] rescue nil).to_s
      given =~ /[^\d\s]/ ? PokeAccess.clean(given) : "Azul"
    end

    # What an event that is no person nor Pokemon is, by its sheet or, drawn by the map, by what it says or runs (SPOKEN):
    # an i18n key or the game's own name for it; nil for the rest.
    def self.thing(ev)
      sheet = ev.character_name.to_s
      return THINGS[sheet] unless sheet.empty?
      list = commands(ev)
      return :anil_cup if list.any? { |c| (c.code rescue 0) == 117 && c.parameters[0] == CUP_COMMON_EVENT }
      line = first_line(list)
      found = line && SPOKEN.find { |words, _name| line =~ words }
      found && found[1]
    end

    # The first message of a command list as the event writes it, or nil.
    def self.first_line(list)
      first = list.find { |c| (c.code rescue 0) == 101 }
      first && PokeAccess::Util.utf8((first.parameters[0] rescue "").to_s)
    end

    # The commands of an event's live page.
    def self.commands(ev)
      list = PokeAccess.ivar(ev, :@list)
      list.is_a?(Array) ? list : []
    end

    # Whether an event's sheet draws a thing, filed with the objects.
    def self.thing?(ev)
      sheet = ev.character_name.to_s
      THINGS.key?(sheet) || OBJECT_SHEETS.include?(sheet)
    end

    # Whether an event is one of the unseen ones: the battle style's of the player's room, or UNSEEN.
    def self.unseen?(ev)
      PokeAccess::Locator.own_name(ev) == "Combate fijo" || UNSEEN.include?(place(ev))
    end
  end
end

PokeAccess::Game.define("anil") do
  sheet_names(
    "anciano2echado" => "anciano tumbado", "asistenta" => "asistente", "campistaa" => "campista",
    "cazabichas" => "cazabichos", "cazabichos_girado" => "cazabichos", "ciclisto" => "ciclista",
    "cientifica" => "científica", "cientifico" => "científico", "ebano" => "hombre",
    "empresariaa" => "empresaria", "estudianta" => "estudiante", "fotografa" => "fotógrafa",
    "Fotografo" => "fotógrafo", "gordo" => "hombre", "guay" => "aspirante", "guaya" => "aspirante",
    "hombrenegro" => "hombre de negro", "hombrePrisma" => "hombre", "jovenrica" => "joven rica",
    "jugon" => "jugón", "kimono" => "chica kimono", "ladron" => "ladrón", "maton" => "matón",
    "medium" => "médium", "montanero" => "montañero", "nina" => "niña", "ninjaa" => "ninja",
    "nino" => "niño", "nobla" => "dama", "ornitologo" => "ornitólogo", "pescadoraow" => "pescadora",
    "pokemaniaco" => "Pokémaníaco", "prismaf" => "guardiana Prisma", "prismam" => "guardián Prisma",
    "ricachon" => "ricachón", "rocketa" => "recluta Rocket", "rocketElite" => "Élite Rocket",
    "rocketo" => "recluta Rocket", "tecnico" => "técnico", "dragonite mega" => "Mega-Dragonite"
  )
  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::AnilNaming.own_name(original.call, args[0])
  end
  event_name { |ev| PokeAccess::AnilNaming.event_name(ev) }
  event_category(:objects) { |ev| PokeAccess::AnilNaming.thing?(ev) }
  # A tree the Cutter fells and a rock the Pickaxe breaks, under an editor name of their own on some maps.
  name_event(:loc_cut_tree, :sprite => "arbolito", :category => :objects)
  name_event(:loc_rock_smash, :sprite => "golperoca", :category => :objects)
  name_event("Cortacésped", :map => 80, :event => 38, :sprite => "cortacesped")
  name_event("Gira-Voltorb", :map => 39, :event => 26..27, :editor => "Voltorb Flip")
  event_hidden { |ev| PokeAccess::AnilNaming.unseen?(ev) }
end
