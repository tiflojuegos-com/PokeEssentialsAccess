module PokeAccess
  # Beyond DX's editor names, said by the locator as the game shows their events: notes that name nobody ("Intro",
  # "Cutscene Autorun", "Text") leave an event unnamed; qualifiers after a name ("Police autorun", "Old Lady NPC",
  # "Town Map left") are dropped; the rival, the professor, the Fan Club's chairman and the contestants are said by the
  # name their own lines give them; a Pokemon that looks like something else (an item ball, a TV, a bin, a rock, the
  # rival) is said as what it looks like; the trapped people of the Tree of Pain, the elevator walls and the light
  # glows, the stock board, the Elite Four's wall and the gym's beam are said and filed as what they are.
  module BeyondNaming
    # Editor notes that stand in for a name.
    FILLER = Regexp.new('\A(?:text|event|mart|intro|.+\sintro|cutscene\sautorun|sequence\sbreak\sstop|' \
                        'arrow\scontrol|(?:item|infodump|fat|welcome)\snpc|hopsin\smeme|(?:wtf\s)?boi|blxty|' \
                        'man\scontest)\z', Regexp::IGNORECASE)
    # Notes after a name: a page that runs on its own, a helper event, an event's part.
    NOTE = /\s+(?:autorun|aux|event)\z/i
    # A thing drawn over two tiles, each half named after its side.
    SIDE = /\A(town map|cashier)\s+(?:left|right|top|bottom)\z/i
    # Generic words for someone the game names in their lines.
    SPEAKER_ROLE = /\A(?:professor|chairman|contestant \d+)\z/i
    # The sheets of things that are no person.
    OBJECT_SHEETS = %w[Stocks frlg_e4wall_big frlg_beam_animated TV]
    # Wild Pokemon that look like something the maps name elsewhere, by [map, event, editor name]: the editor name of
    # the TVs and bins they look like, so they are said as those are.
    LOOKALIKES = { [342, 1, "Rotom"] => "TV", [531, 6, "Banette"] => "Trash" }
    # Editor names that tell what the drawing does not, with its sheet => the name of what it shows.
    SHOWN = { ["Corrupt Police", "NPC 01"] => "Police", ["Fake Rocket", "trchar057"] => "Rocket",
              ["Fake Rocket", "NPC 01"] => "Police", ["Rocket", "Object ball"] => "Item" }
    # The four alike meteors around the Impact Site's rock, by the form each gives Deoxys: told with the assist.
    METEOR = /\A(?:Normal|Attack|Defense|Speed) meteor\z/
    # A script call that hands over a Pokemon, and the species it names.
    GIFT_RE = /pbAdd\w*Pokemon\w*\(\s*(?:PBSpecies::|:)?([A-Z][A-Z0-9_]*)/
    # The sheets of a decoration with nothing to do: the elevators' walls and the glows over the cities at night.
    DECOR_SHEETS = %w[elevatorwall LE]
    # An item ball's sheet.
    BALL_SHEET = "Object ball"

    # An editor name as said, less Beyond DX's notes: empty for one that names nobody, the look-alike's for a Pokemon in
    # disguise (LOOKALIKES) and what is drawn for one that tells more than that (SHOWN).
    def self.own_name(name, ev = nil)
      n = name.to_s
      look = ev ? LOOKALIKES[[PokeAccess.ivar(ev, :@map_id) || ($game_map.map_id rescue nil), ev.id, n]] : nil
      look ||= SHOWN[[n, ev.character_name.to_s]] if ev
      return look if look
      return "" if n =~ FILLER
      return $1 if n =~ SIDE
      return "Meteor" if n =~ METEOR && !PokeAccess::Puzzles.assist?
      n = n.sub(NOTE, "")
      n = $1 if n =~ /\ANPC\s+([a-z].*)\z/i
      n = $1 if n =~ /\A(.*[a-z])\s+NPC\z/i
      n
    end

    # The healing attendant outside a Pokemon Center, whom the editor names "Heal"; nil for anyone else.
    def self.attendant_name(ev)
      PokeAccess::Locator.own_name(ev) == "Heal" ? PokeAccess::I18n.t(:loc_healing_attendant) : nil
    end

    # The name someone called by a generic word gives in their own lines, or nil.
    def self.speaker_name(ev)
      return nil unless PokeAccess::Locator.own_name(ev) =~ SPEAKER_ROLE
      PokeAccess::Locator.text_speaker(ev)
    end

    # An item ball that holds a Pokemon: a gift said as an item is, by what it holds where the player has items named, else
    # as any ball with no item named; nil for another event.
    def self.ball_name(ev)
      return nil unless ev.character_name.to_s == BALL_SHEET && holds_pokemon?(ev)
      held = PokeAccess::Config.name_items ? held_pokemon(ev) : nil
      held ? PokeAccess::I18n.t(:loc_object_named, :name => held) : PokeAccess::I18n.t(:loc_object)
    end

    # True if the live page fights a wild Pokemon or hands one over.
    def self.holds_pokemon?(ev)
      PokeAccess::Locator.script_call_find(ev, [PokeAccess.ivar(ev, :@list) || []]) do |s|
        s =~ PokeAccess::Locator::WILD_SCRIPT_RE || s =~ GIFT_RE
      end ? true : false
    end

    # The Pokemon the live page hands over, as the game names it, or nil.
    def self.held_pokemon(ev)
      loc = PokeAccess::Locator
      list = [PokeAccess.ivar(ev, :@list) || []]
      loc.script_call_find(ev, list) do |s|
        key = s =~ GIFT_RE ? loc.species_key($1) : nil
        name = key ? PokeAccess::Data.species_name(key) : nil
        name && !name.to_s.strip.empty? ? name.to_s : nil
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # True for a decoration's sheet with no command on its page.
    def self.decor?(ev)
      DECOR_SHEETS.include?(ev.character_name.to_s) && !PokeAccess::Locator.has_commands?(ev)
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  stock_crowd
  rival = lambda { |ev| PokeAccess::Locator.own_name(ev) == "Rival" }
  name_event(:bdx_albert, :sprite => "trchar000", :when => rival)
  name_event(:bdx_julia, :sprite => "trchar001", :when => rival)
  name_event(:bdx_albert, :map => 301, :event => 1, :sprite => "trchar000", :editor => "Darkrai")
  name_event(:bdx_julia, :map => 301, :event => 1, :sprite => "trchar001", :editor => "Darkrai")
  name_event(:bdx_rock, :map => 307, :event => 1, :editor => "Deoxys", :when => lambda { |ev| ev.tile_id.to_i > 0 })
  name_event(:bdx_trapped, :map => 60, :event => 3..5, :editor => "NPC")
  event_name { |ev| PokeAccess::BeyondNaming.speaker_name(ev) || PokeAccess::BeyondNaming.attendant_name(ev) }
  event_name { |ev| PokeAccess::BeyondNaming.ball_name(ev) }
  event_category(:objects) { |ev| PokeAccess::BeyondNaming::OBJECT_SHEETS.include?(ev.character_name.to_s) }
  event_hidden { |ev| PokeAccess::BeyondNaming.decor?(ev) }
  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::BeyondNaming.own_name(original.call, args[0])
  end
end
