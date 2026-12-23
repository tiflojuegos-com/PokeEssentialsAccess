# Solar Light's events by who or what a sighted player sees: its editor names are notes for its mappers ("Man needs a
# doctor", "TM95 (Snarl)", "Keira Soltree outside 2"), and a scene's character stands in a map once for each scene.
module PokeAccess
  module SolarNaming
    # The characters with a sheet of their own, by the name the game's dialogue gives them; a symbol is a text key.
    CHARACTERS = {
      "BWKeira" => "Keira", "BWRodney" => "Rodney", "BWRick" => "Rick", "BWProffNew" => :solar_pinewood, "BWMomCole" => "Mom",
      "BWMomElla" => "Keira's Mom", "BWMomRodney" => "Rodney's Mom", "BWMomRick" => "Rick's Mom", "BWDadRick" => "Rick's Dad",
      "BWLeaderDonna" => "Donna", "BWLeaderElectra" => "Electra", "BWLeaderDamon" => "Damon", "BWLeaderDustin" => "Dustin",
      "BWLeaderEmber" => "Amber", "BWLeaderWade" => "Wade", "BWLeaderMisty" => "Misty", "BWLeaderBailey" => "Bailey",
      "BWLeaderAlice" => "Alice", "BWEliteRocco" => "Rocco", "BWEliteNora" => "Nora", "BWElitePrudence" => "Fayette",
      "BWEliteRex" => "Rex", "BWLunarDerek" => "Derek", "BWLunarMarcus" => "Marcus", "BWLunarScarlett" => "Scarlett",
      "BWSolarStarla" => "Starla", "BWSolarGloria" => "Gloria", "BWSolarBright" => "Brite", "BWLooker" => "Looker",
      "BWCastellanLizzy" => "Lizzy", "BWLighthousekeeperBeacon" => "Beacon", "BWBurt" => "Burt",
      "PKMNLunaro" => "Lunaro", "PKMNSolaran" => "Solaran", "PKMNCellance" => "Cellance", "PKMNCryodro" => "Cryodro",
      "PkMnCorrine" => "Corrine"
    }
    # What the sheets whose file names say something else, or a pose, show.
    SHEETS = {
      "BWAssistant_male" => "Scientist", "BWAssistant_female" => "Scientist", "BW_Assistant_female" => "Scientist",
      "BWFlowerHair" => "Lady", "BWAomalady" => "Aromalady", "BWGateway_male" => "Gateway Man",
      "BWGateway_female" => "Gateway Woman", "BWBreader_male" => "Breeder male", "BWBreader_female" => "Breeder female",
      "BWLunar_male" => "Team Lunar Grunt", "BWLunar_female" => "Team Lunar Grunt", "BWSolar_male" => "Team Solar Grunt",
      "BWSolar_female" => "Team Solar Grunt", "BWAceTrainer_Male_Snow" => "Ace Trainer Male",
      "BWAceTrainer_Female_Snow" => "Ace Trainer Female", "BWSkier_Male_standing" => "Skier Male",
      "BWSkier_Female_standing" => "Skier Female", "BWBoarder" => "Snowboarder", "BWBoarder_standing" => "Snowboarder",
      "BWWorker_ice" => "Worker", "BWCarYellow" => "Taxi", "BWCarGrey" => "Car", "BWPokeball" => "Poké Ball",
      "DragonEggs" => "Dragon egg", "Flowers_Moving" => "Flower", "brunnen" => :rea_ev_fountain, "SolarLunarGate" => :solar_gate
    }
    # The editor names that say who a townsperson is or what they do, kept as they are (lower case); any other on a
    # person's sheet is a note.
    KEPT = Regexp.new('\A(?:nurse|dad|sammy|sally|lex|clancy|taxi driver buck|backpacker raina|schoolkid (?:toby|susie|rayna)|mr\. bella|' \
                      'rancher mulch|password pat|abram\'s son|rodney\'s (?:sister|dad)|daycare lady|day care man|' \
                      'move (?:relearner|deleter)|name rater|fossil reviver|bike shop man|announcer|moderator|receptionist|' \
                      'assistant|zerobreaker|evgenii|buttjuice|pseico|trainercord|tao|sola|tyrant|auriol|watertrainer|ghost man)\z',
                      Regexp::IGNORECASE)
    # Editor names told as the game's own lines say them.
    REWORDED = { "sallys dad" => "Sally's Dad", "burts daughter" => "Burt's Daughter", "sammys daughter" => "Sammy's Daughter",
                 "player's dad" => "Dad", "player's mom" => "Mom", "spectator" => "Spectator", "ghost man after league" => "Ghost Man" }
    # A copy's letter and a tutor's colour, left out of a name before it is looked up.
    COPY_NOTE = /\s+(?:\([A-Z][a-z]+\)|[A-D]|\d+)\s*\z/
    TUTOR = /\Amove tutor\b/i
    # The sheets of a Pokemon by its number, and those of the balls and boxes on the ground.
    NUMBERED = /\A\d{3}s?\z/
    BALLS = /\ABW(?:Objects|Pokeball)\z/
    # The sheets of things the editor keeps among the people's.
    THINGS = /\A(?:BW(?:Objects|Pokeball|Car\w+|Computer|Switches)|DragonEggs|Flowers_Moving2|brunnen|SolarLunarGate)\z/
    # A scene's copy of a thing, moved to another place.
    MOVED = /\s+new pos\z/i
    # The balls on a Pokemon Centre's healing machine, drawn while the nurse heals.
    HEALING_BALLS = /\Apokeballs\dto\d\z/
    # What an unseen event's editor name says it is, by the text key of the thing the map draws there.
    DRAWN = [[/\A(?:garbage|trash|rubbish ?bin)\z/i, :loc_sign_bin], [/\Aegg choosing \d\z/i, :pty_egg],
             [/\A(?:block|choose baawool block|sario event start)\z/i, :loc_scene_trigger]]
    # The unseen events' editor names that are notes: signs, which core reads by their text, and what a scene does.
    UNSEEN_NOTE = /\bsigns?\d*\z|\Asign gym\z|\bsing\z|\Aserpentinesign\z|\A(?:model|stuff)\z|\bevent\z|\bregular\z|\bchanger\z|\Agirl\z|\Arodney start\z|\Abatte leaders\z/i
    VENDING = /\AIt's a vending machine/

    # An editor name as said: a trainer's mark stays; a character's sheet gives their name, a Pokemon's its species and
    # a ball on the ground its item, both left to core; a townsperson keeps the names of KEPT; an unseen event loses a
    # note, and a thing the editor named as its sheet goes by the word for the sheet.
    def self.own_name(name, ev)
      return name if PokeAccess::Locator.trainer_named?(name)
      sheet = ev.character_name.to_s
      return name =~ UNSEEN_NOTE ? "" : name if sheet.empty?
      return character(sheet) if CHARACTERS.key?(sheet)
      return "" if sheet =~ NUMBERED || (sheet =~ BALLS && PokeAccess::Locator.item_ball?(ev))
      return "" if sheet =~ /\ABWCar/ || name == sheet
      return name.sub(MOVED, "") unless sheet =~ /\ABW_?[A-Z]/ && sheet !~ THINGS
      townsperson(name)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      name
    end

    # The name of a character by their sheet.
    def self.character(sheet)
      name = CHARACTERS[sheet]
      name.is_a?(Symbol) ? PokeAccess::I18n.t(name) : name
    end

    # A townsperson's editor name where it says who they are, else an empty one, so that their sheet says it.
    def self.townsperson(name)
      bare = name.sub(COPY_NOTE, "").strip
      return PokeAccess::I18n.t(:ap_ev_move_tutor) if bare =~ TUTOR
      REWORDED[bare.downcase] || (bare =~ KEPT ? bare : "")
    end

    # The name of an unseen event the map or its line tells: the thing drawn there, a vending machine, or whoever answers
    # from the other side of a counter, by their portrait; nil for any other.
    def self.unseen_name(ev)
      return nil unless ev.character_name.to_s.empty? && !PokeAccess::Locator.transfer_event?(ev)
      raw = PokeAccess::Util.utf8(ev.name.to_s)
      drawn = DRAWN.find { |re, _key| raw =~ re }
      return PokeAccess::I18n.t(drawn[1]) if drawn
      text = first_line(ev)
      return PokeAccess::I18n.t(:loc_sign_vending) if text =~ VENDING
      return nil unless PokeAccess.ivar(ev, :@trigger) == 0 && text =~ PokeAccess::SolarFaces::CODE
      PokeAccess::Locator.placeholder_name?(PokeAccess::Locator.own_name(ev)) ? PokeAccess::SolarFaces.name_of($1) : nil
    end

    # An apricorn plant with what it shows: the tree the map starts with, ready to pick, or what the player planted there as
    # it grows; nil for any other event.
    def self.apricorn(ev)
      return nil unless ev.name.to_s == "ApricornPlant"
      name = PokeAccess::Locator.said_name("ApricornPlant")
      return name + PokeAccess::Berry.state_suffix(ev) unless ev.character_name.to_s =~ /\Aapricorntree\d/ && ev.variable.nil?
      [name, PokeAccess::I18n.t(:berry_ready), PokeAccess::Berry.berry_name(ev.character_name[/\d+/].to_i)].compact.join(", ")
    end

    # The first message of an event's live page, or an empty text.
    def self.first_line(ev)
      list = PokeAccess.ivar(ev, :@list)
      row = list.is_a?(Array) ? list.find { |c| c.code == 101 } : nil
      row ? PokeAccess::Util.utf8(row.parameters[0].to_s) : ""
    end

  end
