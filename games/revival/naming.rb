# Revival's names in the locator, where the editor's own is a mapper's shorthand ("empo", "enf", "s", "Pokemon
# terrestre") or the sheet's file name says nothing ("hisperahombrenormal00", "ZZCIRAanim2"): a character by the name
# the game's lines give them, a Pokemon by the species drawn, a trainer's sheet by its class, townsfolk by what they
# look like, things by what they are and the bins the mappers call "Item" as bins.
module PokeAccess
  module RevivalNaming
    # What a sheet's file name adds after who it shows: an animation, a run, a pose, a copy number.
    POSE = /(?:_run|anim\d*|angry|sentada|timon|telatoca|toando|\d+)+\z/
    # The characters' sheets, less their pose and the "zz" the party's open with, as the game's lines name each.
    CHARACTERS = {
      "cira" => "Cira", "trchar001" => "Cira", "ciramo" => "Cira", "ciranina" => "Cira", "cirasleep" => "Cira",
      "ciritanectar" => "Cira", "vezo" => "Vezo", "milenka" => "Milenka", "tunia" => "Tunia", "tuniamo" => "Tunia",
      "rufio" => "Rufio", "gawain" => "Gawain", "zerin" => "Nullin", "zerinnec" => "Nullin",
      "equiposigmafrisco" => "Frisco", "equiposigmatartufo" => "Tartufo", "equiposigmamarama" => "Márama",
      "boris" => "Boris", "cornalina" => "Cornalina",
      "cenciamankarkarov" => "Cajal", "cenciamanigor" => "Ramón", "cenciamanigora" => "Ramón", "eidia" => "Eidia",
      "eidiab" => "Eidia", "darian" => "Galg Kir", "ligagoetis" => "Goetis", "ligarossien" => "Rossien",
      "gregor" => "Gregor", "gregora" => "Gregor", "hachi" => "Hachi", "hesalia" => "Hesalia",
      "ministrohiperion" => "Ikan", "ministrohiperionikannino" => "Ikan", "altomandolamu" => "Lamú",
      "altomandoodin" => "Odín", "altomandoshiva" => "Shiva", "altomandohorus" => "Horus", "princesa" => "Lissandra",
      "lara" => "Lara", "leeta" => "Leeta", "leval" => "Leval", "melissa" => "Melissa", "mila" => "Mila",
      "ness" => "Ness", "noa" => "Noa", "pizarro" => "Montoya", "refia" => "Refia", "scott" => "Scott",
      "sofi" => "Sofi", "temis" => "Temis", "ulises" => "Ulises", "anatema" => "Anatema", "donamarante" => "Amarante",
      "liderpaldeacay" => "Cay", "liderpaldeaena" => "Ena", "liderteselia" => "Skylie", "madrecira" => "Marga",
      "papacira" => "Theo", "general" => "Titus", "acroma" => "Leonora", "acromo" => "Acromo", "samwelloak" => "Samwell Oak",
      "rey" => "Lyr IV", "reynino" => "Leo", "realnino" => "Linar", "realmujeraconbebe" => "Talvira"
    }
    # Milenka's Pineco, which she calls so, by the editor's names for it.
    NICKNAMES = { "pupitar" => "Pupitar", "pupi" => "Pupitar" }
    # Sheets of a Pokemon whose file name is not its constant, as [species, state].
    POKEMON = { "zero" => [:TYPENULL], "drapionmeca" => [:DRAPION], "slakingpmd" => [:SLAKING], "lapras" => [:LAPRAS],
                "laprasidle" => [:LAPRAS], "wingull" => [:WINGULL], "bibarelrojo" => [:BIBAREL],
                "teatrogallade" => [:GALLADE], "teatrogardevoir" => [:GARDEVOIR], "teatrosnorlax" => [:SNORLAX],
                "snorlaxdurmiente" => [:SNORLAX, :rv_look_asleep], "bramaluna" => [:ROARINGMOON],
                "nidoranfe" => [:NIDORANfE], "nidoranma" => [:NIDORANmA] }
    # What a Pokemon's file name adds to its constant, with the words for the state it draws (nil says nothing).
    STATES = [["mmsobao", :rv_look_asleep], ["sobao", :rv_look_asleep], ["mega", :rv_look_mega],
              ["oscuro", :rv_look_shadow], ["mm", nil], ["anim", nil], ["nadando", nil], ["mudanza", nil]]
    # The aquarium tunnel's sheets, whose rows hold two species: [facing up or down, facing aside].
    AQUARIUM = { "" => [nil, :MANTINE], "2" => [:CHINCHOU, :EMPOLEON], "3" => [:TENTACOOL, :KINGDRA],
                 "4" => [nil, :REMORAID], "5" => [nil, :CORSOLA], "6" => [nil, :LUVDISC] }
    # The sheets of a class of trainers => its constant.
    CLASSES = {
      "amarantegrunta" => :AMARANTEGRUNTA, "amarantegrunto" => :AMARANTEGRUNTO, "amarantecalvo" => :AMARANTECALVO,
      "auguriaf" => :CORNAMENTADASIGMA, "auguriom" => :CORNAMENTADOSIGMA, "ligareclutaf" => :RECLUTALIGAF,
      "ligareclutam" => :RECLUTALIGAM, "ranger" => :RANGER, "rangera" => :RANGERA, "guardiareal" => :GUARDIAREAL,
      "maderocity" => :POLICIA, "malhechor" => :MALEANTE, "chicaaroma" => :CHICAAROMA, "jovenchano" => :JOVEN,
      "npc 28" => :RANCHERO, "npc 29" => :RANCHERA, "trchar006" => :CHATARRERA, "trchar006_masc" => :CHATARRERO,
      "trchar026" => :SECRETARIA, "trchar027" => :CIENTIFICA, "trchar028" => :CIENTIFICO, "trchar043_1" => :NADADOR,
      "trchar044" => :NADADORA, "pirata2" => :PIRATA, "senorajohto" => :ANCIANA, "senorjohto" => :ANCIANO,
      "cientificawarhammer" => :CIENTIFICA, "cientificowarhammer" => :CIENTIFICO, "dama" => :DAMA,
      "gentilhombre" => :GENTILHOMBRE, "damisela" => :DAMISELA, "dragontino" => :DRAGONTINO, "veterano" => :VETERANO,
      "marinero" => :MARINERO, "mercenaria" => :MERCENARIA, "mercenario" => :MERCENARIO, "minera" => :MINERA,
      "minero" => :MINERO, "bucanera" => :BUCANERA, "bucanero" => :BUCANERO, "guitarrista" => :GUITARRISTA
    }
    # What a sheet shows of someone the game gives no name to, by its file name and by the end of the regions' own.
    LOOKS = {
      "alaric" => :rv_look_man, "olenna" => :rv_look_woman, "hesalia" => :rv_look_woman, "ness" => :rv_look_man,
      "duro" => :rv_look_old_man, "viejocuñao" => :rv_look_old_man, "barney" => :rv_look_man,
      "skippy" => :rv_look_man, "piernaschistosas" => :rv_look_man, "karlaiswoman3" => :rv_look_woman,
      "karlaisman1" => :rv_look_director, "camara" => :rv_look_cameraman, "pescadorblanco" => :rv_look_fisherman,
      "cocinerojohto" => :rv_look_cook, "enfermerajoy" => :rv_look_joy, "iamamanofthesea" => :rv_look_captain,
      "hisperamadero" => :rv_look_bouncer, "npc 21" => :rv_look_bouncer, "ginkgo" => :loc_shopkeeper,
      "ligaf" => :rv_look_clerk, "ligam" => :rv_look_clerk,
      "npc 02" => :rv_look_boy, "npc 02_1" => :rv_look_boy, "npc 02_2" => :rv_look_boy, "npc 03" => :rv_look_woman,
      "npc 03_1" => :rv_look_woman, "npc 04" => :rv_look_woman, "npc 05" => :rv_look_man, "npc 06" => :rv_look_man,
      "npc 07" => :rv_look_man, "npc 08" => :rv_look_woman, "npc 09" => :rv_look_girl, "npc 10" => :rv_look_man,
      "npc 11" => :rv_look_old_woman, "npc 12" => :rv_look_man, "npc 13" => :rv_look_man, "npc 15" => :rv_look_man,
      "npc 16" => :rv_look_man, "npc 17" => :rv_look_girl, "npc 18" => :rv_look_old_man, "npc 19" => :rv_look_man,
      "npc 23" => :rv_look_woman, "npc 25" => :rv_look_man, "trchar007" => :rv_look_girl,
      "trchar013" => :rv_look_man, "trchar017" => :rv_look_man, "trchar019" => :rv_look_clown,
      "trchar021" => :rv_look_old_man, "trchar022" => :rv_look_man, "trchar025" => :rv_look_man,
      "trchar029" => :rv_look_man, "trchar029_1" => :rv_look_man, "trchar029_2" => :rv_look_man,
      "trchar030" => :rv_look_woman, "trchar030_1" => :rv_look_woman, "trchar030_2" => :rv_look_woman,
      "trchar030_3" => :rv_look_woman, "trchar046_1" => :rv_look_woman
    }
    REGIONAL = [[/(?:hombre(?:normal)?|gordo)\d*\z/, :rv_look_man], [/mujer(?:normal)?\d*\z/, :rv_look_woman],
                [/nina\d*\z/, :rv_look_girl], [/nino\d*\z/, :rv_look_boy], [/vieja\z/, :rv_look_old_woman],
                [/viejo\z/, :rv_look_old_man]]
    # The sheets of things, less their pose; "contador" is a display whose frame is its figure.
    THINGS = {
      "fuego" => :rv_thing_fire, "efectos" => :rv_thing_fire, "nubehumo" => :rv_thing_dust,
      "shadow" => :rv_thing_shadow, "camas" => :rv_thing_bed, "hojapapel" => :rv_thing_paper,
      "banderakurev" => :rv_thing_flag, "bola" => :rv_thing_yarn, "antenachunga" => :rv_thing_antenna,
      "eventograndedecojones10x8" => :rv_thing_screen, "fogatapablus" => :rv_thing_campfire,
      "helicopterhelicopterliga" => :rv_thing_helicopter, "brillito" => :rv_thing_sparkle, "silla" => :rv_thing_chair,
      "orbe" => :rv_thing_orb, "gema" => :rv_thing_gem, "olamar" => :rv_thing_wave,
      "llavearmadefinitiva" => :rv_thing_key, "tubo ciencia" => :rv_thing_tube, "buevo" => :pty_egg,
      "webo" => :pty_egg, "gimmighoulcofre" => :rv_thing_chest, "cofregimmi" => :rv_thing_chest,
      "contador" => :rv_thing_display, "pctunia" => :rv_thing_terminal, "leetaoro" => :rv_thing_gold_statue,
      "levaloro" => :rv_thing_gold_statue
    }
    DOOR = /\Apuertas/
    BERRY_BUSH = /\Aberrytree_(\w+)\z/i
    # The editor's word on whatever hands over an item, and those that name nobody: its words for any Pokemon or clerk,
    # shorthand of one letter or two, one letter repeated ("eeee") and the start of a word ("enf", "capi").
    ITEM = /\Aitem\z/i
    FILLER = /\A(?:pokemon\ terrestre|npc\ de\ combates\ indis|.{1,2}|(.)\1+|enf|enfer|capi|capitan|directorobra|ff7|
                place|chuletazoom)\z/xi
    # The map where the story's parts are chosen, whose sparkles start each and whose grey figures are those played.
    CHOOSER = 125
    PLAYED = "seleccion"

    # A sheet's file name, in lower case.
    def self.key(sheet)
      PokeAccess::Util.utf8(sheet).downcase
    end

    # Looks a sheet up in a table by its file name, then less its pose and less the party's "zz"; nil for none.
    def self.find(table, sheet)
      k = key(sheet)
      [k, k.sub(POSE, ""), k.sub(/\Azz+/, "").sub(POSE, "")].each { |n| return table[n] if table.key?(n) }
      nil
    end

    # An editor name as said: a trainer's mark and a user's own words stay; else what the sheet drawn shows (shown),
    # nothing for a word that names nobody, and a bin for an unseen "Item" the player searches.
    def self.own_name(name, ev)
      loc = PokeAccess::Locator
      return name if loc.trainer_named?(name)
      sheet = loc.seen_sheet(ev)
      return PokeAccess::I18n.t(:loc_sign_bin) if sheet.empty? && name =~ ITEM && bin?(ev)
      (sheet.empty? ? nil : shown(name, sheet, ev)) || (name =~ FILLER || misnamed?(name) ? "" : name)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      name
    end

    # Whether an unseen event hands over an item to the action key, as the bins do before and after it.
    def self.bin?(ev)
      !ev.character_name.to_s.empty? && PokeAccess.ivar(ev, :@trigger) == 0
    end

    # Whether an editor name is a Pokemon's, left on someone else's sheet.
    def self.misnamed?(name)
      name =~ /\A[A-Za-z]+\z/ && PokeAccess::Locator.species_key(name.upcase) ? true : false
    end

    # What an event's sheet shows, or nil to keep its own name: a nickname, a thing, a Pokemon, a character (unless the
    # game still hides who speaks, which leaves their looks) or a class of trainers; nothing for a door, which core names
    # by where it leads or as locked.
    def self.shown(name, sheet, ev)
      nick = NICKNAMES[name.downcase]
      return nick if nick
      return "" if key(sheet) =~ DOOR
      thing = thing_name(sheet, ev) || pokemon_name(sheet, ev)
      return thing if thing
      who = find(CHARACTERS, sheet)
      return PokeAccess::Locator.hidden_speaker?(ev) ? "" : who if who
      cls = find(CLASSES, sheet)
      cls && PokeAccess::Locator.trainer_class_name(cls)
    end

    # The word for a thing's sheet, or nil for anyone else's.
    def self.thing_name(sheet, ev)
      berry = ev.name =~ /berryplant/i ? nil : sheet[BERRY_BUSH, 1]
      return PokeAccess::I18n.t(:rv_thing_bush, :berry => PokeAccess::Data.item_name(berry.to_sym)) if berry
      word = find(THINGS, sheet)
      return nil unless word
      who = CHARACTERS[key(sheet).sub(/oro\z/, "")]
      PokeAccess::I18n.t(word, :who => who.to_s, :n => figure(ev))
    end

    # The figure the display's frame shows: four to a row.
    def self.figure(ev)
      ((ev.direction.to_i - 2) / 2) * 4 + (ev.pattern rescue 0).to_i
    end

    # A Pokemon by its sheet, with the state it draws, or nil for another sheet.
    def self.pokemon_name(sheet, ev)
      tank = key(sheet)[/\Apokemonacuatunel(\d*)\z/, 1]
      return species(AQUARIUM[tank][[4, 6].include?(ev.direction.to_i) ? 1 : 0]) if tank
      known = POKEMON[key(sheet).sub(/sizevent\z/, "")]
      return stated(species(known[0]), known[1]) if known
      said = PokeAccess::Locator.sprite_species_named(sheet)
      return stated(said, sheet =~ /shiny\z/i ? :shiny : nil) if said
      added = STATES.find { |s, _w| key(sheet)[-s.length..-1] == s }
      sp = added && PokeAccess::Locator.sprite_species_named(sheet[0...-added[0].length].upcase)
      sp && stated(sp, added[1])
    end

    def self.species(id)
      id && PokeAccess::Data.species_name(id)
    end

    # A species' name with the words for its state, if any.
    def self.stated(name, state)
      return name if name.nil? || state.nil?
      return "#{name}, #{PokeAccess::Party.shiny_word(nil)}" if state == :shiny
      PokeAccess::I18n.t(state, :pokemon => name)
    end

    # The word for a door, or for what someone nobody names looks like, or nil.
    def self.look(sheet)
      return PokeAccess::I18n.t(:rv_thing_door) if key(sheet) =~ DOOR
      word = find(LOOKS, sheet) || (REGIONAL.find { |re, _w| key(sheet) =~ re } || [])[1]
      word ? PokeAccess::I18n.t(word) : nil
    end

    # On the map where the story's parts are chosen: a sparkle by the part it offers, in the game's own words, and a
    # grey figure by whose part has been played.
    def self.chooser_name(ev)
      return nil unless $game_map.map_id == CHOOSER
      sheet = key(ev.character_name)
      if sheet == "brillito"
        ask = (PokeAccess.ivar(ev, :@list) || []).find { |c| c.code == 102 }
        return ask && PokeAccess::Util.utf8(ask.parameters[0][0].to_s)
      end
      return nil unless sheet == PLAYED
      first = PokeAccess.ivar(ev, :@event).pages[0].graphic.character_name.to_s
      who = find(CHARACTERS, first) || pokemon_name(first, ev)
      who ? PokeAccess::I18n.t(:rv_chooser_played, :who => who) : nil
    end

    # Whether an event draws a thing, so it is filed with the objects.
    def self.thing?(ev)
      sheet = ev.character_name.to_s
      !find(THINGS, sheet).nil? || key(sheet) =~ DOOR || (key(sheet) == PLAYED && $game_map.map_id == CHOOSER)
    end
  end
end

PokeAccess::Game.define("revival") do
  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::RevivalNaming.own_name(original.call, args[0])
  end

  override("PokeAccess::Locator", :sheet_name) do |mod, original, args|
    look = PokeAccess::RevivalNaming.look(args[1].to_s)
    look && (args[1].to_s =~ /\Apuertas/i || mod.text_speaker(args[0]).nil?) ? look : original.call
  end

  override("PokeAccess::Locator", :stranger_name) do |_mod, original, args|
    PokeAccess::RevivalNaming.look(args[0].to_s) || original.call
  end

  # A Pineco goes by the name of Pupitar, and the species of the mechanical Drapion is a serial number.
  own_named_sheets(/\A(?:PINECO|DRAPIONMECA)\z/)
  event_name { |ev| PokeAccess::RevivalNaming.chooser_name(ev) }
  name_event(:rv_thing_pillar, :map => 228, :event => 5)
  name_event(:loc_sign, :map => 60, :event => [27, 29])
  event_category(:objects) { |ev| PokeAccess::RevivalNaming.thing?(ev) }
end
