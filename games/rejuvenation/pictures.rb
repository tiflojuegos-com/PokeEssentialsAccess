module PokeAccess
  # The pictures Rejuvenation's events show with something to tell: the tutorials painted in pictures (Zygarde's in
  # Map637 and Map678, Fields' in Map304 and Map079, the Ruthless and Prism reports in Map055 and Map008), the bars
  # painted as pictures (the ??? health bar of Map671, Spacea and Tiempa's in the Game Show, Map478, and the motivation
  # bar of Map420), the choices painted side by side (Map053, Map420, Map441, Map461, Map637 and Map668), the up arrow the
  # hold-up sequences show and what RejuvWritten transcribes. A sheet's page is told by the cell the event shifts it to;
  # each is said once while the event keeps showing it, a page cutting the one before.
  module RejuvPictures
    ZYGARDE_3 = "Zygarde's stats and abilities depend on its host's capabilities. Zygarde has one additional core " \
                "allocated to the highest base stat of its host. HP 1. Attack 96. Defense 78. Sp. Atk 78. Sp. Def 78. " \
                "Speed 78. You can increase stats by inserting more Zygarde Cores into your desired stat. The increase " \
                "in stat, however, is dependent on ability!"
    ZYGARDE_4 = "Zygarde's Type can be any combination its host can manage as long as one Type comes from each Pokemon. " \
                "Dragon, Bug. Wonder Guard. +6. By default, Zygarde's ability will be Aura Break, but this can be " \
                "changed as well. But remember, its total increase to stats is dependent on its ability! Ground, Fire. " \
                "Aura Break. +16."

    # Picture name, x and y as the event shows it => the page's text, transcribed.
    PAGES = {
      ["tutorial_zygarde", 0, 0] => "Zygarde has awakened to a new form that only you can wield! The Opportunity " \
                                    "gathered has come together into something that has the power to change fate.",
      ["tutorial_zygarde", -512, 0] => "Using the Z-Splicers, you can change any Pokemon at your disposal into " \
                                       "Zygarde's new Phoenix form. \"The true death of Opportunity is the refusal " \
                                       "of its invitation.\"",
      ["tutorial_zygarde", -1024, 0] => ZYGARDE_3,
      ["tutorial_zygarde", -1536, 0] => ZYGARDE_4,
      ["tutorial_zygarde", 0, -384] => "Zygarde has bent itself to your will. Devour Maria. Devour M2. Devour the " \
                                       "excess.",
      ["tutorial_zygarde", -512, -384] => "Using the Z-Splicers, you can change any Pokemon at your disposal into " \
                                          "Zygarde's new Hellhound form. \"Become devoured. Your Opportunity will " \
                                          "become theirs.\"",
      ["tutorial_zygarde", -1024, -384] => ZYGARDE_3,
      ["tutorial_zygarde", -1536, -384] => ZYGARDE_4,
      ["PrologueSong", 0, 0] => "Oh, for the one, who sings for better times...",
      ["PrologueSong", -512, 0] => "Cast away your sadness!",
      ["PrologueSong", -1024, 0] => "Delve into the light...",
      ["PrologueSong", 0, -384] => "Oh, for the one, who seeks the guiding light...",
      ["PrologueSong", -512, -384] => "The era of hate is fading!",
      ["PrologueSong", -1024, -384] => "So long, farewell... The Angels will sing...",
      ["PrologueSong", 0, -768] => "\"Bask in our light!\"",
      ["PrologueSong", -512, -768] => "So long, farewell... To our suffer and pain...",
      ["PrologueSong", -1024, -768] => "And we all shall bathe in God's light!",
      ["v14VitusStorm", -512, -384] => "Nim, Goddess of the Moon",
      ["tutorial_fields", 0, 0] => "Field Effects! Trainers in Aevium are accustomed to using their environment to " \
                                   "their advantage! Fields have the power to empower (or depower) certain moves and " \
                                   "abilities. Fields make themselves known by a message upon battle entry. The " \
                                   "streets are busy...",
      ["tutorial_fields", -512, 0] => "If you've missed the message, no worries! By clicking [Q] or [W], you can use " \
                                      "the inspect feature to check which field you are currently on. You can also " \
                                      "open up an in-game battle log with the [S] key by default. Machines whir in the " \
                                      "background. Round 1. Using Fields to your advantage is key to success!",
      ["tutorial_fields", -1024, 0] => "Want to know what exactly a Field does? You can gather a complete and " \
                                       "comprehensive guide on Fields by finding their data out on the overworld! Keep " \
                                       "an eye out for golden digipads out in the open. They look like this!",
      ["tutorial_fields", 0, -384] => "Changing the Field! Fields are not always permanently set! Depending on the " \
                                      "field and the move used, the field may change! This can even affect the " \
                                      "overworld as well. This is denoted by a message that plays on location entry. " \
                                      "The floor is super-charged!",
      ["tutorial_fields", -512, -384] => "Beware Overworld Hazards! Some locations have hazards. Interacting with " \
                                         "these hazards will cause you to take damage. In this case, there are " \
                                         "electrified panels that will harm you if left unattended. These panels can " \
                                         "be deactivated! Changing the location's field in this room should do the " \
                                         "trick... How to do that? Perhaps there's information on this field " \
                                         "somewhere nearby...",
      ["tutorial_ruthless", 0, 0] => "Report 2. Prism Pokemon are an aggressive type of Pokemon that can be found in " \
                                     "the wild. They are identified by their colorful aura. When found, DO NOT " \
                                     "APPROACH unless prepared! These guys can be tough to handle! Melia",
      ["tutorial_ruthless1", 0, 0] => "Report 2. When fought in battle, these Pokemon activate the aura that " \
                                      "surrounds them. As a result, their stats are raised. Oddly enough, when caught, " \
                                      "they can be found holding an object called a \"Black Prism\". Is there a " \
                                      "connection? Melia",
      ["tutorial_ruthless2", 0, 0] => "Report 1. Ruthless Pokemon are true to their name! They're aggressive and " \
                                      "stronger than normal Pokemon! There are a couple things you have to keep in " \
                                      "mind when you run into a Ruthless Pokemon... Melia",
      ["tutorial_ruthless3", 0, 0] => "Report 1. Shields: When HP drops to 0, a shield is broken. When all shields " \
                                      "are broken, you can faint it for good! But be careful! Strange effects can " \
                                      "happen when a shield breaks! Such as a type change! Active Shield. Non Active. " \
                                      "Types. Melia",
      ["tutorial_ruthless4", 0, 0] => "Report 1. Reported Shield Break Phenomenons: Field Alterations, Ability & " \
                                      "Moveset alterations, Ruthless Pokemon can call for help! Weather can sometimes " \
                                      "be altered! etc. Melia"
    }

    # The keys the Fields tutorial paints, and the buttons they stand for.
    FIELD_KEYS = { "Q" => :l, "W" => :r, "S" => :y }

    # The ??? health bar (v14ZedHealth): its four cells, full to one segment, by the x the event shifts it to.
    ZED_BAR = "v14ZedHealth"
    # Its label as painted: "???", said with the word for unknown (DexEntry.unknown_marks).
    ZED_LABEL = "???"
    ZED_CELLS = { 0 => 4, -512 => 3, -1024 => 2, -1536 => 1 }

    # Spacea and Tiempa's bar in the Game Show: each picture's fill, in percent; the red flash of a hit is not one.
    GAME_SHOW_NAMES = %w[Spacea Tiempa]
    GAME_SHOW_BARS = { "V13Healthbar" => 100, "V13Healthbar_1" => 38, "V13Healthbar_3" => 0 }

    # The motivation bar fills in four pictures, then flashes the fifth, which paints its only words.
    MOTIVATION_START = "MotivationBar1"
    MOTIVATION_MAX = "MotivationBar5"
    MOTIVATION_TEXT = "Motivation maxed!!!"

    # The up arrow shown while an event counts the frames the up key is held.
    UP_ARROW = "helpUpArrowkey"

    # The choices painted side by side: the picture with their words (the V13 one has none, so who it draws) => what each
    # says, from the left; the frame drawn round the one chosen => its place; and the chains over one shut => its place.
    PATHS = ["Path 1", "Path 2", "Path 3"]
    CHOICES = {
      "V10Choice" => ["Abandon Them", "Hand It Over"], "V13Choice" => [:rj_choice_clear, :rj_choice_friends],
      "v14Choice_1" => %w[Allow Intercept], "v14Choice2_1" => ["Surrender", "Fight Back"],
      "pathways_2" => PATHS, "pathways2" => PATHS[0, 2]
    }
    CHOICE_FRAMES = { "V10Choice_2" => 0, "V10Choice_1" => 1, "V13Choice_1" => 0, "V13Choice_2" => 1, "pathways_3" => 0,
                      "pathways_4" => 1, "pathways_5" => 2, "pathways2_1" => 0, "pathways2_2" => 1 }
    CHAINS = { "pathways_7" => 1, "pathways_6" => 2 }

    # A picture on its way back past another one, a few frames long => the picture it comes from: nothing to hear again.
    PASSING = { "BlakeoryAtheneumSearch_2" => "BlakeoryAtheneumWebPage_1", "V13Monitor6" => "V13Monitor7" }
    # What is said behind what the pictures before it left being read: they follow one another too closely.
    BEHIND = /\A(?:V13Monitor[46]|PrologueSong|clapboardaction|QuestComplete_2)\z/

    # Frames without the picture after which the same one is told again.
    GAP = 20

    @last = nil
    @at = nil
    @name = nil
    @maxed = false
    @options = nil

    # What a picture tells, shown at x and y, or nil for one with nothing to tell.
    def self.text(name, x, y)
      n = name.to_s
      page = PAGES[[n, x.to_i, y.to_i]]
      return PokeAccess::KeyHints.localize(page, FIELD_KEYS) if page
      written = PokeAccess::RejuvWritten.text(n)
      return written if written
      cells = n == ZED_BAR ? ZED_CELLS[x.to_i] : nil
      return PokeAccess::I18n.t(:rj_bar_level, :bar => PokeAccess::DexEntry.unknown_marks(ZED_LABEL), :n => cells, :total => ZED_CELLS.size) if cells
      pct = GAME_SHOW_BARS[n]
      return PokeAccess::I18n.t(:rj_bar_percent, :bar => PokeAccess::I18n.t(:rj_bar_pair, :a => GAME_SHOW_NAMES[0], :b => GAME_SHOW_NAMES[1]), :pct => pct) if pct
      return PokeAccess::I18n.t(:rj_hold_up) if n == UP_ARROW
      choice(n) || motivation(n)
    end

    # A painted choice's options as it opens, or the one its frame is on; nil for any other picture. Chains drawn over one
    # after it opens are kept, and said with it.
    def self.choice(name)
      if CHOICES.key?(name)
        @options = CHOICES[name].map { |option| option.is_a?(Symbol) ? PokeAccess::I18n.t(option) : option }
        return PokeAccess::I18n.t(:rj_choice_open, :list => @options.join(", "))
      end
      return nil unless @options
      shut = CHAINS[name]
      @options[shut] = PokeAccess::I18n.t(:rj_choice_chained, :option => PATHS[shut]) if shut
      CHOICE_FRAMES.key?(name) ? @options[CHOICE_FRAMES[name]] : nil
    end

    # The motivation bar's words the first time it maxes out in a filling; a new filling starts with its first picture.
    def self.motivation(name)
      @maxed = false if name == MOTIVATION_START
      return nil unless name == MOTIVATION_MAX && !@maxed
      @maxed = true
      MOTIVATION_TEXT
    end

    # Says a picture just shown, cutting in unless it is one of BEHIND, and not when the event is showing the same one
    # again or only passes by it. A transcribed one is the same wherever it is shown.
    # param x, y where the picture is shown
    def self.shown(name, x, y)
      n = name.to_s
      key = [n, PokeAccess::RejuvWritten.text(n) ? nil : [x.to_i, y.to_i]]
      now = (Graphics.frame_count rescue 0)
      fresh = @at.nil? || now - @at > GAP
      before = @name
      @at = now
      @name = n
      return if (key == @last && !fresh) || (before && PASSING[n] == before)
      t = text(name, x, y)
      return unless t
      @last = key
      PokeAccess.speak(t, n !~ BEHIND)
    end

    # Forgets the last picture told, the choice open and the motivation reached, on a map change (Caches).
    def self.reset
      @last = nil
      @at = nil
      @name = nil
      @maxed = false
      @options = nil
    end
  end
end

PokeAccess::Caches.register(:rejuv_pictures) { PokeAccess::RejuvPictures.reset }

PokeAccess::Game.define("rejuvenation") do
  on_picture { |name, args| PokeAccess::RejuvPictures.shown(name, args[2], args[3]) }
end