end

PokeAccess::Game.define("solarlight") do
  naming = PokeAccess::SolarNaming
  sheet_names(naming::SHEETS)

  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::SolarNaming.own_name(original.call, args[0])
  end

  event_name { |ev| naming.apricorn(ev) || naming.unseen_name(ev) }
  event_category(:objects) { |ev| ev.name == "ApricornPlant" || ev.character_name.to_s =~ naming::THINGS ? true : false }
  event_hidden { |ev| ev.character_name.to_s =~ naming::HEALING_BALLS ? true : false }

  # The three balls on the laboratory's table, each opening the starters' screen.
  name_event("Poké Ball", :map => 4, :event => [2, 12, 13], :sprite => "")
  # Items unseen on a tile of their own, and items in a bin.
  name_event(:loc_hidden_item, :map => 196, :event => [27, 31], :sprite => "")
  name_event(:loc_hidden_item, :map => 225, :event => 26, :sprite => "")
  [[70, 10], [143, 5], [161, 7]].each { |map, id| name_event(:loc_sign_bin, :map => map, :event => id, :sprite => "") }

  # The shadows the three legendaries cast on the ground in Sario Town's showdown (map 270), a frame of a skier's sheet.
  event_hidden { |ev| ev.name.to_s =~ /\A[A-Z][a-z]+ shadow\z/ && ev.character_name.to_s == "BWSkier_Male_standing" }

  # Leftovers of the mappers' tests, which change nothing anyone sees or cut to the credits.
  event_hidden { |ev| [[3, 6], [193, 53], [285, 18]].include?([PokeAccess.ivar(ev, :@map_id) || $game_map.map_id, ev.id]) }
end
