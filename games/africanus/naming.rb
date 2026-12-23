# Africanvs' people and things by the sheet they wear, as its mappers leave jokes, codes and copied names in the editor
# ("Cuñaooooo", "h11", "Emilia" on Teuto): the historical figures by the name the game's own dialogue gives them, the
# soldiers by their trainer class, a formation by the class it is made of and the things that stand on character sheets
# by what they show. Someone on a plain sheet is said by the speaker their live line opens with.
module PokeAccess
  module AfricanusNaming
    # The sheet of the item balls on the floor and of the three starters'.
    BALL = "hgss_094"
    # The switch of the random mode, which swaps what an item ball holds (getItemRandomFromPokeball).
    RANDOM = 990
    RANDOM_BALL = /getItemRandomFromPokeball/
    # An item handed over by an item ball of this game.
    BALL_ITEM = /\bpb(?:ReceiveItem|ItemBall)\(\s*(?:PBItems::|:)([A-Z0-9_]+)/
    # The speaker a line opens with, in bold: "<b>Publio:</b> ...", a text code before it or not.
    SPEAKER = /\A\s*(?:\\[a-z]+(?:\[[^\]]*\])?\s*)*<b>\s*([^<>:]{2,30}?)\s*(?::\s*<\/b>|<\/b>\s*:)/i
    HIDDEN = /\A\?+\z/

    # The figures by their sheets, as the Spanish and the English game write them.
    FIGURES = {
      ["Publio", "Publius"] => ["escipión sin casco", "escipión2 sin casco", "escipión con escudo",
                                "escipión sin escudo", "escipión toga", "escipion campeón", "escipion campeón escudo",
                                "escipion campeón gestos liga", "escipion caballo", "escipion2 sin cascos gestos"],
      ["Publio Padre", "Publius Sr."] => ["publio cornelio padre sin casco", "publio padre caballo"],
      ["Cneo", "Cnaeus"] => ["gneo cornelio escipión pelo"],
      ["Lelio", "Laelius"] => ["lelio", "lelio caballo", "lelio gestos", "leliosurf"],
      ["Emilia", "Aemilia"] => ["emilia", "emilia gestos", "emilia boda"],
      ["Paulo", "Paulus"] => ["lucio emilio paulo"],
      ["Emilio Paulo", "Aemilius Paulus"] => ["emilio paulo"],
      ["Lucio", "Lucius"] => ["lucio"],
      ["Plauto", "Plautus"] => ["plauto", "lider esclavo"],
      ["Fabio", "Fabius"] => ["fabio"],
      ["Catón", "Cato"] => ["catón"],
      ["Cepressus", "Cepressus"] => ["centurión", "cepressus animado", "centurión preso"],
      ["Aníbal", "Hannibal"] => ["anibal", "anibalparche", "anibal viejo", "anibalparche viejo", "aníbal alpes",
                                 "aníbal parche enfadado", "aníbal parche gestos"],
      ["Pequeño Aníbal", "Little Hannibal"] => ["anibalniÑo"],
      ["Amílcar", "Hamilcar"] => ["amilcar"],
      ["Asdrúbal", "Hasdrubal"] => ["asdrúbal"],
      ["Magón", "Magon"] => ["magón"],
      ["Maharbal", "Maharbal"] => ["maharbal", "maharbal caballo"],
      ["Hanón", "Hannon"] => ["hanón", "hanón cultista"],
      ["Giscón", "Gisco"] => ["giscon", "giscon preso"],
      ["Anaid", "Anaid"] => ["anaid"],
      ["Masinisa", "Masinisa"] => ["masinisa", "masinisa a caballo", "masinisa a caballo dorado"],
      ["Sífax", "Sifax"] => ["sífax", "sífax a caballo"],
      ["Sofonisba", "Sophonisba"] => ["sofonisba"],
      ["Teuto", "Teuto"] => ["liderardiaeo"],
      ["Vulsón", "Vulson"] => ["vulson"],
      ["Voreno", "Vorenus"] => ["lucius vorenus"],
      ["Pulo", "Pullo"] => ["titus pullo"],
      ["Breno", "Brenus"] => ["breno sin casco", "breno con casco"],
      ["Camilo", "Camillus"] => ["furio camilo"],
      ["Vercingétorix", "Vercingetorix"] => ["vercingetorix"],
      ["Julio César", "Julius Caesar"] => ["césar toga", "trchar001_10"],
      ["Marco Antonio", "Marcus Antonius"] => ["marco antonio", "marco antonio normal"],
      ["Cleopatra", "Cleopatra"] => ["cleopatra", "cleopatra movimiento"],
      ["Belisario", "Belisarius"] => ["trchar000_12"],
      ["Justiniano", "Justinian"] => ["justiniano"],
      ["Alejandro", "Alexander"] => ["alejandro magno"],
      ["Máximo", "Maximus"] => ["máximo"],
      ["Damocles", "Damocles"] => ["damocles"],
      ["Viejo", "Old man"] => ["viejo damocles"],
      ["Dionisio", "Dionysius"] => ["dionisio i"],
      ["Arquímedes", "Archimedes"] => ["arquimedes"],
      ["Marcelo", "Marcellus"] => ["marcelo"],
      ["Ascanio", "Ascanio"] => ["ascanio"],
      ["Creúsa", "Creusa"] => ["creúsa"],
      ["Casandra", "Casandra"] => ["casandra"],
      ["Príamo", "Priamus"] => ["príamo"],
      ["Rómulo", "Romulus"] => ["rómulo"],
      ["Remo", "Remo"] => ["remo"],
      ["Hércules", "Hercules"] => ["hercules", "hercules onda"],
      ["Júpiter", "Jupiter"] => ["júpiter", "jupiter animado"],
      ["Mercurio", "Mercury"] => ["mercurio"],
      ["Neptuno", "Neptune"] => ["neptuno"],
      ["Plutón", "Pluto"] => ["plutón"],
      ["Baco", "Bacchus"] => ["baco"],
      ["Juno", "Juno"] => ["juno"],
      ["Ceres", "Ceres"] => ["ceres"],
      ["Minerva", "Minerva"] => ["minerva"],
      ["Bezier", "Bezier"] => ["bezier", "beziersilla"],
      ["Ezio", "Ezio"] => ["ezio salta"],
      ["Grogu", "Grogu"] => ["grogu in cradle dp"],
      ["Mandaloriano", "Mandalorian"] => ["mandalorian ow"],
      ["Indy", "Indy"] => ["indy"],
      ["Zeus", "Zeus"] => ["zeus"],
      ["Olympeus", "Olympeus"] => ["olympeus atrapado"],
      ["Duelo de espadas de luz", "Lightsaber duel"] => ["obi wan vs anakin gen iv"]
    }

    # The people whose sheet shows what they are, as each game writes it, unless their own line names them.
    ROLES = {
      ["Pregonero", "Announcer"] => ["pregonero"],
      ["Sacerdote", "Priest"] => ["sacerdote panteón"],
      ["Princesa Ibera", "Iberian Princess"] => ["princesa ibera"],
      ["Senador", "Senator"] => ["senador", "senadorcartago"],
      ["Emperador", "Emperor"] => ["emperador occidental"],
      ["Esclavo", "Slave"] => ["esclavo", "esclavo animado", "esclavo plauto"],
      ["Troyano", "Trojan"] => ["troyano verde", "troyano azul", "habitante troyano"],
      ["Egipcio", "Egyptian"] => ["egipcio"],
      ["Egipcia", "Egyptian"] => ["egipcia"],
      ["Hondero", "Slinger"] => ["hondero", "hondero animado"],
      ["Herrero", "Blacksmith"] => ["herrero"],
      ["Catafracto", "Catafractus"] => ["equites imperiales"],
      ["Científico", "Scientist"] => ["c100tifiko"],
      ["Burro con cántaros", "Donkey with jars"] => ["burro con los cántaros"],
      ["Paloma mensajera", "Messenger pigeon"] => ["paloma mensajera"],
      ["Héroe griego", "Greek hero"] => ["heroe griego"],
      ["Soldado", "Soldier"] => ["impostor"],
      ["Encapuchado", "Hooded person"] => ["tipo de incognito"],
      ["Ermitaño", "Hermit"] => ["eric"],
      ["Historiador", "Historian"] => ["david"],
      ["Matrona", "Matron"] => ["matrona"]
    }

    # The soldiers and other fighters by the trainer class they fight as.
    CLASSES = {
      :HASTATI => ["hastati escudo rojo", "hastati escudo amarillo", "hastati sin escudo", "hastati animado",
                   "hastati testudo amarillo"],
      :PRINCIPES => ["princeps escudo rojo", "princeps escudo amarillo", "princeps sin escudo"],
      :TRIARII => ["triariicresta", "triariisincresta"],
      :VELITES => ["velites"],
      :MARIANO => ["legionario mariano", "legionario mariano escudo"],
      :ROMANO => ["romanos orientales"],
      :CENTURIONE => ["caenturio", "centurión con estandarte"],
      :CARTAGINES => ["cartaginés 1 lanza", "cartaginés 1 sin lanza"],
      :INFANTERIA => ["cartaginés pesado", "cartaginés pesado negro"],
      :LEGIOBLANCA => ["legionario sagrado", "legionario sagradocresta", "legionario sagradocrestanegro",
                       "legionario sagrado escudo"],
      :GUARDIA => ["guardia de aníbal"],
      :MASESILO => ["númida", "númida sin caballo"],
      :MASILIO => ["númida masilio"],
      :IBERO => ["íbero con escudo", "íbero sin escudo"],
      :LUCHADOR => ["luchador"],
      :GALO => ["galo"],
      :SUPERGALO => ["lider galo"],
      :DANAO => ["danáo"],
      :GRIEGO => ["hoplita lanza", "hoplita"],
      :PIRATA => ["ardiaeo"],
      :EGIPCIO => ["soldado egipcio"],
      :PANDEANO => ["pandeano"],
      :GLADIADOR => ["gladiador"],
      :CULTISTA => ["cultistaow"],
      :ADEPTO => ["adepto"],
      :ESCLAVISTA => ["esclavista"],
      :ESPIA => ["espía", "espía romano"],
      :JEFE => ["jefe"],
      :ALMAPENA => ["alma en pena"]
    }

    # The formations, drawn as a block of soldiers on one sheet, by the class of those in them.
    UNITS = {
      :HASTATI => ["manípulo"], :PRINCIPES => ["manípulo principes"], :TRIARII => ["manípulo triarii"],
      :LEGIOBLANCA => ["manípulo legio"], :CARTAGINES => ["manípulo cartago"], :GALO => ["manípulo galos"],
      :IBERO => ["manípulo íbero"], :MASILIO => ["manípulo masilio"], :MASESILO => ["manípulo masesilo"],
      :MARIANO => ["manípuloaugusto"], :GRIEGO => ["hoplita lanza falange grande"]
    }

    # The Pokemon drawn on a sheet named otherwise.
    POKEMON = { :TAUROS => ["torito"], :SNORLAX => ["snorlax dormido"], :MUDSDALE => ["perdido"] }

    # People the game gives no name nor class, by i18n key.
    PEOPLE = {
      :af_n_marine => ["hastati marinero", "hastatisurf"],
      :af_n_rider => ["equites", "manípulo equites"],
      :af_n_punic_rider => ["equites cartago"],
      :af_n_roman_hoplite => ["hoplita romano", "hoplita romano carga"],
      :af_n_charioteer => ["corredor", "corredoraug"],
      :af_n_bather => ["terma"],
      :af_n_litter => ["camilla"],
      :af_n_ram => ["ariete"],
      :af_actor => ["actor socias", "actor alcmena", "actor jupiter"],
      :loc_person => ["muñecio"]
    }

    # The things that stand on a character's sheet, by i18n key; filed as objects.
    THINGS = {
      :af_n_fire => ["luz", "pira cepressus", "cositos_de_fuego"],
      :af_n_bonfire => ["fogata"],
      :af_n_dust => ["salvajes cuevas"],
      :af_n_lightning => ["thunder", "trueno"],
      :af_n_cannon => ["octillery cañón"],
      :af_n_shot => ["bola de cañon", "bola de energía"],
      :af_n_mill => ["molino aspas"],
      :af_n_whirlpool => ["remolino"],
      :af_n_sparkle => ["lucecita"],
      :af_n_mask => ["mascara"],
      :af_n_table => ["mesa"],
      :af_n_scales => ["balanzas"],
      :af_n_cart => ["carro"],
      :af_n_tribute => ["tributo"],
      :af_n_ruins => ["menipipol"],
      :af_n_mosaic => ["mosaico"],
      :af_n_altar => ["altar entrada"],
      :af_n_fountain => ["fuente"],
      :af_n_board => ["placa"],
      :af_n_house => ["casa prota"],
      :af_n_swimmer => ["nadito", "nadadito"],
      :af_n_hercules => ["hercules estatua"],
      :af_n_shadow => ["olympeusnegro"],
      :af_n_gate => ["gate"],
      :loc_berry_plant => ["berrytreechestoberry"],
      :loc_chest => ["cofre"],
      :af_conductor => ["protacasco"],
      :loc_object => ["abuelo"]
    }

    # Editor names that say someone the game names otherwise: the three recruits of the camp (maps 187, 190 and 191),
    # Flacón, typed with the capitals reversed, what the chest's sheet shows facing other ways, and the stock labels of
    # the day care.
    EDITOR_NAMES = {
      "eco" => ["Ecolio", "Ecolius"], "hevy" => ["Hevio", "Hevio"], "fives" => ["Quinto", "Fifth"],
      "cincos" => ["Quinto", "Fifth"], "flacÓn" => ["Flacón", "Flacón"],
      "damoclessilla" => ["Trono dorado", "Golden throne"], "espada" => ["Espada", "Sword"],
      "madre" => ["Señora", "Madam"],
      "day care lady" => ["Cuidadora de la guardería", "Day Care Lady"],
      "day care man" => ["Cuidador de la guardería", "Day Care Man"]
    }
    # The sheets the player's double wears in a scene with the editor's names for it, none on the player's own sheet.
    DOUBLES = [[/\Atrchar00[01]_\d\z/i, /\A(?:prota\d?|EV\d+)\z/i],
               [/\A(?:petreos|protacasco)\z/i, /\A(?:prota(?:gonista)?|petreo)\z/i]]

    # The speakers with no sheet of their own, as the English game writes them.
    SPEAKERS = {
      "Rey" => "King", "Viejo" => "Old man", "Soldado" => "Soldier", "Granjero" => "Farmer", "Señora" => "Madam",
      "Borracho" => "Drunkard", "Leñador" => "Lumberjack", "Guardia" => "Guard",
      "Espía" => "Spy", "Galo" => "Gaul", "Cartaginés" => "Carthaginian", "Cultista" => "Cultist",
      "Luchador" => "Fighter", "Jefe" => "Boss", "Anquises" => "Anchises",
      "Anfitrión" => "Amphitryon"
    }

    # Editor names that say no one's name on any sheet: codes of up to three letters and a number, coordinates, notes
    # of a cutscene.
    LABELS = /\A(?:[a-z]{0,3}[\s._-]*\d+(?:\.\d+)?|[a-z]|ux|[a-z][+-]\d.*|otro|dani|ball|poke\s?publio|pokes?\s?publio|
               gneo\d?|hastati\d|cultista|chuck\snorris|pokesasdrubal|pokeanibal|block|blox|(?:pum\s?)+\d*|
               jab\d*|pegame\d*|golpea|cart\d*|sergio)\z/ix

    @keys = {}

    # A sheet as the tables hold it: its file name in small letters, less its folder, a copy mark and, unless a table
    # has it whole, its number.
    def self.sheet_key(sheet)
      name = sheet.to_s
      return @keys[name] if @keys.key?(name)
      key = PokeAccess::Util.utf8(name).sub(/\A.*\//, "").tr("A-Z", "a-z").sub(/ - copia\z/, "").
            gsub(/\s{2,}/, " ").strip
      key = key.sub(/\s*\d+\z/, "") unless key == BALL || sheets.key?(key)
      @keys[name] = key
    end

    # Every sheet of the tables: sheet => [kind, what names it].
    def self.sheets
      return @sheets if @sheets
      tables = [[:figure, FIGURES], [:role, ROLES], [:klass, CLASSES], [:unit, UNITS], [:pokemon, POKEMON],
                [:key, PEOPLE], [:thing, THINGS]]
      @sheets = tables.inject({}) do |all, (kind, table)|
        table.each { |label, names| names.each { |name| all[name] = [kind, label] } }
        all
      end
    end

    # A [Spanish, English] pair as the running game writes it.
    def self.written(pair)
      PokeAccess::GameLang.pick({ :es => pair[0], :en => pair[1] }, :es)
    end

    # What a sheet of the tables shows, or nil for another one.
    def self.sheet_label(sheet)
      kind, label = sheets[sheet_key(sheet)]
      case kind
      when :figure, :role then written(label)
      when :klass then PokeAccess::Locator.trainer_class_name(label.to_s)
      when :unit then unit_label(label)
      when :pokemon then species_label(label)
      when :key, :thing then PokeAccess::I18n.t(label)
      end
    end

    # A species by its constant, as the game names it, or nil.
    def self.species_label(type)
      id = PokeAccess::Locator.species_key(type.to_s)
      id ? PokeAccess::Data.species_name(id) : nil
    end

    # A formation by the class of its soldiers.
    def self.unit_label(type)
      name = PokeAccess::Locator.trainer_class_name(type.to_s)
      name ? PokeAccess::I18n.t(:af_n_unit, :kind => name) : nil
    end

    # The speaker the live page's first line opens with in bold, "???" included, or nil.
    def self.speaker(ev)
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array)
      first = list.find { |c| (c.code rescue 0) == 101 }
      return nil unless first
      PokeAccess::Util.utf8((first.parameters[0] rescue "").to_s) =~ SPEAKER ? $1.strip : nil
    end

    # A speaker's name as the running game writes it: a figure's or a role's pair, one of SPEAKERS, else the name itself.
    def self.speaker_label(name)
      pair = [FIGURES, ROLES].map { |table| table.keys.find { |es, _en| es == name } }.compact[0]
      written(pair || [name, SPEAKERS[name] || name])
    end

    # True for the name of a figure, who opens many a scene that is someone else's event.
    def self.figure?(name); FIGURES.keys.any? { |es, _en| es == name }; end

    # An event's editor name in small letters, less a copy number.
    def self.editor_key(ev)
      loc = PokeAccess::Locator
      PokeAccess::Util.utf8(loc.unnumbered(loc.own_name(ev))).tr("A-Z", "a-z")
    end

    # Someone's name on a sheet that says who or what it is: a stranger's while their line hides the name, a figure's by
    # the sheet, and anyone else's by who speaks, a shop's or what the sheet shows.
    def self.shown_name(ev, sheet, kind)
      return PokeAccess::Locator.stranger_name(sheet) if speaker(ev) =~ HIDDEN
      return sheet_label(sheet) unless [:role, :klass, :key].include?(kind)
      own_speaker(ev, sheets[sheet_key(sheet)][1] == :af_actor) ||
        (PokeAccess::Locator.shop_event?(ev) ? PokeAccess::I18n.t(:loc_shopkeeper) : sheet_label(sheet))
    end

    # The speaker of an event's live line as the name of who stands there, or nil: not the player, nor a figure unless
    # the editor calls the event so or any is asked (an actor's role).
    def self.own_speaker(ev, any = false)
      said = speaker(ev)
      return nil if said.nil? || said =~ HIDDEN || PokeAccess::Locator.player_named?(said)
      return nil if figure?(said) && !any && editor_key(ev) != said.tr("A-Z", "a-z")
      speaker_label(said)
    end

    # The player's own double in a scene, by the player's name; nil for anyone else.
    def self.double_name(ev)
      own = PokeAccess::Locator.own_name(ev)
      return nil unless DOUBLES.any? { |sheet, names| ev.character_name.to_s =~ sheet && own =~ names }
      name = (PokeAccess::Engine.player.name rescue nil).to_s
      name.empty? ? nil : name
    end

    # What an item ball holds, unless the random mode swaps it: said as an object, by its item where the player has
    # items named; one that gives no item is a Poke Ball.
    def self.ball_name(ev)
      calls = PokeAccess::Locator.script_calls(PokeAccess.ivar(ev, :@list) || [])
      item = calls.map { |s| s =~ BALL_ITEM ? $1 : nil }.compact[0]
      return PokeAccess::Data.item_id(:POKEBALL)[1] || PokeAccess::I18n.t(:loc_object) unless item
      random = $game_switches[RANDOM] && calls.any? { |s| s =~ RANDOM_BALL }
      name = !random && PokeAccess::Config.name_items ? PokeAccess::Data.item_id(item)[1] : nil
      name ? PokeAccess::I18n.t(:loc_object_named, :name => name) : PokeAccess::I18n.t(:loc_object)
    end

    # The name of an event the tables or its own line name; nil leaves it to core: a puzzle's piece, a trainer or watcher
    # named for its sight, a door and everyone else.
    def self.event_name(ev)
      loc = PokeAccess::Locator
      sheet = ev.character_name.to_s
      return nil if sheet.empty? || PokeAccess::Puzzles.piece_name(ev)
      return ball_name(ev) if sheet_key(sheet) == BALL
      return nil if loc.trainer_named?(loc.own_name(ev))
      return nil if loc.transfer_event?(ev) && !loc.transfer_person?(ev)
      known = EDITOR_NAMES[editor_key(ev)]
      kind = (sheets[sheet_key(sheet)] || [])[0]
      double_name(ev) || (known ? written(known) : nil) ||
        (kind ? shown_name(ev, sheet, kind) : plain_name(ev, sheet))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The name of someone on no sheet of the tables: the species a numbered sheet draws ("550r" too), and where the
    # editor gives none the speaker of the live line; a person where a figure opens it and in Carthage, whose people's
    # sheets are named for the city.
    def self.plain_name(ev, sheet)
      loc = PokeAccess::Locator
      return loc.sprite_species(sheet[/\A\d+/]) if sheet =~ /\A\d{3}/
      return nil unless loc.placeholder_name?(loc.own_name(ev))
      own_speaker(ev) ||
        (figure?(speaker(ev)) || sheet =~ /\Ahgsscartago/i ? PokeAccess::I18n.t(:loc_person) : nil)
    end

    # True for a sheet that shows a thing, an item ball or a Pokemon, whose sheets are numbered ("831s" too).
    def self.thing?(ev)
      key = sheet_key(ev.character_name)
      key == BALL || key =~ /\A\d{3}/ || [:thing, :pokemon].include?((sheets[key] || [])[0])
    end
  end
