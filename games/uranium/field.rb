module PokeAccess
  # Uranium's own overlays and screens over the field: the eighth gym's tile counter, the scoreboard of Tandor's
  # championship, the Nuzlocke game over, the post-game letter, the name of the starter machine in Bamb'o's lab,
  # those of the way to Nowtoch's Gym and the Gyms' guides.
  module UraniumField
    # A trainer battle's call, capturing the name it fights the trainer under.
    BATTLE_NAME_RE = /pbTrainerBattle\(\s*(?:PBTrainers::|:)\w+\s*,\s*"([^"\\]+)"/

    # The event of each Gym's guide with no name of their own, who all share the HGSS_057 sheet, by map.
    GYM_GUIDES = { 42 => 4, 66 => 24, 69 => 144, 147 => 9 }

    # The visible starter machine in Bamb'o's lab, including its idle page.
    def self.starter_machine?(ev)
      $game_map && $game_map.map_id == 50 && ev.id == 19 && ev.character_name == "PU-PokeballMachine"
    end

    # True for a Gym's guide of GYM_GUIDES while shown.
    def self.gym_guide?(ev)
      $game_map && GYM_GUIDES[$game_map.map_id] == ev.id && ev.character_name == "HGSS_057"
    end

    # Runs a paint of the eighth gym's counter (on creation, and when the white count changes) and says the lines it
    # painted; the first, queued, with the goal that opens the door: half of the room's tiles white. Both are kept
    # for the info key (gym_text).
    def self.gym_counter(win, opening)
      ret = nil
      pairs = PokeAccess::PaintCapture.sample { ret = yield }
      return ret if (PokeAccess.ivar(win, :@overlay).disposed? rescue false)
      lines = PokeAccess::PaintCapture.lines(pairs).map { |l| unpadded(l) }
      return ret if lines.empty?
      text = PokeAccess.sentences(lines)
      goal = PokeAccess::I18n.t(:ura_gym8_goal, :n => PokeAccess.ivar(win, :@tiles).to_i / 2)
      whole = PokeAccess.sentences([text, goal])
      @gym = [win, whole]
      PokeAccess.speak(opening ? whole : text, !opening)
      ret
    end

    # The counter and its goal while the counter is on show, else nil (its overlay gone: the room solved, the map
    # left): the info key's line on the map (Info.map_owner).
    def self.gym_text
      win, text = @gym
      return nil unless win
      (PokeAccess.ivar(win, :@overlay).disposed? rescue true) ? nil : text
    end

    # A painted line with the padding zeros of its numbers dropped ("07" is said as 7).
    def self.unpadded(line)
      line.gsub(/\b0+(\d)/) { $1 }
    end

    # Runs the creation of a championship scoreboard and says the two names it paints, one against the other, once
    # per map: the stadium builds two boards with the same names.
    def self.scoreboard
      ret = nil
      pairs = PokeAccess::PaintCapture.sample { ret = yield }
      names = PokeAccess::PaintCapture.laid_out(pairs).map { |t| PokeAccess.clean(t) }.reject { |t| t.empty? }
      return ret unless names.length == 2
      t = PokeAccess::I18n.t(:ura_score_vs, :a => names[0], :b => names[1])
      key = [($game_map.map_id rescue nil), t]
      PokeAccess.speak(t, false) unless @score == key
      @score = key
      ret
    end

    # The names of Nowtoch's first-Gym landmarks: the Gym's door while switch 101 keeps it closed, Maria's house door,
    # her admirer outside the Gym and, inside it, Maria by the name her battle gives her (battle_name); nil for any
    # other event.
    def self.nowtoch_landmark(ev)
      return nil unless $game_map
      case [$game_map.map_id, ev.id, ev.character_name]
      when [40, 14, "door habidome"]
        PokeAccess::I18n.t(:ura_nowtoch_gym_closed) if $game_switches && !$game_switches[101]
      when [40, 17, "PU-doorsdew"]
        PokeAccess::I18n.t(:ura_maria_house)
      when [40, 18, "HGSS_130"]
        PokeAccess::I18n.t(:ura_maria_admirer)
      when [42, 3, "PU-Maria"]
        battle_name(ev)
      end
    end

    # The two original Route 03 doors that enter the gate leading north to Burole Town.
    BUROLE_GATE_ARRIVALS = { 10 => 5, 20 => 6 }.freeze

    def self.burole_gate?(ev)
      return false unless $game_map && $game_map.map_id == 59 && ev.character_name == "door2"
      x = BUROLE_GATE_ARRIVALS[ev.id]
      return false unless x && PokeAccess.ivar(ev, :@trigger) == 1
      list = PokeAccess.ivar(ev, :@list)
      list.is_a?(Array) && list.any? do |command|
        command.code == 201 && command.parameters[0, 4] == [0, 1, x, 11]
      end
    end

    # The trainer name one of the event's pages battles under (BATTLE_NAME_RE), or nil.
    def self.battle_name(ev)
      PokeAccess::Locator.event_command_lists(ev).each do |list|
        PokeAccess::Locator.script_calls(list).each do |s|
          m = BATTLE_NAME_RE.match(s)
          return m[1] if m
        end
      end
      nil
    end

    # Says a letter as pbDisplayLetter shows it, the message with the player's name in place and then its sender,
    # kept for the repeat key.
    def self.letter(message, sender)
      parts = [PokeAccess.clean(message.to_s)]
      parts.push(PokeAccess::I18n.t(:mail_from, :name => sender)) unless sender.to_s.strip.empty?
      t = PokeAccess.sentences(parts)
      return if t.empty?
      PokeAccess.note_dialogue(t)
      PokeAccess.speak(t, true)
    end
  end
end

PokeAccess::Game.define("uranium") do
  event_category(:objects) { |ev| PokeAccess::UraniumField.starter_machine?(ev) }
  event_name do |ev|
    PokeAccess::I18n.t(:ura_starter_machine) if PokeAccess::UraniumField.starter_machine?(ev)
  end
  around("GymWindow", :initialize) { |win, nxt, _a| PokeAccess::UraniumField.gym_counter(win, true) { nxt.call } }
  around("GymWindow", :update) { |win, nxt, _a| PokeAccess::UraniumField.gym_counter(win, false) { nxt.call } }
  PokeAccess::Info.map_owner(:uranium_gym) { PokeAccess::UraniumField.gym_text }
  around("ScoreWindow", :initialize) { |_w, nxt, _a| PokeAccess::UraniumField.scoreboard { nxt.call } }
  event_name { |ev| PokeAccess::UraniumField.nowtoch_landmark(ev) }
  event_name { |ev| PokeAccess::I18n.t(:ura_burole_gate) if PokeAccess::UraniumField.burole_gate?(ev) }
  event_name { |ev| PokeAccess::I18n.t(:ura_gym_guide) if PokeAccess::UraniumField.gym_guide?(ev) }
  before("Scene_Gameover", :main) { |_s, _a| PokeAccess.speak(PokeAccess::TitleScreen.prompt(:ura_gameover), false) }
  kernel("pbDisplayLetter", :before) { |args, _r| PokeAccess::UraniumField.letter(args[0], args[1]) }
end
