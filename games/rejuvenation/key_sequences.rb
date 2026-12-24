module PokeAccess
  # The sequences Rejuvenation's events run on a key, with nothing on screen that names it: a loop or a parallel event
  # checks a button branch (Input.press?, so holding counts) and acts on it. The first time a listed event checks its
  # key in a visit to the map, the key is said as the player has it: holding X (keyboard A) to break Madame X's shield
  # (Map636) or to push on (Map668, Map669), holding C before the laser fires (Map653, while V840 is 2), the arrows that
  # move Melia across (Map667), the bat that knocks the SEC bots away (Map164, V685 35 to 39), buzzing in at the quiz
  # (Map336, Map339), holding X to parry a boss (Map193, Map630, Map645, Map654, Map657) and the real-time battles' keys
  # (Map569, Map136, Map645). A SEC bot knocked away is said as it goes.
  module RejuvKeyCues
    # The button branch of a Conditional Branch: its first parameter, the second being the button.
    BUTTON_BRANCH = 11

    # The real-time battle whose attack costs the event checks (Map569 EV5: V820 at 2, 3, 5 and 4) and the costs.
    COSTS = [[:dir_up, 2], [:dir_down, 3], [:dir_left, 5], [:dir_right, 4]]

    # Map => event => [what to say, the variable bounds it holds within ([id, min, max]) or nil].
    CUES = {
      636 => { 9 => [:hold_x, nil] },
      668 => { 24 => [:hold_x, nil] },
      669 => { 7 => [:hold_x, nil] },
      653 => { 119 => [:laser, [840, 2, 2]] },
      667 => { 47 => [:switcharoo, nil] },
      164 => { 4 => [:secbot, [685, 35, 39]] },
      336 => { 80 => [:buzz, nil] },
      339 => { 95 => [:buzz, nil] },
      193 => { 11 => [:parry, nil] },
      630 => { 58 => [:parry, nil] },
      654 => { 123 => [:parry, nil] },
      657 => { 42 => [:parry, nil] },
      645 => { 74 => [:parry, nil], 133 => [:rta_updown, nil] },
      569 => { 5 => [:rta_costs, nil] },
      136 => { 117 => [:rta_all, nil] }
    }

    # The map whose SEC bots are knocked away, and their name.
    SECBOT_MAP = 164
    SECBOT_NAME = "SEC BOT"

    @said = {}

    # The line for a cue, its keys as the player has them now.
    def self.line(kind)
      x = PokeAccess::KeyHints.key(:x, "A")
      case kind
      when :hold_x then PokeAccess::I18n.t(:rj_key_hold, :key => x)
      when :laser then PokeAccess::I18n.t(:rj_key_laser, :key => PokeAccess::KeyHints.key(:c, "C"))
      when :switcharoo then PokeAccess::I18n.t(:rj_key_switcharoo)
      when :secbot then PokeAccess::I18n.t(:rj_key_secbot, :key => x)
      when :buzz then PokeAccess::I18n.t(:rj_key_buzz, :key => x)
      when :parry then PokeAccess::I18n.t(:rj_key_parry, :key => x)
      else real_time(kind, x)
      end
    end

    # The real-time battle's keys: the arrows it takes and the ultimate; on Map569 the gauge each attack spends and the
    # back key's list of moves (pbInfoBox 3), on Map645 its pause (pbInfoBox 8).
    def self.real_time(kind, x)
      arrows = PokeAccess::I18n.t(kind == :rta_updown ? :rj_rta_arrows_updown : :rj_rta_arrows_all)
      parts = [PokeAccess::I18n.t(:rj_rta_keys, :arrows => arrows, :key => x)]
      back = PokeAccess::KeyHints.key(:b, "X")
      if kind == :rta_costs
        list = COSTS.map { |dir, cost| "#{PokeAccess::I18n.t(dir)} #{cost}" }.join(", ")
        parts.push(PokeAccess::I18n.t(:rj_rta_costs, :list => list))
        parts.push(PokeAccess::I18n.t(:rj_rta_moves_list, :key => back))
      end
      parts.push(PokeAccess::I18n.t(:rj_rta_pause, :key => back)) if kind == :rta_updown
      PokeAccess.sentences(parts)
    end

    # Whether a cue's variable bounds hold.
    def self.holds?(bounds)
      return true if bounds.nil?
      v = $game_variables[bounds[0]].to_i
      v >= bounds[1] && v <= bounds[2]
    end

    # A Conditional Branch about to run: a listed event's button check says its cue, cutting in, once a visit.
    def self.branch(int)
      params = PokeAccess.ivar(int, :@parameters)
      return unless params.is_a?(Array) && params[0] == BUTTON_BRANCH
      cues = CUES[($game_map.map_id rescue nil)]
      id = PokeAccess.ivar(int, :@event_id)
      cue = cues ? cues[id] : nil
      return if cue.nil? || @said[id] || !holds?(cue[1])
      @said[id] = true
      PokeAccess.speak(line(cue[0]), true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # An Erase Event about to run: a SEC bot erasing itself has been knocked away.
    def self.erased(int)
      return unless ($game_map.map_id rescue nil) == SECBOT_MAP
      ev = ($game_map.events[PokeAccess.ivar(int, :@event_id)] rescue nil)
      PokeAccess.speak(PokeAccess::I18n.t(:rj_secbot_down), true) if ev && (ev.name rescue nil).to_s == SECBOT_NAME
    end

    # Forgets the cues said, on a map change (Caches).
    def self.reset; @said = {}; end
  end
end

PokeAccess::Caches.register(:rejuv_key_cues) { PokeAccess::RejuvKeyCues.reset }

# Before, never after: a branch on a script runs it inside, a trainer battle among them, and an after hook's guard would
# leave everything in it unread.
PokeAccess::Game.define("rejuvenation") do
  before("Interpreter", :command_111, :optional => true) { |int, _a| PokeAccess::RejuvKeyCues.branch(int) }

  before("Interpreter", :command_116, :optional => true) { |int, _a| PokeAccess::RejuvKeyCues.erased(int) }
end
