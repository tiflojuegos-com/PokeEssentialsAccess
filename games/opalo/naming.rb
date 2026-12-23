# Opalo's names for the locator. Its mappers name an event after its sheet, shortened and numbered ("m1", "galaFinal2",
# "paci44"), copy names onto others ("sarya" on Gala) or leave Essentials' English labels ("Trader - Basic", "Move
# Deleter" on the assistant who changes nicknames), while each sheet is one character or one kind of person: who stands
# there is said by the sheet, and the editor's name counts only where the core reads what the event does by it.
# Water ripples, dust clouds, lights, fire, blood and the like stand on person sheets, and are filed as objects. In the
# tables a string is a name or a class as the game writes it, and any other label is the mod's own word, by text key.
module PokeAccess
  module OpaloNaming
    # Editor names the core reads what an event is by: none (EV###), a trainer's sight, the lens.
    KEPT = /\A(?:EV\d+|Trainer|#EOT)/i

    # The label of a name in the state its sheet draws, the text key taking the name.
    def self.named(key, name); [key, { :name => name }]; end

    # The label of two characters on one sheet.
    def self.both(first, second); [:list_and, { :rest => first, :last => second }]; end

    # The label of a member of one of the game's clans.
    def self.clan(name); [:op_clan_member, { :clan => name }]; end

    # Things drawn on the map under an event with no sprite, by its editor name: the casino's machines and the monoliths
    # of the Isla Eo.
    PLACES = [[/\ASlot Machine/, :anil_slot_machine], [/\AVoltorb Flip/, "Gira-Voltorb"],
              [/\Amonolito/, :arm_n_monolith]]

    # Sheets that show one character, by the name the game's dialogue gives them.
    CHARACTERS = {
      "acacia" => "Acacia", "acacia2" => [:op_trapped, { :name => "Acacia", :mon => "Tangela" }], "adian" => "Adian",
      "adiangestos" => "Adian", "adianflashback" => "Adian", "adianfinal" => "Adian", "amaranta" => "Amaranta",
      "amarantavuelo" => "Amaranta", "apolow" => "Apolo", "apolovillano" => "Apolo",
      "apolonino" => named(:op_as_child, "Apolo"), "apoloherido" => named(:op_hurt, "Apolo"),
      "apoloarrodillado" => named(:op_kneeling, "Apolo"), "apoloagua" => "Apolo", "apolopechamen" => "Apolo",
      "astrem" => "Astrem", "astremencerrado" => named(:op_locked_up, "Astrem"), "megaastrem" => "Mega-Astrem",
      "atenea" => "Atenea", "bermellon" => "Bermellón", "bermellonagua" => "Bermellón", "bielaow" => "Biel",
      "brezo" => "Brezo", "brezoderringer" => both("Brezo", "Derringer"), "brujaza" => "Bruja Suprema",
      "carabina" => "Carabina", "cayena" => "Cayena", "cefireonadian" => "Cefireon", "coltow" => "Colt",
      "curcu" => "Curcu", "dalio" => "Dalio", "derringer" => "Derringer", "derringerpreso" => "Derringer",
      "ebanow" => "Ébano", "ebanopechamen" => "Ébano", "ebanodiploma" => "Ébano",
      "ebanoapolo" => both("Ébano", "Apolo"), "eric" => "EricLostie", "gala" => "Gala", "galaow" => "Gala",
      "galaowsantana" => "Gala", "galaarresto" => "Gala", "galapers" => "Gala", "galaplaya" => "Gala",
      "galasentada" => "Gala", "galavinculo" => "Gala", "gamid" => "Gamid", "genista" => "Genista",
      "giovanni" => "Giovanni", "granespirituow" => "Gran Espíritu", "ixia" => "Ixía", "ixiagestos" => "Ixía",
      "ixiahoguera" => "Ixía", "ixiacolinas" => "Ixía", "tronquitos" => "Ixía",
      "ixiamegaastrem" => both("Ixía", "Mega-Astrem"), "jara" => "Jara", "jengi" => "Jengi", "lantro" => "Lantro",
      "lea" => "Lea", "madre" => "Mamá", "madre0final" => "Mamá", "madre1final" => "Mamá", "madre2final" => "Mamá",
      "madresincara" => named(:op_faceless, "Mamá"), "madre1sincara" => named(:op_faceless, "Mamá"),
      "madre2sincara" => named(:op_faceless, "Mamá"), "madremund" => "madre de Mundánez", "maple" => "Maple",
      "maybelle" => "Maybelle", "mich" => "Morgan", "mimi" => "Mimi", "mosh" => "Mosh", "mundanez" => "Mundánez",
      "mundanezbaston" => "Mundánez", "noe" => "Noé", "padreow" => "Papá", "padre1ow" => "Papá", "padre2ow" => "Papá",
      "padreapolo" => "padre de Apolo", "padregala" => "Padre de Gala", "papaloto" => "Papa Loto", "peonia" => "Peonía",
      "peyote" => "Peyote", "platero" => "Platero", "presidente" => "Presidente Mustang", "prodigio" => "Don Prodigio",
      "remington" => "Remington", "rojo" => "Rojo", "romero" => "Romero", "rose" => "Rose", "silene" => "Silene",
      "talia" => "Talia", "unktena" => "Unktena", "unkuniv" => "Unktena", "veraow" => "Vera", "verasilla" => "Vera",
      "verbena" => "Verbena", "winchester" => "Winchester", "winona" => "Winona", "zalea" => "Zalea",
      "sentaditos3" => "Gala"
    }
    # Sheets that show a silhouette or a reflection, said as one and not by whose it is.
    SHADES = {
      "astremsilueta" => :if_ka_silhouette, "ariadossilueta" => :if_ka_silhouette,
      "spinaraksilueta" => :if_ka_silhouette, "granespiritu" => :if_ka_silhouette,
      "granespirituow2" => :if_ka_silhouette, "sombra" => :if_ka_silhouette, "winchester3" => :if_ka_silhouette,
      "zaleasilueta" => :if_ka_silhouette, "astremref" => :op_reflection, "astremsiluetaref" => :op_reflection,
      "galaref" => :op_reflection, "granespirituref" => :op_reflection
    }

    # Sheets that draw someone else in each frame, by the direction and pattern the page draws.
    FRAMES = {
      "gestos" => { [2, 0] => "Apolo", [2, 1] => "Mundánez", [2, 2] => "Ébano", [2, 3] => "Gala", [4, 0] => "Mundánez",
                    [4, 3] => "Gala" },
      "caidos" => { [2, 0] => named(:op_down, "Mundánez"), [2, 1] => named(:op_down, "Vera"),
                    [2, 2] => named(:op_down, "Apolo"), [4, 0] => named(:op_down, "sheriff"),
                    [4, 1] => named(:op_down, "recluta Volcanic"), [4, 2] => named(:op_down, "Apolo"),
                    [6, 0] => named(:op_down, "madre de Mundánez") },
      "sentaditos" => { [2, 0] => "Gala", [4, 3] => "Gala", [6, 0] => "Gala", [6, 1] => "Adian", [8, 0] => "Amaranta" }
    }

    # Sheets of things, by the word for each.
    THINGS = {
      "corrientes" => :op_ripples, "nubehumo" => :zn_dust, "luz" => :zn_light, "humo" => :zn_smoke, "fuego" => :zn_fire,
      "hoguera" => :zn_campfire, "hogueramagica" => :op_purple_campfire, "vela" => :z_spa_candle,
      "sangre" => :afd_center_blood, "agujero" => :op_hole, "rocagujero" => :sevii_altering_hole_filled,
      "rocafuerza" => :op_hole_rock, "rocaescombro" => :op_rubble, "espora" => :op_purple_glint,
      "nubeven" => :op_purple_cloud, "fragmento" => :op_fragment, "fragmentos" => :deso_visinite_fragments,
      "grietas" => :op_g5_cracks, "fuente" => :zn_fountain, "maleta" => :zn_suitcase, "maletadelibird" => :zn_suitcase,
      "vagon" => :royal_mine_cart, "vias" => :op_rails, "sombrita" => :anil_shadow, "sombruela" => :anil_shadow,
      "colgados" => :op_hanged, "ideapersonajes" => :op_thought_person, "mensajeespiritu" => :op_planet,
      "portal" => :zn_portal, "cajas" => :rea_ev_box, "cajasebano" => :op_container, "flecha" => :op_red_arrow,
      "dinamita" => :op_dynamite, "capullos" => :op_cocoon, "hidrobomba" => :arm_n_water, "tomahawk" => :op_tomahawk,
      "telescopio" => :ifo_telescope, "objetitos" => :if_ka_flowers, "puertas" => :rea_ev_door,
      "puerta_centropokemon" => :rea_ev_door, "huevoastrem" => :rea_ev_egg, "resplandorespiritu" => :ura_n_glow,
      "joyaespiritual" => :op_jewel, "avatarespiritu" => :op_green_orb, "furgon" => :op_van, "copa" => :op_cup,
      "aguasmagicas" => :arm_n_well, "nevera" => :rea_ev_fridge, "microondas" => :deso_rotom_microwave,
      "ventilador" => :arm_n_fan, "lavadora" => :deso_rotom_washer, "cortacesped" => :deso_rotom_mower,
      "palancas" => :loc_lever, "palancataller" => :loc_lever, "carrocamreupt" => [:op_cart, { :mon => "Camerupt" }]
    }

    # Everyone else, by the kind of person or Pokemon their sheet draws, for when no line of theirs names them.
    PEOPLE = {
      "alguacilcaballo" => named(:op_mounted, "alguacil"), "alma" => "alma en pena", "amishanciano" => "Leopold",
      "ancianoermitano" => "Ermitaño", "abrazos" => :op_hugging, "artificiero" => "artificiero Gatling",
      "babyyoda" => :op_green_creature, "bernardo" => "Director", "buscaoro" => "buscafortuna",
      "camara" => :op_cameraman, "capitan" => "capitán", "capitanito" => "capitán", "chaman" => "chamán",
      "char" => "Charjabug", "ciclisto" => :if_ka_cyclist, "cientifica" => "científica", "cientifico" => "científico",
      "cogiendomundanez" => named(:op_miners_holding, "Mundánez"), "croupier" => :op_croupier,
      "esclava" => "esclava mental", "esclavo" => "esclavo mental", "espectro" => :zn_spectre, "espiritu" => :op_spirit,
      "evarista" => "nativa", "fotografa" => "fotógrafa", "gatling" => "recluta Gatling",
      "gatlinga" => "recluta Gatling", "gordo" => :op_big_man, "grupomilitares" => :op_soldiers, "guia" => :op_guide,
      "heisen" => :op_man_black_hat, "hombrecroma" => :op_man_green_suit, "hombrenegro" => "hombre de negro",
      "hypnodormido" => named(:op_asleep, "Hypno"), "hombre1n" => :zn_man, "hombre2n" => :zn_man,
      "mujer1n" => :zn_woman, "mujer2n" => :zn_woman, "anciana1n" => :zn_old_woman, "it" => :op_red_eyes,
      "ixiaancestra" => :op_woman_black_hair, "johnny" => :op_man_hat, "joy" => "enfermera", "lalaland" => :op_dancers,
      "lenador" => "leñador", "lucrecia" => "nativa", "mandaloriano" => :op_man_armor, "maton" => "forajido",
      "matón" => "forajido", "medium" => :op_medium, "mediuma" => :op_medium, "militara" => "militar",
      "militara2caballo" => named(:op_mounted, "militar"), "militar2caballo" => named(:op_mounted, "militar"),
      "musicofinal" => :if_ka_musician, "nativacaballo" => named(:op_mounted, "nativa"),
      "nativaalada" => :op_native_winged_f, "nativoalado" => :op_native_winged_m, "nativoanciano" => :op_native_old,
      "nativoancianoalado" => :op_native_old_winged, "nativonino" => :op_native_boy,
      "nativosentado" => :op_native_sitting, "natusinvida" => named(:op_lifeless, "Natu"), "negritos" => :op_slaves,
      "nina" => :zn_girl, "ninan" => :zn_girl, "ninamalvada" => "niña escalofriante", "nino" => :zn_boy,
      "ninon" => :zn_boy, "ninomalvado" => "niño escalofriante", "nobla" => :op_noblewoman,
      "pacificadorcaido" => named(:op_down, "pacificador"), "persiankanto" => named(:op_kanto, "Persian"),
      "pescadoraow" => "pescadora", "pija" => :op_rich_f, "pikachutom" => "Pikachu", "playera" => :op_bather_f,
      "playero" => :op_bather_m, "policia" => "policía", "presopico" => "preso", "psyduckanciano" => "Psyduck anciano",
      "ranger" => "vaquero", "rangera" => "vaquera", "rastas" => :op_man_dreadlocks,
      "reptador" => clan("Clan Reptador"), "reptadora" => clan("Clan Reptador"), "reptadorspa" => clan("Clan Reptador"),
      "reptadoraspa" => clan("Clan Reptador"), "ricachon" => :op_rich_m, "sacerdota" => "sacerdotisa siseante",
      "sacerdote" => "sacerdote siseante", "sentaditos" => :op_sitting_woman,
      "sheriffcaballo" => named(:op_mounted, "sheriff"), "siseanta" => clan("Clan Siseante"),
      "siseante" => clan("Clan Siseante"),
      "siseantecaido" => lambda { named(:op_down, PokeAccess::Puzzles.label_of(clan("Clan Siseante"))) },
      "smearglecito" => "Smeargle", "snorlaxdurmiente" => named(:op_asleep, "Snorlax"), "tahur" => "tahúr",
      "tecnico" => :op_technician, "terratenientepiedra" => :op_landowner_statue, "trotador" => clan("Clan Trotador"),
      "trotadora" => clan("Clan Trotador"), "volcanic" => "recluta Volcanic", "wailordalbino" => "Wailord",
      "mewtwo" => "Mewtwo", "lucario" => "Lucario", "sombra" => :if_ka_silhouette
    }

    # The sheet's file name without folder or case, whole or less its copy number, as the tables key it.
    def self.keys(ev)
      whole = PokeAccess::Util.utf8(ev.character_name.to_s).sub(/\A.*\//, "").downcase
      [whole, whole.sub(/\d+\z/, "")]
    end

    # What a table gives for the event's sheet, the whole name first.
    def self.of(table, ev)
      whole, bare = keys(ev)
      table[whole] || table[bare]
    end

    # The character an event shows, by its frame where its sheet draws several; nil, for core to say, for a sheet of no
    # one in particular and where the live page has them speak as "???", the name the game keeps back.
    def self.character(ev)
      whole, bare = keys(ev)
      frames = FRAMES[whole]
      name = frames ? frames[frame(ev)] : (SHADES[whole] || CHARACTERS[whole] || CHARACTERS[bare])
      name.nil? || PokeAccess::Locator.stranger?(ev, whole) ? nil : PokeAccess::Puzzles.label_of(name)
    end

    # The direction and pattern the event's page or its last graphic change drew it with.
    def self.frame(ev)
      [PokeAccess.ivar(ev, :@original_direction) || ev.direction, PokeAccess.ivar(ev, :@original_pattern).to_i]
    end

    # The name for an event that leads nowhere, fights by no sight and no puzzle names: a character, or a thing of PLACES.
    def self.event_name(ev)
      loc = PokeAccess::Locator
      return nil if PokeAccess::Puzzles.piece_name(ev) || loc.trainer_named?(loc.own_name(ev))
      if ev.character_name.to_s.empty?
        place = PLACES.find { |re, _word| ev.name.to_s =~ re }
        return place ? PokeAccess::Puzzles.label_of(place[1]) : nil
      end
      loc.transfer_event?(ev) ? nil : character(ev)
    end

    # The maps of the Pokemon Centres, whose nurse heals the team across a counter: an unseen event in front of her.
    CENTRES = [10, 16, 26, 29, 42, 57, 76, 95, 120, 124, 134, 135, 141, 148, 185, 210, 256, 257, 258, 267, 313, 318, 329,
               375, 392]

    # Whether an event is the counter of a Pokemon Centre the nurse heals across.
    def self.nurse_counter?(ev)
      loc = PokeAccess::Locator
      return false unless CENTRES.include?($game_map.map_id) && ev.character_name.to_s.empty?
      list = PokeAccess.ivar(ev, :@list)
      list.is_a?(Array) && loc.script_calls(list).any? { |s| s =~ loc::CENTER_CALL_RE }
    end

    # The editor's name where the core reads what the event is by it, else none.
    def self.own_name(name); name =~ KEPT ? name : ""; end

    # True for the sheet of a thing.
    def self.thing?(ev); of(THINGS, ev) ? true : false; end

    # The two halves, by map, of the poster that hides the way down to the Túnel Secreto.
    POSTERS = { 114 => [82, 83] }

    # True for that poster while the puzzle assist is off: what lies behind it shows only as the player looks.
    def self.poster?(ev)
      (POSTERS[$game_map.map_id] || []).include?(ev.id) && !PokeAccess::Puzzles.assist?
    end
  end
end

PokeAccess::Game.define("opalo") do
  sheet_names(PokeAccess::OpaloNaming::THINGS)
  sheet_names(PokeAccess::OpaloNaming::PEOPLE)
  # The labels of the two tables that carry a name of the game's (named, clan), as said.
  override("PokeAccess::Locator", :sheet_words) do |_mod, original, _args|
    words = original.call
    words && PokeAccess::Puzzles.label_of(words)
  end
  override("PokeAccess::Locator", :own_name) { |_mod, original, _args| PokeAccess::OpaloNaming.own_name(original.call) }
  event_name { |ev| PokeAccess::OpaloNaming.event_name(ev) }
  event_category(:objects) { |ev| PokeAccess::OpaloNaming.thing?(ev) }

  # The poster is named as what it shows, once, and is no way out until the assist says so.
  override("PokeAccess::Locator", :transfer_event?) do |_mod, original, args|
    PokeAccess::OpaloNaming.poster?(args[0]) ? false : original.call
  end
  event_name { |ev| PokeAccess::OpaloNaming.poster?(ev) ? PokeAccess::I18n.t(:royal_n_poster) : nil }
  event_hidden { |ev| PokeAccess::OpaloNaming.poster?(ev) && ev.id == 83 }

  event_name { |ev| PokeAccess::OpaloNaming.nurse_counter?(ev) ? PokeAccess::I18n.t(:loc_healing_attendant) : nil }

  # Things and people of the Base Gatling the map draws under an unseen event that talks: the safe, the lift while it is
  # out of order and Mundánez behind the bars, whose figure (event 21, once he shows himself) is no one to talk to.
  name_event(:op_safe, :map => 164, :event => 23)
  name_event(:arm_n_lift, :map => 164, :event => [25, 26], :when => lambda { $game_variables[116].to_i < 2 })
  name_event("Mundánez", :map => 164, :event => 22)
  event_hidden { |ev| $game_map.map_id == 164 && ev.id == 21 }

  # The Prisión Calígine's head of security, whom the game names, on the sheet of every other sheriff.
  [[114, [19, 34, 61]], [115, [23, 33, 60]], [118, 60]].each do |map, events|
    name_event("Cliff", :map => map, :event => events, :sprite => "sheriff")
  end
end
