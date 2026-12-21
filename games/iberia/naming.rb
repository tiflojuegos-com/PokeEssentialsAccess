# Iberia's names for the locator. Its mappers leave codes (b1, gg10, q3) and Essentials' English labels as editor names,
# draw generic people on sheets named by a letter or two (a, ja, ca2) and name its gatehouses "Transición"; walls the
# climbing gear scales are plain events with no sprite, and lights, candles, smoke, cones, levers and statues stand on
# person sheets.
module PokeAccess
  module IberiaNaming
    # Editor names that only number copies: one or two letters and a number.
    CODE = /\A[a-z]{1,2}\d{1,2}\z/i
    # Essentials' stock labels that name no one in the game's language, said by text or sheet instead.
    STOCK_FILLER = /\A(?:Fossil reviver|Trader - Basic|Lottery|Door|Dr Footstep)\z/
    # Essentials' stock labels of a service, as the game's own dialogue calls it.
    STOCK_LABELS = { "Day Care Lady" => :ib_daycare_lady, "Day Care Man" => :ib_daycare_man,
                     "Move Deleter" => :ib_move_deleter, "Move Relearner" => :ib_move_relearner,
                     "Move Tutor" => :ap_ev_move_tutor, "Tile puzzles" => :ib_tile_puzzle }
    # The appliances of the Rotom house (map 229), all named "Horno" in the editor, by their sheets.
    APPLIANCES = { "microondas" => "microondas", "ventilador" => "ventilador", "lavadora" => "lavadora",
                   "nevera" => "nevera", "cortacesped" => "cortacésped" }
    # A wall the climbing gear scales: a message of its live page says it could be climbed, asks for the badge or offers
    # the gear, the gear's name split over two lines on the page that asks for the badge.
    CLIMB_TEXT = /pared rocosa podría escalarse|Equipo de Escalada/
    # Sheets that show a thing, filed as objects: lights, candles, smoke, cones, levers and the Quagsire statues.
    OBJECT_SHEETS = %w[luz vela humo cono palancas quagsirestatua]
    # The editor name of the gatehouses between places, which the game never shows.
    GATEHOUSE = "Transición"
    # A Pokemon's editor name cut short ("kyo", "tyr", "poli") on a sheet numbered by its species.
    SPECIES_SHORT = /\A[a-z]{2,4}\z/
    # A copy number glued to a name with an accent ("sofía2"), which the core's own trim leaves.
    ACCENTED_COPY = /\A(\D*[^\x00-\x7F]\D*)\d+\z/

    # The sheet's file name without folder, copy number or case, as sheet_names keys it.
    def self.sheet_key(ev)
      PokeAccess::Util.utf8(ev.character_name.to_s).sub(/\A.*\//, "").sub(/\d+\z/, "").downcase
    end

    # True for an editor name that stands in for none: a copy code or a stock label with no word of the game's.
    def self.filler?(name)
      n = name.to_s
      n =~ CODE || n =~ STOCK_FILLER ? true : false
    end

    # The name of a service under a stock label, an appliance of the Rotom house, a wall to climb, a Pokemon by its
    # species, someone named after their overworld sheet ("magaow") by its words, or a name less its copy number.
    def self.event_name(ev)
      own = PokeAccess::Locator.own_name(ev)
      g = ev.character_name.to_s
      key = STOCK_LABELS[own]
      return PokeAccess::I18n.t(key) if key
      return APPLIANCES[sheet_key(ev)] if own == "Horno" && APPLIANCES[sheet_key(ev)]
      return PokeAccess::I18n.t(:ib_climb_wall) if g.empty? && climb_wall?(ev)
      return PokeAccess::Locator.sprite_species(g) if own =~ SPECIES_SHORT && g =~ /\A\d{3}/
      return sheet_named(own, ev) if own =~ /ow\z/i && own.downcase == sheet_key(ev)
      return PokeAccess::Locator.said_name($1) if own =~ ACCENTED_COPY
      nil
    end

    # Someone whose editor name is their overworld sheet's: the words declared for the sheet, else the name less "ow".
    def self.sheet_named(own, ev)
      PokeAccess::Locator::SHEET_WORDS[sheet_key(ev)] || own.sub(/ow\z/i, "")
    end

    # True when a message of the live page speaks of scaling the rock wall.
    def self.climb_wall?(ev)
      list = PokeAccess.ivar(ev, :@list)
      return false unless list.is_a?(Array)
      messages(list).any? { |m| m =~ CLIMB_TEXT }
    end

    # The words of each Show Text (101) of a command list with the lines it goes on with (401), joined by one space as
    # the game's message box joins them.
    def self.messages(list)
      out = []
      list.each do |c|
        next unless [101, 401].include?(c.code)
        text = PokeAccess::Util.utf8(c.parameters[0].to_s)
        if c.code == 101 || out.empty?
          out.push(text)
        else
          out[-1] = "#{out[-1].chomp(" ")} #{text}"
        end
      end
      out
    end

    # True for an event that shows a thing rather than someone, or an appliance of the Rotom house.
    def self.object?(ev)
      key = sheet_key(ev)
      OBJECT_SHEETS.include?(key) || (APPLIANCES.key?(key) && PokeAccess::Locator.own_name(ev) == "Horno")
    end

    # True for smoke the player walks through that does nothing: drawn, not listed.
    def self.hidden?(ev)
      return false unless sheet_key(ev) == "humo" && (ev.through rescue false)
      list = PokeAccess.ivar(ev, :@list)
      !list.is_a?(Array) || list.all? { |c| c.code == 0 }
    end

    # A gatehouse said by the place its map hangs from in the editor; any other name as it is.
    def self.map_name(name, map_id)
      return name unless name == GATEHOUSE
      info = mapinfos[map_id]
      above = info ? mapinfos[info.parent_id.to_i] : nil
      return name if above.nil? || PokeAccess::Util.utf8(above.name.to_s) == GATEHOUSE
      PokeAccess::I18n.t(:ib_gatehouse, :place => PokeAccess::Locator.map_name(info.parent_id.to_i))
    end

    # The game's MapInfos, read once.
    def self.mapinfos
      @mapinfos ||= (PokeAccess::Locator.load_mapinfos || {})
    end
  end
end

PokeAccess::Game.define("iberia") do
  sheet_names(
    "a" => "anciano", "aa" => "anciana", "c" => "señor", "ca" => "señora", "j" => "chico", "ja" => "chica",
    "nino" => "niño", "nina" => "niña", "crop" => "chico", "caídos" => "chico", "vancleef" => "joven",
    "refugee" => "hombre", "ing" => "hombre con gafas", "mal" => "hombre musculoso", "dp_man_" => "obrero",
    "ma" => "camarera", "enf" => "enfermera", "cient" => "científico", "cienta" => "científica", "com" => "comerciante",
    "cropa" => "dependienta", "guirip" => "guiri playero", "sanfermin" => "mozo de San Fermín",
    "torero2ow" => "torero", "felix" => "Profesor Félix", "sofia" => "Sofía", "rosaliaow" => "Rosalía",
    "caelisow" => "Mens", "ignisow" => "Ánima", "terraow" => "Corpore", "logio" => "miembro Logia",
    "gavioto" => "recluta Gaviota", "gaviota" => "recluta Gaviota", "gaviotosurf" => "recluta Gaviota",
    "gaviotasurf" => "recluta Gaviota", "talanto" => "recluta Talante", "talanta" => "recluta Talante",
    "imparaplaow" => "recluta Imparapla", "imparaplaaow" => "recluta Imparapla",
    "imparaplosurf" => "recluta Imparapla", "imparaplasurf" => "recluta Imparapla", "rajoysurf" => "Rajoy",
    "puigsurf" => "Puig", "magaow" => "Magan", "raulow" => "Raúl", "door" => "puerta", "palancas" => "palanca",
    "quagsirestatua" => "estatua de Quagsire"
  )
  override("PokeAccess::Locator", :placeholder_name?) do |_mod, original, args|
    PokeAccess::IberiaNaming.filler?(args[0]) ? true : original.call
  end
  override("PokeAccess::Locator", :map_name) do |_mod, original, args|
    PokeAccess::IberiaNaming.map_name(original.call, args[0])
  end
  event_name { |ev| PokeAccess::IberiaNaming.event_name(ev) }
  event_category(:objects) { |ev| PokeAccess::IberiaNaming.object?(ev) }
  event_hidden { |ev| PokeAccess::IberiaNaming.hidden?(ev) }
end