end

PokeAccess::Game.define("africanus") do
  override("PokeAccess::Locator", :placeholder_name?) do |_mod, original, args|
    args[0].to_s.strip =~ PokeAccess::AfricanusNaming::LABELS ? true : original.call
  end
  override("PokeAccess::Locator", :sprite_trainer_class) do |_mod, original, args|
    PokeAccess::AfricanusNaming.sheet_label(args[0]) || original.call
  end
  name_event(lambda { |_ev| PokeAccess::AfricanusNaming.speaker_label("Emilio Paulo") },
             :sprite => "SENADOR3", :editor => "Lucio")
  # Varrón, the consul beside Emilio at Cannae, on a senator's sheet.
  name_event(lambda { |_ev| PokeAccess::AfricanusNaming.written(["Varrón", "Varro"]) }, :map => 88, :event => 50)
  # Emilio among the Carthaginians at Cannae, on Publio's sheet, Cepressus on a centurion's at Saguntum, and the man of
  # the Acropolis who gives his name in Latin.
  name_event(lambda { |_ev| PokeAccess::AfricanusNaming.speaker_label("Emilio Paulo") },
             :map => 102, :event => 139, :when => lambda { |ev| !ev.character_name.to_s.empty? })
  name_event("Cepressus", :map => 33, :event => 31)
  name_event("Lvcivs", :map => 163, :event => 10)
  # The jars of ashes around the coffins and the chest on the banquet table, drawn by their maps' own tiles.
  name_event(:af_n_urn, :map => 87, :event => 4..20)
  name_event(:af_n_urn, :map => 87, :event => 28..29)
  name_event(:loc_chest, :map => 63, :event => 20..21)
  # The battle tower's ways out, shut until its last fighter is beaten: the top's ladder and the door's mat.
  [[8, 165], [29..30, 91]].each do |events, map|
    name_event(lambda { |_ev| PokeAccess::I18n.t(:af_exit_shut, :map => PokeAccess::Locator.map_name(map)) },
               :map => 280, :event => events, :when => lambda { |ev| !PokeAccess::Locator.transfer_event?(ev) })
  end
  event_name { |ev| PokeAccess::AfricanusNaming.event_name(ev) }
  event_category(:objects) { |ev| PokeAccess::AfricanusNaming.thing?(ev) }
end
