# Perseida's events by what a sighted player sees. Its mappers left shorthand on them ("Cave Mon", "NPC1 Der", "Fom"), the
# Pokemon inside a disguise ("Gimmighoul", a chest) and the cast's names before the game gives them. The cast goes by its
# sheet, as the name box writes it at that point of the story; other people by the box of their own lines; things by their
# sheet, some by the frame drawn, as one sheet holds several.
module PokeAccess
  module PerseidaNaming
    # The cast by the start of the sheet that draws them, as their lines call them.
    CAST = [
      [/\Akarliah/i, "Karliah"], [/\Ablazer/i, "Blazer"], [/\Aryan\z/i, "Ryan"], [/\Acometry tablon\z/i, "C?"],
      [/\Acometry/i, "Cometry"], [/\Aambar/i, "Ámbar"], [/\Ageist/i, "Geist"], [/\Amorrigan\z/i, "Morrigan"],
      [/\Achoi_capucha/i, "Choi?"], [/\Achoi/i, "Choi"], [/\Afon\z/i, "Fon"], [/\Agnomo bosque mochila\z/i, "Gnomura"],
      [/\Asucellus/i, "Sucellus"], [/\Aanders/i, "Anders"], [/\Atarannis/i, "Tarannis"], [/\Abeirre/i, "Béirre"],
      [/\Aaine/i, "Aine"], [/\Agiancarla/i, "Giancarla"], [/\Arey\z/i, "Luxor V"], [/\Amama/i, "Mamá"],
      [/\Apadre/i, "Papá"], [/\Alutum/i, "Lutum"], [/\Asakurita/i, "Sakura"], [/\Aignus/i, "Ignatius"],
      [/\Abolifacio/i, "Bolifacio"], [/\Acorlitleo viejo/i, "Aquel Hombre"], [/\Aheroes-aurora/i, "Aurora?"],
      [/\Aheroes-cefiro/i, "Céfiro?"], [/\Aheroes-luxor/i, "Luxor?"], [/\Aguardia real bony\z/i, "Lebone"],
      [/\Aguardia real bony_head/i, "Lebone?"], [/\Aalbina_de_kyu/i, "Vivinne"], [/\Apine/i, "Profesor Pine"],
      [/\Afalsoprincipe/i, "Falso Príncipe"]
    ]
    # Who a map does not call by their name in CAST, not named yet or drawn with another's sheet: how their lines call them
    # there, and the test that ends it, if any.
    UNMET = {
      [4, "Blazer"] => ["B?"], [16, "Fon"] => ["F?"], [63, "Geist"] => ["Geist?"], [73, "Geist"] => ["Geist?"],
      [63, "Cometry"] => ["C?", lambda { $game_variables[43] >= 3 }],
      [40, "Karliah"] => ["K?", lambda { $game_variables[44] >= 3 }],
      [2, "Karliah"] => ["K?"], [109, "Ámbar"] => ["A?", lambda { $game_switches[141] }],
      [63, "Falso Príncipe"] => ["¿Príncipe?"], [7, "Falso Príncipe"] => ["Ivzar Izado"],
      [157, "Morrigan"] => ["Mor?", lambda { $game_self_switches[[157, 44, "A"]] }],
      [152, "Lebone?"] => ["Lebone?", lambda { $game_variables[70] >= 12 }, "Lebone"], [54, "Lutum"] => ["Sucellus"]
    }
    RYAN_MET = 107
    PLAYER = /\Atrchar001/i

    # Things by their sheet: the word each goes by.
    THINGS = {
      "antorcha" => :rea_ev_torch, "antorcha baja" => :rea_ev_torch, "antorcha baja2" => :rea_ev_torch,
      "antorcha2" => :rea_ev_torch, "cavemon" => :phen_cave, "estatua antigua" => :perseida_furnex_statue,
      "estatua guia" => :perseida_guide_statue, "estatua peresian" => :anil_persian_statue,
      "healing balls 1" => :sv_ev_healer, "healing balls 2" => :sv_ev_healer, "flor del tiempo" => :perseida_time_flower,
      "tv" => :loc_sign_tv, "armario" => :rea_ev_wardrobe, "cama" => :rea_ev_bed, "peluches" => :arm_n_plush,
      "libromagico" => :rea_ev_book, "fuente" => :rea_ev_fountain, "hoguera" => :rea_ev_bonfire, "fuego" => :rem_o_fire,
      "roca mar" => :arm_n_rock, "meteor" => :if_meteorite, "ptoyectil fuego" => :rea_ev_flame,
      "proyectil hielo" => :rea_ev_ice, "jarron slugbble" => :sv_ev_vase, "npc liga" => :sv_ev_crowd,
      "reloj arcano" => :rea_ev_clock, "cristal choi" => :rea_ev_crystal, "cristal cadenas" => :rea_ev_crystal,
      "barrera" => :cons_barrier, "barrera2" => :cons_barrier, "ghost2" => :bdx_ghost, "agujero negro" => :arm_n_shadow,
      "cajas" => :rea_ev_box, "cajapsiquico" => :rea_ev_box, "001-estrellitas" => :rea_ev_glint, "trampas" => :ura_n_crack,
      "cristal elevado" => :rea_ev_crystal, "cristal" => :rea_ev_crystal, "hierbas" => :perseida_herb,
      "gente gradas" => :sv_ev_crowd
    }
    # Sheets with more than one thing drawn on them: the word by [row, column] of the frame shown, and by :rest on the
    # others.
    FRAMES = {
      "agujero" => { [0, 2] => :perseida_cart, :rest => :op_hole },
      "huevo" => { [0, 1] => :if_nest_egg, [0, 2] => :if_nest_empty, :rest => :rea_ev_egg },
      "barril" => { [2, 0] => :rea_ev_box, [2, 1] => :rea_ev_box, :rest => :perseida_mirror_barrel },
      "cristal cadenas2" => { [0, 3] => :perseida_vein_spent, :rest => :perseida_vein },
      "monolito" => { [1, 0] => :arm_n_monolith, [1, 1] => :perseida_monolith_lit, :rest => :perseida_monolith_heal },
      "muros gym" => { [1, 2] => :perseida_cetus_yellow_off, [1, 3] => :perseida_cetus_yellow_on,
                       [2, 0] => :perseida_cetus_blue_off, [2, 1] => :perseida_cetus_blue_on,
                       [2, 2] => :perseida_cetus_red_off, [2, 3] => :perseida_cetus_red_on }
    }
    # People no line of theirs names, by their sheet.
    PEOPLE = {
      "camara" => :perseida_cameraman, "muerto" => :perseida_fallen, "guardia muerto" => :perseida_fallen,
      "montanero" => :rea_ev_hiker, "c.100tifiko" => :rea_ev_scientist, "c.100tifika" => :perseida_scientist_f,
      "cientifica2" => :perseida_scientist_f, "reaprtidor" => :loc_shopkeeper, "musico anim" => :if_ka_musician,
      "musico anim2" => :if_ka_musician, "npc_escolarchico1" => :rea_ev_student, "estudiantef" => :rea_ev_student,
      "señora frente batalla" => :if_receptionist, "señor frente batalla" => :if_receptionist,
      "sra pija" => :if_ka_woman, "hermandad sombra" => :zn_hooded, "hermandad sombra gordo" => :zn_hooded,
      "fon sombra" => :rea_ev_shadow, "guardia real sombra" => :rea_ev_shadow, "aze_sombra" => :rea_ev_shadow,
      "shadow 1" => :rea_ev_shadow, "guardia real bony_body" => :perseida_headless_body
    }
    # The Corlitleo's own, whom their lines call by the family's name.
    MEMBER = /\Acorlitleo[mf]\z/i
    MEMBER_NAME = "Miembro de los Corlitleo"
    # The pot Ryan cooks himself in, and the frame that draws it empty.
    CAULDRON = "ryan_2"
    CAULDRON_EMPTY = [1, 1]
    # The chests, by the word each goes by: their first row draws them shut.
    CHESTS = { "cofre2" => :loc_chest, "cofremana" => :perseida_mana_chest }
    MUSIC_BOX = /música/i
    # The balls on the ground a Pokemon hides in, which their mapper left named as a tree.
    TRAP_BALL = /\Aitemball\z/i
    TREE_NAME = "Apricorn tree"
    # Two people carry the same conversation, each on an event of theirs: the ones whose turn in it is the second.
    SECOND = [[7, 61], [66, 15], [106, 15]]
    # The names that tell by themselves that someone sells, in the game's two languages.
    TRADE = /vendedor|comerciante|mercader|tender|merchant|seller|vendor|trader|shop/i
    # The ghost gym's evidence, by the row its sheet draws: its place in the gym's checklist.
    EVIDENCE = { 1 => 2, 2 => 1 }
    # The Pokemon whose sheet is not their number, by the start of its name.
    SPECIES = [
      [/\Azstarter1/i, "HERBAMUS"], [/\Azstarter2/i, "PYRAPHAR"], [/\Azstarter3/i, "SEAPPY"], [/\Abraviary/i, "BRAVIARY"],
      [/\A(?:pip_1|mengano)\z/i, "PIPLUP"], [/\Asnoversilbato/i, "SNOVER"], [/\Alapras/i, "LAPRAS"],
      [/\Abronzong/i, "BRONZONG"], [/\Aempoleon/i, "EMPOLEON"], [/\Akriketune/i, "KRICKETUNE"], [/\A171_/, "LANTURN"],
      [/\Adeuxidre/i, "DEUXIDRE"], [/\Amaus_1\z/i, "TANDEMAUS"], [/\Amaus\z/i, "MAUSHOLD"], [/\A278_1\z/, "WINGULL"]
    ]
    # The Wingull the mayor shouts at, an event named as a trainer that fights no one.
    MAYORS_WINGULL = "278_1"
    # A sheet numbered as its species; 001 is a stand-in the mappers leave unseen over doors and paths.
    NUMBERED = /\A(?!001\z)\d{3,4}\z/
    # Fixtures the map's tiles draw, or a glint over one, by the common event their page calls (Data/CommonEvents).
    COMMON = { 12 => :rea_ev_bed, 16 => :loc_sign_shelf, 17 => :perseida_honey_tree, 19 => :perseida_honey_tree,
               20 => :loc_sign_tv, 30 => :perseida_claw_machine, 32 => :loc_sign_vending, 50 => :loc_sign_shelf }
    COMMON_CALL = 117
    TRANSFER = 201
    # The same by the script their page runs.
    SCRIPTS = [
      [/\bpb(?:CartelRuta|ListaEncuentros)\b/, :perseida_route_sign], [/\btextbook\(|\bBookScene\b/, :rea_ev_book],
      [/\bpbSlotMachine\b/, :anil_slot_machine], [/\bpbRoulette\b/, :perseida_roulette],
      [/\bpbVoltorbFlip\b/, :perseida_voltorb_flip]
    ]
    GLINT = /\A003-Brillo/i
    VENDING = /\AExpendedora/
    # Lights, smoke, drops, gusts and a windmill's sails, left out of the lists where nothing can be done with them.
    DECOR = /\A(?:light1|GenericLight2?|Humo|Viento|waterTrail|Agua Techo|Rey_1a|Ataque|Agujero Blanco|molinito)\z/i
    DOOR = /\Adoors/i
    LIFT = /ascensor/i
    GYM_DOOR = /\APuerta G(?:ym|imnasio)\z/
    # The meadow's thirty places for the Pokemon of the box chosen (0323_Poke Ranch), each drawn from its slot.
    RANCH = /\APC MON (\d+)/
    # Shorthand that names no one: core says who or what stands there by its lines, its sheet or what it does.
    LABELS = /\A(?:\d+|Bloq|Items?|Item\(.*\)|Cristal\sPrincipal|activador.*|Iniciador\d*|Evento.*|noShadow|AAA|Ded|Duns|
                Clima|Fog|NPX|[a-z]|NPC\d*\s.*|<Sensor\d*>|Tipo\d*|100tifi[ck]o|Aze|Side\s?Quest|Cent[ei]fi?c[oa]\d*|Boiiii|merca?\d*|meca\d*|
                vendedot|Coso|Anim|Temporal|Stab|Prize\svendor.*|Coin\sCase.*|Triple\sTriad.*|Mart|
                Guardia\(.*|Guardia\s(?:Real\s)?(?:Izq|Der|\d.*)|mochila|karate|Seur|Zappy|Frankibuzz|PNJ.*|Perdiosita|Musicas?|Stantler)\z/xi

    # What an event is called; nil for core's name: one that leads elsewhere, one a puzzle names, one known by its sight
    # alone and one with nothing drawn.
    def self.event_name(ev)
      locator = PokeAccess::Locator
      return nil if PokeAccess::Puzzles.piece_name(ev)
      return nil if locator.transfer_event?(ev) && !locator.transfer_person?(ev)
      own = PokeAccess::Util.utf8(locator.own_name(ev))
      return ranch_name($1.to_i) if own =~ RANCH
      fixed = fixture(ev)
      return PokeAccess::I18n.t(fixed) if fixed
      sheet = PokeAccess::Util.utf8(ev.character_name.to_s)
      return nil if sheet.empty? || !locator.shown?(ev)
      return nil if locator.trainer_named?(own) && sheet != MAYORS_WINGULL
      thing_name(ev, sheet.downcase, own) || pokemon_name(ev, sheet, own) || person(ev, sheet, own)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The word for a fixture by what its live page calls, or false for any other event. Kept as the locator's verdicts are.
    def self.fixture(ev)
      sheet = ev.character_name.to_s
      return false unless (sheet.empty? || sheet =~ GLINT) && PokeAccess.ivar(ev, :@trigger) == 0
      return :loc_sign_vending if ev.name.to_s =~ VENDING
      PokeAccess::Locator.verdict(ev, :perseida_fixture) { fixture_uncached(PokeAccess.ivar(ev, :@list) || []) }
    end

    def self.fixture_uncached(list)
      call = list.find { |c| c.code == COMMON_CALL && COMMON[c.parameters[0]] }
      return COMMON[call.parameters[0]] if call
      scripts = PokeAccess::Locator.script_calls(list)
      row = SCRIPTS.find { |re, _key| scripts.any? { |s| s =~ re } }
      row ? row[1] : false
    end

    # A thing by its sheet, or nil for a sheet of anything else.
    def self.thing_name(ev, sheet, own)
      return door_name(ev, own) if sheet =~ DOOR
      return chest_name(ev, sheet, own) if CHESTS[sheet]
      return statue_name(ev) if sheet == "estatuasbardo"
      return cauldron_name(ev) if sheet == CAULDRON
      return PokeAccess::Locator.lever?(ev) ? nil : PokeAccess::I18n.t(:loc_lever) if sheet == "palanca"
      return _INTL(PokeAccess::PerseidaGhostGym::EVIDENCES[EVIDENCE[row(ev)] || 1]) if sheet == "pruebas"
      frames = FRAMES[sheet]
      key = frames ? frames[[row(ev), column(ev)]] || frames[:rest] : THINGS[sheet]
      key && PokeAccess::I18n.t(key)
    end

    # The row and the column of the frame an event shows.
    def self.row(ev)
      (ev.direction.to_i - 2) / 2
    end

    def self.column(ev)
      ev.pattern.to_i
    end

    # A door that leads nowhere: shut when its text says so, else a lift, a gym's or a door.
    def self.door_name(ev, own)
      return PokeAccess::I18n.t(:loc_sign_locked) if PokeAccess::Locator.locked_door?(ev)
      return PokeAccess::I18n.t(:perseida_gym_door) if own =~ GYM_DOOR
      PokeAccess::I18n.t(own =~ LIFT ? :anil_lift : :rea_ev_door)
    end

    # Whether an event is one of the balls a Pokemon jumps out of, as any other ball to the eye.
    def self.trap_ball?(ev)
      ev.name.to_s == TREE_NAME && ev.character_name.to_s =~ TRAP_BALL ? true : false
    end

    # A chest and whether it is open; the chest that is a music box, and the one a Pokemon hides in, as what they look.
    def self.chest_name(ev, sheet, own)
      return own if own =~ MUSIC_BOX
      state = PokeAccess::I18n.t(row(ev) == 0 ? :loc_container_closed : :loc_container_open)
      "#{PokeAccess::I18n.t(CHESTS[sheet])}, #{state}"
    end

    # The bard's temple's statues, each by the species whose cry it gives, which it is carved as.
    def self.statue_name(ev)
      PokeAccess::Locator.script_call_find(ev) { |s| s =~ /pbPlayCry\(PBSpecies::([A-Z_]+)/ }
      species = $1 && PokeAccess::Data.species_name(PokeAccess::Locator.species_key($1))
      species ? PokeAccess::I18n.t(:perseida_bard_cry_statue, :species => species) : PokeAccess::I18n.t(:arm_n_statue)
    end

    # The pot, with who is in it.
    def self.cauldron_name(ev)
      return PokeAccess::I18n.t(:perseida_cauldron) if [row(ev), column(ev)] == CAULDRON_EMPTY
      PokeAccess::I18n.t(:perseida_cauldron_with, :name => met_name("Ryan"))
    end

    # A Pokemon's name: the one the box of its own lines gives it when its mapper called it so too, else its sheet's.
    def self.pokemon_name(ev, sheet, own)
      shown = species_name(sheet)
      shown && speakers(ev).include?(own) ? own : shown
    end

    # The Pokemon a sheet shows, by SPECIES or by its number ("216m" is a male's), or nil.
    def self.species_name(sheet)
      named = SPECIES.find { |re, _species| sheet =~ re }
      return PokeAccess::Data.species_name(PokeAccess::Locator.species_key(named[1])) if named
      PokeAccess::Locator.sprite_species(sheet.sub(/\A(\d+)m\z/, '\1'))
    end

    # The Pokemon in a place of the meadow, by the box chosen there.
    def self.ranch_name(place)
      pk = $PokemonStorage[$PokemonGlobal.boxRanch.to_i][place - 1]
      pk && PokeAccess::Data.species_name(pk.species)
    end

    # A person's name: the cast's as the game gives it by now, else the one the name box of their own lines paints; and that
    # they sell, where the name does not tell.
    def self.person(ev, sheet, own)
      return $Trainer.name if sheet =~ PLAYER
      cast = cast_sheet(sheet)
      name = cast ? met_name(cast[1]) : speaker(ev, sheet, own)
      name = PokeAccess::PerseidaSpeakers.cast_name(MEMBER_NAME) if name.nil? && sheet =~ MEMBER
      key = PEOPLE[sheet.downcase]
      return PokeAccess::I18n.t(key) if key && name.nil?
      return PokeAccess::Locator.stranger_name(sheet) if name == PokeAccess::PerseidaSpeakers::HIDDEN
      name && name !~ TRADE && sells?(ev) ? "#{name}, #{PokeAccess::I18n.t(:loc_shopkeeper)}" : name
    end

    # Whether an event sells to whoever talks to it.
    def self.sells?(ev)
      return false if PokeAccess.ivar(ev, :@trigger).to_i > 2
      PokeAccess::Locator.verdict(ev, :perseida_sells) { PokeAccess::Locator.shop_event?(ev) }
    end

    # How the name box writes one of the cast at this point of the story.
    def self.met_name(name)
      code = name == "Ryan" && !$game_switches[RYAN_MET] ? "R?" : name
      stranger, over, known = UNMET[[$game_map.map_id, name]]
      code = over && over.call ? known || name : stranger if stranger
      PokeAccess::PerseidaSpeakers.cast_name(code)
    end

    # Who the box of the live page's lines names as the event itself speaks, or nil. A scene that starts by itself only
    # counts for the one its event or its sheet is called after.
    def self.speaker(ev, sheet, own)
      names = speakers(ev)
      others = names.reject { |n| cast?(n) || letters(n).length < 2 }
      name = turn_of(ev, others) || called_after(names, sheet, own)
      name ||= others[0] if PokeAccess.ivar(ev, :@trigger).to_i <= 2
      name && PokeAccess::PerseidaSpeakers.painted(name)
    end

    # The name of whose turn the page's order alone does not tell: the second of a conversation two events share, and the
    # one that says that they sell; or nil.
    def self.turn_of(ev, others)
      return others[1] if SECOND.include?([$game_map.map_id, ev.id])
      sells?(ev) ? others.find { |n| n =~ TRADE } : nil
    end

    # The name the event's sheet is called after, or its editor's name when it is the first to speak, as later on it is one
    # they have yet to give; or nil.
    def self.called_after(names, sheet, own)
      named = lambda { |word, n| letters(n).length > 2 && letters(word).index(letters(n)) }
      names.find { |n| named.call(sheet, n) } || (names[0] && named.call(own, names[0]) ? names[0] : nil)
    end

    # A name's plain letters, for two ways of writing it to match.
    def self.letters(name)
      name.downcase.gsub(/[^a-z]/, "")
    end

    def self.cast?(name)
      CAST.any? { |_re, code| code == name || PokeAccess::PerseidaSpeakers::ENGLISH[code] == name }
    end

    # The names in the boxes of the live page's messages, in the language the game runs in, up to where it takes the player
    # elsewhere: the lines after that are of others.
    def self.speakers(ev)
      out = []
      list = PokeAccess.ivar(ev, :@list) || []
      leaves = (0...list.length).find { |i| list[i].code == TRANSFER }
      messages(list[0, leaves || list.length]).each do |text|
        said = PokeAccess::Util.utf8((_MAPINTL($game_map.map_id, text) rescue text))
        said.scan(PokeAccess::NAME_CODES) { out.push($1.gsub(PokeAccess::FORMAT_TAG, "").strip) }
      end
      out.uniq
    end

    # The messages of a list of commands, each with its lines joined as the interpreter hands them over.
    def self.messages(list)
      out = []
      list.each do |c|
        out.push("#{c.parameters[0]}\n") if c.code == 101
        out.last << "#{c.parameters[0]}\n" if c.code == 401 && out.last
      end
      out
    end

    # True for a thing, by its sheet, filed as an object.
    def self.thing?(ev)
      sheet = ev.character_name.to_s.downcase
      return true if sheet =~ DOOR || THINGS[sheet] || FRAMES[sheet] || CHESTS[sheet]
      sheet =~ /\A(?:estatuas|pruebas|ryan_2|palanca)/ ? true : false
    end

    # True for a light or a wisp with no command on its page, for a place of the meadow with no Pokemon, and for one of the
    # cast or a Pokemon left unseen until its scene brings it out.
    def self.hidden?(ev)
      sheet = ev.character_name.to_s
      return ev.name.to_s =~ RANCH ? true : false if sheet.empty?
      return true if (sheet =~ NUMBERED || cast_sheet(sheet)) && !PokeAccess::Locator.shown?(ev)
      sheet =~ DECOR && !PokeAccess::Locator.interactable?(ev) ? true : false
    end

    # The CAST row of the one a sheet draws, or nil.
    def self.cast_sheet(sheet)
      CAST.find { |re, _name| sheet =~ re }
    end
  end
end

PokeAccess::Game.define("perseida") do
  override("PokeAccess::Locator", :placeholder_name?) do |_mod, original, args|
    args[0].to_s.strip =~ PokeAccess::PerseidaNaming::LABELS ? true : original.call
  end
  override("PokeAccess::Locator", :sign_event?) do |_mod, original, args|
    original.call || (PokeAccess::PerseidaNaming.fixture(args[0]) ? true : false)
  end
  event_name { |ev| PokeAccess::PerseidaNaming.event_name(ev) }
  event_category(:objects) { |ev| PokeAccess::PerseidaNaming.thing?(ev) }
  event_hidden { |ev| PokeAccess::PerseidaNaming.hidden?(ev) }
end
