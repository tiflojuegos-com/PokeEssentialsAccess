# Dark Horizon's editor names, said by the locator as its maps show their events. Its mapper (who writes in German) leaves
# notes on people ("npcForscher", "Fiona_PostGame", "Störer2"), copied names on Pokemon ("Lotad" on a Voltorb) and one name
# ("HeartScale") on every item drawn on the floor; its healing machines, piers and motorbikes have no name at all.
module PokeAccess
  module DarkHorizonNaming
    # Notes after a name: a copy number, the page of the story it is for, where it stands.
    COPY_NOTE = /(?:[\s_]+(?:\d+|post\s?g(?:ame)?|repair|done|enemy|event|after\s?event))+\z/i
    # Notes that name nobody: the sheet says who they are.
    NOBODY = Regexp.new('\A(?:.*npc.*|mart|guard(?:left|right)|wissenschaftler.*|forscher|st\S{1,2}rer|empfangskomitee|colosseumgegner|' \
                        'cueball[\s_]wache|trainer[\s_]sailor|cipher[\s_][mf].*|cipher(?:grunt|blue|red|green).*|peon[\s_].*|' \
                        'ranger[\s_]?(?:[mf]|boss|door\d*).*|convrang|boss[\s_]evil|area[\s_]boss|gr(?:ass|een)head|hunterm|' \
                        '(?:shadowdoc|scientist|worker)[\s_](?:event|guard))\d*\z', Regexp::IGNORECASE)
    # Names the maps' own dialogue spells another way.
    SPELLED = { "MirorB" => "Miror B.", "MirorB." => "Miror B.", "Miror B" => "Miror B.", "Willi" => "Willie",
                "Escade" => "Es Cade", "champ Voss" => "Voss" }
    # The friends the editor names once per scene ("Fiona_HQ", "Zac_Boss").
    FRIEND = /\A(Fiona|Cody|Zac)_\w+\z/
    # A door's own notes ("DoorWLamp4", "Door_Sauerstoffanzeige"), but for the lamps over one.
    DOOR_NOTE = /\ADoor(?!light)[A-Z_]/i
    # An exit's arrow, whose page without it is the door still locked (shut_arrow?).
    ARROW = "ExitArrow"
    # Things the editor numbers or glues to a note.
    THINGS = { "worldmap" => "", "shield" => "", "RespecTable" => "", "WindMillSmall" => "Windmill", "WindMillBig" => "Windmill" }
    # A prison guard's sheet, which some of the game's own people wear as a disguise.
    GUARD_SHEET = /\AnpcPrison(?:Guard|Officier)/
    # The rival's sheets, one per sex.
    RIVAL_SHEET = /\Aplayer(?:Male|Female)\z/
    DOWNED_SHEET = /\Aplayer(?:Male|Female)_down\z/
    # A Pokemon's sheet: its national number, then a pose.
    POKEMON_SHEET = /\A(\d{3})(?:_\w+)?\z/
    # The sheets of things drawn on the map, none of them a person's.
    THING_SHEET = /\A(?:SupportChar(?!5\z)\d*|Visuals\w*|WindMill\w*|Smoke|\d{3}_\w+)\z/
    # The sheets where each figure is an item lying on the floor, and those of the lamps over the doors.
    ITEM_SHEETS = %w[SupportChar2 SupportChar3]
    LAMP_SHEET = "SupportChar2"
    CHEST_SHEET = "ObjectChest"
    # The things with no command of their own, by sheet.
    SHOWN = { "SupportChar8" => :dh_ev_gate, "SupportChar11" => :dh_pz_shelf, "SupportChar12" => :dh_pz_shelf,
              "SupportChar13" => :dh_ev_flotsam, "SupportChar14" => :dh_ev_portal, "VisualsBuildings6" => :dh_ev_wheel,
              "VisualsVehicles" => :dh_ev_motorbike, "Smoke" => :dh_ev_smoke }
    # The common events that open the world map, by boat (facing down or up) and by motorbike, and an empty bin's.
    COMMON = { 71 => :dh_ev_pier, 124 => :dh_ev_pier, 125 => :dh_ev_motorbike_map, 15 => :loc_sign_bin }
    # The calls of what the map's own tiles draw: a healing machine, a Poke Spot's feeding station, the submarine and the
    # PC of the battles with a friend.
    CALLS = [[/\bpbHealingMachine\b/, :loc_healing_machine], [/\bpbPokemonSpot\b/, :dh_ev_pokespot],
             [/\bsubmarineGallop\b/, :dh_ev_submarine], [/\bpbBattleFriend\b/, :loc_pc]]
    # The map and id of an event the editor names for someone else: the ranger its scene calls Cody.
    CODY = [80, 6]
    # The game variable that keeps the rival's name.
    RIVAL_VARIABLE = 32

    # An editor name as said: the dialogue's own spelling, less its notes; empty where it names nobody, for anyone drawn
    # in a prison guard's uniform and for an arrow that does not show.
    # param sheet the event's sheet
    def self.own_name(name, sheet)
      n = name.to_s
      return SPELLED[n] if SPELLED.key?(n)
      return THINGS[n] if THINGS.key?(n)
      return "Door" if n =~ DOOR_NOTE
      return "" if sheet =~ GUARD_SHEET || (n == ARROW && sheet.to_s.empty?)
      return $1 if n =~ FRIEND
      short = n.sub(COPY_NOTE, "")
      return "" if short =~ NOBODY
      SPELLED[short] || short
    end

    # True for a door drawn on the map's tiles whose arrow does not show yet, as nobody has unlocked it; one read as a sign
    # stays a sign.
    def self.shut_arrow?(ev)
      ev.name.to_s == ARROW && ev.character_name.to_s.empty? && !PokeAccess::Locator.transfers?(ev) &&
        !PokeAccess::Locator.sign_event?(ev)
    end

    # The name a rule of this game gives an event, or nil: what it shows without a word of the editor's.
    def self.event_name(ev)
      return nil if PokeAccess::Puzzles.piece_name(ev)
      return PokeAccess::I18n.t(:loc_sign_bin) if bin?(ev)
      sheet = ev.character_name.to_s
      sheet.empty? ? unseen_name(ev) : sheet_name(ev, sheet)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # What the map's own tiles draw where an event has no sheet, by what its page calls (CALLS, COMMON), or a page of the
    # journal; nil for anything else.
    def self.unseen_name(ev)
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array)
      calls = PokeAccess::Locator.script_calls(list)
      known = CALLS.find { |re, _key| calls.any? { |s| s =~ re } }
      return PokeAccess::I18n.t(known[1]) if known
      common = list.find { |c| c.code == PokeAccess::EventPages::COMMON_EVENT && COMMON.key?(c.parameters[0]) }
      return PokeAccess::I18n.t(COMMON[common.parameters[0]]) if common
      PokeAccess::Locator.own_name(ev) =~ /\ANote\b/ ? PokeAccess::I18n.t(:dh_pz_journal_page) : nil
    end

    # What a sheet shows: a Pokemon's species, the rival or the player by the name the game gives them, an item on the
    # floor by the one it gives, a lamp by its colour, a thing by its figure; nil for anyone else.
    def self.sheet_name(ev, sheet)
      return "Cody" if [($game_map.map_id rescue nil), ev.id] == CODY
      return species_name(sheet) if sheet =~ POKEMON_SHEET
      return person_name(($game_variables[RIVAL_VARIABLE] rescue nil)) || "Rival" if sheet =~ RIVAL_SHEET
      if sheet =~ DOWNED_SHEET
        return person_name(($PokemonGlobal.playerOriginalName rescue nil)) || PokeAccess::I18n.t(:loc_person)
      end
      return chest_name(ev) if sheet == CHEST_SHEET
      lamp = lamp_name(ev, sheet)
      return lamp if lamp
      item = floor_item(ev, sheet)
      return PokeAccess::I18n.t(:loc_object_named, :name => item) if item
      return PokeAccess::I18n.t(figure(ev) == [2, 2] ? :dh_ev_dome : :dh_ev_machine) if sheet == "SupportChar10"
      SHOWN[sheet] ? PokeAccess::I18n.t(SHOWN[sheet]) : nil
    end

    # The species a Pokemon's sheet shows, its pose left out ("278_sitting"), or nil.
    def self.species_name(sheet)
      PokeAccess::Locator.sprite_species(sheet) || posed_species(sheet)
    end

    # The species of a sheet with a pose, by its national number, or nil.
    def self.posed_species(sheet)
      id = PokeAccess::Data.optional(:national_species, sheet[POKEMON_SHEET, 1].to_i)
      nm = id ? PokeAccess::Data.species_name(id).to_s : ""
      nm.empty? ? nil : nm
    end

    # A chest, closed or, on any figure but the first, open.
    def self.chest_name(ev)
      state = figure(ev)[1] == 0 ? :loc_container_closed : :loc_container_open
      "#{PokeAccess::I18n.t(:loc_chest)}, #{PokeAccess::I18n.t(state)}"
    end

    # A name the player typed, or nil.
    def self.person_name(value)
      value.is_a?(String) && !value.strip.empty? ? value : nil
    end

    # The [direction, pattern] of the figure an event's page draws from its sheet.
    def self.figure(ev)
      g = (PokeAccess.ivar(ev, :@page).graphic rescue nil)
      g ? [(g.direction rescue 2), (g.pattern rescue 0)] : [2, 0]
    end

    # The lamp over a door, by the colour it is drawn in, red while the door is shut and green once it opens; nil for
    # another figure.
    def self.lamp_name(ev, sheet)
      return nil unless sheet == LAMP_SHEET
      dir, pattern = figure(ev)
      return nil unless dir != 2 && pattern < 2
      PokeAccess::I18n.t(pattern == 0 ? :dh_ev_lamp_red : :dh_ev_lamp_green)
    end

    # The item a figure on the floor gives, which it is drawn as, or nil.
    def self.floor_item(ev, sheet)
      return nil unless ITEM_SHEETS.include?(sheet)
      call = PokeAccess::Locator.script_calls(PokeAccess.ivar(ev, :@list) || []).find { |s| s =~ GIVEN }
      call ? PokeAccess::Data.item_name(call[GIVEN, 1].to_sym) : nil
    end
    GIVEN = /\bpb(?:ReceiveItem|GetKeyItem|ItemBall)\s*\(\s*:(\w+)/

    # Whether an event is one of the maps' bins.
    def self.bin?(ev)
      ev.name.to_s =~ /\ABin\b/ ? true : false
    end

    # What a bin still holding something shows over it, or nil.
    def self.bin_mark(ev)
      bin?(ev) && !ev.character_name.to_s.empty? ? PokeAccess::I18n.t(:dh_ev_bin_full) : nil
    end
  end
end

PokeAccess::Game.define("darkhorizon") do
  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::DarkHorizonNaming.own_name(original.call, args[0].character_name.to_s)
  end
  [:transfer_event?, :locked_door?].each do |asked|
    override("PokeAccess::Locator", asked) do |_mod, original, args|
      original.call || PokeAccess::DarkHorizonNaming.shut_arrow?(args[0])
    end
  end
  event_name { |ev| PokeAccess::DarkHorizonNaming.event_name(ev) }
  event_category(:objects) { |ev| ev.character_name.to_s =~ PokeAccess::DarkHorizonNaming::THING_SHEET }
  name_mark { |ev| PokeAccess::DarkHorizonNaming.bin_mark(ev) }

  [167, 173].each { |map| name_event(:dh_ev_lift, :map => map, :event => 2, :when => lambda { |ev| ev.name == "GuardLeft" }) }
  sheet_names("npcRangerBuddy" => "Cody", "npcGatekeeperBlue" => "Gatekeeper", "npcGatekeeperGreen" => "Gatekeeper",
              "npcGatekeeperPurple" => "Gatekeeper", "npcGatekeeperRed" => "Gatekeeper",
              "npcPrisonGuardDown" => "Prison Guard", "npcPrisonOfficier" => "Prison Officer",
              "npcNurseTenebris" => "Nurse", "npcTMVendor" => "TM Vendor", "npcBartenderWateringhole" => "Bartender",
              "npcBartenderOutskirt" => "Bartender", "npcBartenderSnorlaxSip" => "Bartender",
              "trcharCipherGruntBlue" => "Cipher Grunt", "trcharCipherGruntRed" => "Cipher Grunt",
              "trcharCipherGruntGreen" => "Cipher Grunt", "trcharSailorCipher" => "Sailor",
              "trcharMirorB" => "Miror B.", "npcEviceAngry" => "Es Cade", "npcEviceIdle" => "Es Cade")
end
