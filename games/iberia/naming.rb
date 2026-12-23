# Iberia's names for the locator. Its mappers leave codes (b1, gg10, q3) and Essentials' English labels as editor names,
# draw generic people on sheets named by a letter or two (a, ja, ca2); lights, candles, smoke, cones, levers and statues
# stand on person sheets. In the tables a string is a name or a class as the game writes it, and a key the mod's own word.
module PokeAccess
  module IberiaNaming
    # Editor names that only number copies: one or two letters and a number.
    CODE = /\A[a-z]{1,2}\d{1,2}\z/i
    # Essentials' stock labels that name no one in the game's language, said by text or sheet instead.
    STOCK_FILLER = /\A(?:Fossil reviver|Trader - Basic|Lottery|Door|Dr Footstep)\z/
    # Essentials' stock labels of a service, as the game's own dialogue calls it.
    STOCK_LABELS = { "Day Care Lady" => :ib_daycare_lady, "Day Care Man" => :ib_daycare_man,
                     "Move Deleter" => :ib_move_deleter, "Move Relearner" => :ib_move_relearner,
                     "Move Tutor" => :ap_ev_move_tutor }
    # The appliances of the Rotom house (map 229), all named "Horno" in the editor, by their sheets.
    APPLIANCES = { "microondas" => :deso_rotom_microwave, "ventilador" => :arm_n_fan, "lavadora" => :deso_rotom_washer,
                   "nevera" => :rea_ev_fridge, "cortacesped" => :deso_rotom_mower }
    # Sheets that show a thing, filed as objects: lights, candles, smoke, cones, levers and the Quagsire statues.
    OBJECT_SHEETS = %w[luz vela humo cono palancas quagsirestatua]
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

    # The name of a service under a stock label, an appliance of the Rotom house, or a name less its copy number.
    def self.event_name(ev)
      own = PokeAccess::Locator.own_name(ev)
      key = STOCK_LABELS[own]
      return PokeAccess::I18n.t(key) if key
      return PokeAccess::I18n.t(APPLIANCES[sheet_key(ev)]) if own == "Horno" && APPLIANCES[sheet_key(ev)]
      return PokeAccess::Locator.said_name($1) if own =~ ACCENTED_COPY
      nil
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
  end
end

PokeAccess::Game.define("iberia") do
  sheet_names(
    "a" => :zn_old_man, "aa" => :zn_old_woman, "c" => :ib_gentleman, "ca" => :ib_lady, "j" => :loc_look_boy,
    "ja" => :loc_look_girl, "nino" => :zn_boy, "nina" => :zn_girl, "crop" => :loc_look_boy, "caídos" => :loc_look_boy,
    "vancleef" => :ib_youth, "refugee" => :zn_man, "ing" => :ib_man_glasses, "mal" => :ib_man_muscular,
    "dp_man_" => :zn_worker, "ma" => :if_ka_waitress, "enf" => :zn_nurse, "cient" => "científico",
    "cienta" => "científica", "com" => :ib_merchant, "cropa" => :ib_shop_clerk, "guirip" => "guiri playero",
    "sanfermin" => :ib_san_fermin,
    "torero2ow" => "torero", "felix" => "Profesor Félix", "sofia" => "Sofía", "rosaliaow" => "Rosalía",
    "caelisow" => "Mens", "ignisow" => "Ánima", "terraow" => "Corpore", "logio" => "miembro Logia",
    "gavioto" => "recluta Gaviota", "gaviota" => "recluta Gaviota", "gaviotosurf" => "recluta Gaviota",
    "gaviotasurf" => "recluta Gaviota", "talanto" => "recluta Talante", "talanta" => "recluta Talante",
    "imparaplaow" => "recluta Imparapla", "imparaplaaow" => "recluta Imparapla",
    "imparaplosurf" => "recluta Imparapla", "imparaplasurf" => "recluta Imparapla", "rajoysurf" => "Rajoy",
    "puigsurf" => "Puig", "magaow" => "Magan", "raulow" => "Raúl", "door" => :rea_ev_door, "palancas" => :loc_lever,
    "quagsirestatua" => :ib_barcelona_statue
  )
  override("PokeAccess::Locator", :placeholder_name?) do |_mod, original, args|
    PokeAccess::IberiaNaming.filler?(args[0]) ? true : original.call
  end
  event_name { |ev| PokeAccess::IberiaNaming.event_name(ev) }
  event_category(:objects) { |ev| PokeAccess::IberiaNaming.object?(ev) }
  event_hidden { |ev| PokeAccess::IberiaNaming.hidden?(ev) }
end
