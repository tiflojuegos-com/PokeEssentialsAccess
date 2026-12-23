# Mossdeep Gym (map 452): floor switches turn their statues one step round a square with each step onto them, four
# steps to a full turn. The way to Tate and Liza needs the statues of the switch at (16,34) (events 48 to 50) two steps
# on and those of the switch at (8,5) (events 40 to 44) three; the switch at (2,18) does not matter, and the one at
# (1,10), whose statues could shut the way, lies inside a wall. Checked by a search over every layout, both switches
# within reach from every place the player can stand. LAYOUTS holds each group's four layouts in turn, from the one the
# map draws, which the gym's door puts back.
module PokeAccess
  module EmMossdeep
    MAP = 452
    BEATEN = 10
    STATUES = [17, 23, 24, 34, 35, 36, 40, 41, 42, 43, 44, 48, 49, 50]
    SWITCHES = { 51 => [16, 34], 45 => [8, 5], 25 => [2, 18] }
    LAYOUTS = {
      51 => [{ 48 => [13, 33], 49 => [13, 34], 50 => [12, 34] }, { 48 => [12, 33], 49 => [13, 33], 50 => [13, 34] },
             { 48 => [12, 34], 49 => [12, 33], 50 => [13, 33] }, { 48 => [13, 34], 49 => [12, 34], 50 => [12, 33] }],
      45 => [{ 40 => [7, 4], 41 => [6, 4], 42 => [6, 5], 43 => [11, 4], 44 => [12, 4] },
             { 40 => [6, 4], 41 => [6, 5], 42 => [7, 5], 43 => [11, 5], 44 => [11, 4] },
             { 40 => [6, 5], 41 => [7, 5], 42 => [7, 4], 43 => [12, 5], 44 => [11, 5] },
             { 40 => [7, 5], 41 => [7, 4], 42 => [6, 4], 43 => [12, 4], 44 => [12, 5] }]
    }
    OPEN = { 51 => 2, 45 => 3 }

    # The index of the layout group's statues stand in now, or nil when they match none.
    def self.layout(group)
      PokeAccess::EmPuzzles.layout_index(LAYOUTS[group])
    end

    # Whether group's statues leave the way open.
    def self.open?(group)
      OPEN[group] == layout(group)
    end

    # The assist's line for group 51 or 45: how many more steps onto its switch and where it is, or with the player on
    # it how to step on it again; or the way to start over.
    def self.press_hint(group)
      now = layout(group)
      return :em_mossdeep_reset_hint unless now
      x, y = SWITCHES[group]
      left = [:em_mossdeep_press_hint, { :n => (OPEN[group] - now) % 4, :place => PokeAccess::EmPuzzles.place(x, y) }]
      return left unless [x, y] == [$game_player.x, $game_player.y]
      PokeAccess.sentences([PokeAccess::I18n.t(*left), PokeAccess::I18n.t(:em_step_again)])
    end
  end
end

PokeAccess::Game.define("emerald") do
  gym = PokeAccess::EmMossdeep
  mechanic(:state, gym::MAP) do
    auto
    name gym::STATUES, :em_statue
    name gym::SWITCHES.keys, :em_statue_switch
    on_use gym::SWITCHES.keys, :em_statues_turned
    phase lambda { PokeAccess::Puzzles.assist? && !gym.open?(51) }, :quiet => true,
          :hint => lambda { gym.press_hint(51) }
    phase lambda { PokeAccess::Puzzles.assist? && !gym.open?(45) }, :quiet => true,
          :hint => lambda { gym.press_hint(45) }
    phase lambda { PokeAccess::Puzzles.assist? }, :quiet => true, :hint => :em_mossdeep_open_hint
    arrival_hint :em_mossdeep_rule, :once => true
    solved { $game_switches[gym::BEATEN] }
  end
end
