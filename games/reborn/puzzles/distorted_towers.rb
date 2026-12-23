# Distorted Space (maps 890 and 891, one with its colours inverted), Giratina's quest: three columns of five plates each,
# from black to white. Using the central one sends its bottom plate to both sides, a shade darker to the left and a shade
# lighter to the right, moves every plate up one and brings the merged tops back to the head of the centre, which goes
# down one. Using a side one turns it alone, its top to the bottom. The door opens with the centre from black at the
# bottom to white at the top. Beating a Malamar on Psychic Terrain passes to the other map, the sides inverted, which
# every solution takes (a search of all 14 million positions without it finds none).
module PokeAccess
  module RebornDistorted
    MAPS = [890, 891]
    QUEST = 651
    # The variables of each column, from its bottom plate up: -2 is black and 2 white.
    LEFT = (676..680).to_a
    CENTRE = (681..685).to_a
    RIGHT = (686..690).to_a
    # The plaques beside the columns, by map.
    PLAQUES = { 890 => (250..253).to_a, 891 => (249..252).to_a }
    SHADES = { -2 => :rbn_di_black, -1 => :rbn_di_dark, 0 => :rbn_di_grey, 1 => :rbn_di_light, 2 => :rbn_di_white }
    # The shortest way from the columns as the door leaves them, and the hint of each of its moves.
    PLAN = [:centre, :left, :invert, :centre, :centre, :centre, :left, :left, :centre, :centre, :centre, :centre, :centre]
    HINTS = { :centre => :rbn_di_use_centre, :left => :rbn_di_use_left, :invert => :rbn_di_invert }

    # True while the columns can be worked.
    def self.live?; $game_variables[QUEST].to_i.between?(8, 9); end

    # The shades of a column now, from its bottom up.
    def self.column(vars); vars.map { |v| $game_variables[v].to_i }; end

    # The three columns, left, centre and right.
    def self.columns; [column(LEFT), column(CENTRE), column(RIGHT)]; end

    # The columns after a move: turning the left one, inverting the sides or using the centre.
    def self.after(state, move)
      left, centre, right = state
      return [turned(left), centre, right] if move == :left
      return [left.map { |v| -v }, centre, right.map { |v| -v }] if move == :invert
      bottom = centre[0]
      split = bottom.abs < 2 ? 1 : 0
      merged = left[4] + right[4]
      merged = (merged > 0 ? merged + 1 : merged).div(2)
      [[bottom - split].push(*left[0, 4]), centre[1, 4].push(merged), [bottom + split].push(*right[0, 4])]
    end

    # A column turned: its top plate at the bottom, the others one up.
    def self.turned(column); [column[4]].push(*column[0, 4]); end

    # The positions the plan goes through, its start first.
    def self.path
      @path ||= PLAN.inject([[[-2] * 5, [0] * 5, [2] * 5]]) { |done, move| done.push(after(done[-1], move)) }
    end

    # The next move and how many are left, or nil off the plan.
    def self.step
      at = path[0..-2].index(columns)
      at && [PLAN[at], PLAN.length - at]
    end

    # A column's shades in words, from its bottom up.
    def self.shades(vars)
      column(vars).map { |v| PokeAccess::I18n.t(SHADES[v] || :rbn_di_grey) }.join(", ")
    end

    # The info line: the three columns.
    def self.info
      [:rbn_di_columns, { :left => shades(LEFT), :centre => shades(CENTRE), :right => shades(RIGHT) }]
    end

    # Says the columns when they stand otherwise than at the last look on these maps.
    def self.say_change
      return @seen = nil unless MAPS.include?(($game_map.map_id rescue nil)) && live?
      now = columns
      PokeAccess.speak(PokeAccess::Puzzles.label_of(info), false) if @seen && @seen != now
      @seen = now
    end

    # With the assist, the next move of the plan, or how to start it again.
    def self.hint
      now = step
      now ? [HINTS[now[0]], { :left => now[1] }] : :rbn_di_restart
    end
  end
end

PokeAccess::Game.define("reborn") do
  towers = PokeAccess::RebornDistorted
  mechanic(:state, towers::MAPS) do
    auto
    name 199, :rbn_di_column_centre
    name 200, :rbn_di_column_left
    name 201, :rbn_di_column_right
    name lambda { |ev| (towers::PLAQUES[$game_map.map_id] || []).include?(ev.id) }, :rbn_di_plaque
    info { towers.info }
    hint lambda { towers.hint }
    active { towers.live? }
    solved(nil, :quiet => true) { $game_variables[towers::QUEST].to_i >= 10 }
  end
end

# The columns are repainted plate by plate as the event runs: how they end is said once the player has control again.
PokeAccess::Events.on(:control_regained) { PokeAccess::RebornDistorted.say_change }
