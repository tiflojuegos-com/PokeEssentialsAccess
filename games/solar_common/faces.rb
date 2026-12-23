# Who speaks, by the portrait a message opens beside its text (\ff[FaceKeira]), all that tells two speakers of a scene
# apart: a line whose portrait is not the last speaker's is led by the name it goes by, ahead of where its speech bubble
# points. The one talked to, whom the player has just chosen, is not named as they open the talk, nor is a line with a
# name box.
module PokeAccess
  module SolarFaces
    CODE = /\\ff\[Face([A-Za-z0-9_]+)/i
    # The portraits their file's words do not name well: the name the game gives them, what one in a disguise passes
    # for, a text key, or nil for a disguise with no name of its own.
    NAMES = {
      "Pinewood" => :solar_pinewood, "WT" => "Champion", "TSMale" => "Team Solar",
      "TSFemale" => "Team Solar", "TLMale" => "Team Lunar", "TLFemale" => "Team Lunar", "JessieTL" => "Team Lunar",
      "JamesTL" => "Team Lunar", "JamesMrJameson" => nil, "MeowthCheetric" => nil, "BlackBelt" => "Blackbelt",
      "MrBella" => "Mr. Bella", "BreaderFemale" => "Breeder female", "BreaderMale" => "Breeder male",
      "BugCatcherMale_Policecap" => "Bug Catcher Male", "AceTrainerSnowMale" => "Ace Trainer Male",
      "AceTrainerSnowFemale" => "Ace Trainer Female", "AceTrainerSnowfemale" => "Ace Trainer Female"
    }
    # Townsfolk no one names, by what their portrait and their sheet, called alike but for the number, draw.
    TOWNSFOLK = { "Man" => :loc_look_man, "Woman" => :loc_look_woman, "RedRock" => :loc_look_woman, "Boy" => :rv_look_boy,
                  "Girl" => :rv_look_girl, "OldMan" => :loc_look_old_man, "OldWoman" => :loc_look_old_woman }
    # Someone's mother or father: "KeiraMom".
    PARENT = /\A([A-Z][a-z]+)(Mom|Dad)\z/
    @last = nil

    # The name that leads a message, or nil: none for a message with no portrait or with a name box, for the last
    # speaker going on, nor for the one talked to as they open the talk.
    def self.lead(message)
      text = message.to_s
      return nil unless text =~ CODE
      turn = [talk_event, $1]
      return nil if turn == @last
      first = @last.nil? || @last[0] != turn[0]
      @last = turn
      return nil if text =~ PokeAccess::NAME_CODES
      name = name_of(turn[1])
      return nil if name.nil? || (first && talked_to?(turn[0], name))
      where = PokeAccess.pending_head
      where.to_s.empty? ? name : "#{name}, #{where}"
    end

    # The name a portrait goes by: its own entry of NAMES, whose parent it is, or the words of its file.
    def self.name_of(face)
      if NAMES.key?(face)
        name = NAMES[face]
        return name.is_a?(Symbol) ? PokeAccess::I18n.t(name) : name
      end
      return "#{$1}'s #{$2}" if face =~ PARENT
      PokeAccess::Locator.sheet_words(face)
    end

    # The event the running map interpreter belongs to, or nil when none runs.
    def self.talk_event
      interp = pbMapInterpreter
      interp && interp.running? ? PokeAccess.ivar(interp, :@event_id) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether the talk's own event is who says the coming message, as name: the one its speech bubble marks (0, the
    # event itself) or, with no bubble, one the player started with the action button who can be the speaker.
    def self.talked_to?(talk, name)
      kind, id = bubble
      return id == talk || id == 0 if kind == 1 || kind == 2
      ev = $game_map.events[talk]
      !ev.nil? && PokeAccess.ivar(ev, :@trigger) == 0 && speaker?(ev, name)
    end

    # Whether an event can be who goes by name: a person drawn, or whom the locator says by it, as someone behind a
    # counter; not a Pokemon, a ball or a shelf another character speaks over.
    def self.speaker?(ev, name)
      PokeAccess::Locator.event_category(ev) == :people || PokeAccess::Locator.plain_name(ev) == name
    end

    # The speech bubble the message takes, as [kind, event id]: two globals in Solar Light, Game_Temp in the anime.
    def self.bubble
      return [$game_temp.speechbubble_bubble, $game_temp.speechbubble_talking] if $game_temp.respond_to?(:speechbubble_bubble)
      [$Bubble, $talkingEvent]
    end

    # Forgets who spoke once no event runs, so the next talk names its speakers again.
    def self.rest
      @last = nil if @last && talk_event.nil?
    end
  end
end

PokeAccess::Game.define("solar_common") do
  PokeAccess::SolarFaces::TOWNSFOLK.each { |look, word| sheet_names(look => word, "BW#{look}" => word) }
  message_speaker { |message| PokeAccess::SolarFaces.lead(message) }
  poll_each_frame { PokeAccess::SolarFaces.rest }
end
