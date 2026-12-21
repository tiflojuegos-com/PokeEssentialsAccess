module PokeAccess
  # Consonancia's names in the locator. Its maps' editor and sheet names drop the accents and the ñ ("Nestor",
  # "NPC_Ninio"), which are said as the game writes them; an event whose page opens with NameBox.load is said by that
  # name when it has none of its own or its sheet bears it; its item balls (pbReceiveItem on the Object ball sheet) by
  # the item they show; its hidden spots (the unseen events named "Objeto") by what they are, a bin whatever it hides;
  # and the scenery its mappers mark "noshadow" or draw on a thing's sheet is filed among the objects.
  module ConsonanciaNaming
    # The words the editor and sheet names write without their accent or ñ, as the game's texts, NameBox and trainer
    # classes write them, by the word in lower case.
    SPELLING = {
      "aceron" => "Acerón", "alecran" => "Alecrán", "anibal" => "Aníbal", "anis" => "Anís", "anton" => "Antón",
      "arbitro" => "Árbitro", "arbol" => "Árbol", "astrid" => "Ástrid", "banista" => "Bañista",
      "bichomaniaco" => "Bichomaníaco", "camara" => "Cámara", "capitan" => "Capitán", "cientifica" => "Científica",
      "cientifico" => "Científico", "cipres" => "Ciprés", "ciprian" => "Ciprián", "codigo" => "Código",
      "cortacesped" => "Cortacésped", "criapokemon" => "Criapokémon", "damian" => "Damián", "debora" => "Débora",
      "dracena" => "Drácena", "dracon" => "Dracón", "edel" => "Édel", "electrica" => "Eléctrica", "eolico" => "Eólico",
      "fatima" => "Fátima", "frigorifico" => "Frigorífico", "guzman" => "Guzmán", "lulu" => "Lulú", "maiz" => "Maíz",
      "maquina" => "Máquina", "matis" => "Matís", "maximo" => "Máximo", "mechon" => "Mechón", "medium" => "Médium",
      "mencia" => "Mencía", "montaniero" => "Montañero", "musico" => "Músico", "nestor" => "Néstor", "ninia" => "Niña",
      "ninio" => "Niño", "nivea" => "Nívea", "ornitologo" => "Ornitólogo", "pokecolector" => "Pokécolector",
      "pokefan" => "Pokéfan", "policia" => "Policía", "ruimaniaco" => "Ruimaníaco", "sagita" => "Ságita",
      "semola" => "Sémola", "sofora" => "Sófora", "tecnico" => "Técnico", "vagon" => "Vagón", "yakon" => "Yakón"
    }

    # Editor names that name nothing: a scene's event ("Evento") and the note that leaves no footprints (Marin's
    # Footprints).
    PLACEHOLDERS = /\A(?:Evento|SinHuellas)\z/i
    # The editor name of the hidden spots, unseen events that hand over a hidden item or say what is there.
    SPOT_NAME = /\AObjeto\z/i
    # The editor note the overworld shadows skip, which the mappers put on things and effects, never on people.
    THING_NOTE = /noshadow/i
    # Sheets that draw things: aquariums, Hoopa's rings and rock, chests, statues, will-o'-wisps, smoke, machines,
    # windmills, levers, breakable rocks, Rotom's appliances, shrines, trophies, wagons and jars.
    THING_SHEETS = /\A(?:Acuario_|aro_hoopa|Cofre|Estatuas|Fuego Fatuo|Humo|Maquina|Molino|palancas|PiedraHoopa|RocaRompible|Rotom_|Santuarios|Trofeos|Vagon|Vasija)/i
    # The sheet of the item balls, whose page hands the item over with pbReceiveItem.
    BALL_SHEET = "Object ball"
    # The sheet of the levers, said by the mod's word.
    LEVER_SHEET = /\Apalancas/i
    # Sheets said by what the sprite shows, as the mod words it: the Gym guide, the man in a black suit and dark
    # glasses (guards, a croupier), the sparkles, a trophy, the shrines of the Treasures of Ruin and Hoopa's ring.
    SHEET_WORDS = [[/\ANPC_Gimnasio/, :cons_gym_guide], [/\ANPC_HombreNegro/, :cons_suited_man],
                   [/\ABrillitos/, :cons_sparkle], [/\ATrofeos/, :cons_trophy],
                   [/\ASantuarios Funestos/, :cons_ruin_shrine], [/\Aaro_hoopa/, :cons_hoopa_ring]]
    # A script that puts a name in the NameBox; one the game fills in (\PN, \v[n]) is left out.
    NAMEBOX = /\A\s*NameBox\.load\(\s*["']([^"'\\]+)["']\s*\)/
    # Accented letters by code point, as their plain letter, to compare names written with and without them.
    FOLDS = { 225 => "a", 233 => "e", 237 => "i", 243 => "o", 250 => "u", 252 => "u", 241 => "n",
              193 => "a", 201 => "e", 205 => "i", 211 => "o", 218 => "u", 220 => "u", 209 => "n" }

    # The text with each word of SPELLING written as the game writes it.
    def self.spelled(text)
      return text unless text.is_a?(String)
      text.gsub(/[A-Za-z]+/) { |w| SPELLING[w.downcase] || w }
    end

    # Letters alone, in lower case and without accents, to tell whether two spellings name the same.
    def self.fold(text)
      text.to_s.unpack("U*").map { |c| FOLDS[c] || (c < 128 ? c.chr.downcase : "") }.join.gsub(/[^a-z]/, "")
    rescue ArgumentError
      ""
    end

    # True for an event drawn as a thing: marked noshadow, or on one of THING_SHEETS.
    def self.thing?(ev)
      ev.name.to_s =~ THING_NOTE || ev.character_name.to_s =~ THING_SHEETS ? true : false
    end

    # The event's name before core's: an item ball's, a hidden spot's, a lever's, one by its sheet (SHEET_WORDS) or
    # the speaker's its NameBox shows.
    def self.name(ev)
      ball_name(ev) || spot_name(ev) || word_name(ev) || speaker_name(ev)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # An item ball's line as core says one ("Objeto, Repelente"), from the item its silent page receives.
    def self.ball_name(ev)
      return nil unless ev.character_name.to_s == BALL_SHEET
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array) && list.none? { |c| PokeAccess::Locator::TEXT_CODES.include?(c.code) }
      gift_line(list)
    end

    # A hidden spot's line: what the text of any of its pages says it is (a bin, which a sighted player sees whether
    # it hides an item or is empty), else nil, for its editor name; never the item it hides.
    def self.spot_name(ev)
      return nil unless ev.character_name.to_s.empty? && PokeAccess::Locator.own_name(ev) =~ SPOT_NAME
      return nil unless PokeAccess::Config.name_signs
      pages = (PokeAccess.ivar(ev, :@event).pages rescue nil)
      return nil unless pages.is_a?(Array)
      pages.each do |page|
        texts = (page.list || []).select { |c| c.code == 101 || c.code == 401 }
        kind = PokeAccess::Locator.sign_kind_of(texts.map { |c| PokeAccess::Util.utf8(c.parameters[0].to_s) }.join(" "))
        return PokeAccess::I18n.t(kind) if kind
      end
      nil
    end

    # "Objeto, <item>" for the first item a command list receives (pbReceiveItem, pbItemBall), while items are named.
    def self.gift_line(list)
      return nil unless PokeAccess::Config.name_items
      PokeAccess::Locator.script_calls(list).each do |s|
        next unless s =~ PokeAccess::Locator::ITEM_GIFT_ID_RE
        item = (PokeAccess::Data.item_id($1)[1] rescue nil)
        return PokeAccess::I18n.t(:loc_object_named, :name => item) if item && !item.to_s.empty?
      end
      nil
    end

    # The mod's word for an unnamed lever core does not tell as one, or for an event of SHEET_WORDS, whose sheet's file
    # name says a plural, the building or the colour of a suit; an exit keeps where it leads.
    def self.word_name(ev)
      return nil unless PokeAccess::Locator.placeholder_name?(PokeAccess::Locator.own_name(ev))
      return nil if PokeAccess::Locator.transfer_event?(ev)
      g = ev.character_name.to_s
      return (PokeAccess::Locator.lever?(ev) ? nil : PokeAccess::I18n.t(:loc_lever)) if g =~ LEVER_SHEET
      hit = SHEET_WORDS.find { |re, _key| g =~ re }
      hit ? PokeAccess::I18n.t(hit[1]) : nil
    end

    # The name the NameBox shows for the live page's first message, for a person with no name of its own or whose
    # sheet bears that name; with where it takes the player, as core says a person who does.
    def self.speaker_name(ev)
      shown = namebox(ev)
      g = ev.character_name.to_s
      return nil if shown.nil? || g.empty? || thing?(ev) || PokeAccess::Locator.player_named?(shown)
      own = PokeAccess::Locator.own_name(ev)
      return nil unless PokeAccess::Locator.placeholder_name?(own) || agrees?(shown, g)
      return nil unless PokeAccess::Locator.event_category(ev) == :people
      PokeAccess::Locator.transfer_person?(ev) ? PokeAccess::Locator.taken_to(ev, shown) : shown
    end

    # The name the first NameBox.load of the live page puts up before its first message or choice, or nil.
    def self.namebox(ev)
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array)
      list.each do |c|
        return nil if c.code == 101 || c.code == 102
        next unless c.code == 355 || c.code == 655
        return $1.strip if PokeAccess::Util.utf8(c.parameters[0].to_s) =~ NAMEBOX
      end
      nil
    end

    # True when a name and a sheet's file name spell the same person, one within the other ("Prof. Margarita" and
    # "Margarita", "Néstor" and "Nestor").
    def self.agrees?(name, sheet)
      a = fold(name)
      b = fold(sheet.sub(/\A.*\//, "").sub(/\d+\z/, ""))
      a.length >= 3 && b.length >= 3 && (a.include?(b) || b.include?(a))
    end
  end
end

PokeAccess::Game.define("consonancia") do
  override("PokeAccess::Locator", :said_name) do |_mod, original, _args|
    PokeAccess::ConsonanciaNaming.spelled(original.call)
  end
  override("PokeAccess::Locator", :placeholder_name?) do |_mod, original, args|
    args[0].to_s =~ PokeAccess::ConsonanciaNaming::PLACEHOLDERS ? true : original.call
  end

  event_name { |ev| PokeAccess::ConsonanciaNaming.name(ev) }
  event_category(:objects) { |ev| PokeAccess::ConsonanciaNaming.thing?(ev) }
  event_hidden { |ev| ev.character_name.to_s == "defaultShadow" && !PokeAccess::Locator.has_commands?(ev) }

  sheet_names("NPC_Guay" => "Entrenador Guay", "NPC_GuayNieve" => "Entrenador Guay",
              "NPC_GuayF" => "Entrenadora Guay", "NPC_GuayFNieve" => "Entrenadora Guay", "BrunoProta" => "Bruno")

  # The bushes Erika's Vileplume cuts and the boulders Norman's Slaking moves (field_moves.rb) by what they are, as
  # the game calls them and as the moves do not clear them; the breakable rocks.
  name_event(:loc_bush, :sprite => "Object tree 1", :category => :objects)
  name_event(:loc_big_rock, :sprite => "Object boulder", :category => :objects)
  name_event(:loc_rock_smash, :sprite => "RocaRompible", :category => :objects)
  # Hinata, who introduces herself, on the event its editor names after the Monotype Challenge she offers.
  name_event("Hinata", :sprite => "Hinata")
end
