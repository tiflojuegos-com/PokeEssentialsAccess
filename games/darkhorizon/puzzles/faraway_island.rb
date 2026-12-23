# Faraway Island: the clearing's north exit (map 160, event 5) opens once both sides are done, the east one (switch 344, set
# in map 164) and the west one (switch 345, which the stone tablet's map 165 brings: the tile puzzle, then Mew's vision, then
# Cody's talk). Each map reads its own switches when it is entered, so the clearing answers only the info key, and the tablet's
# map says its side's state as it changes. The tablet has no graphic and answers only to a player facing up.
module PokeAccess
  module DHFaraway
    EAST = 344
    WEST = 345
    # On once the scene past the north exit is over.
    OVER = 348
    ROOMS = [
      [:clearing, 160, nil, { 4 => :west, 5 => :north, 6 => :west, 7 => :east, 8 => :east }],
      [:east, 161, nil, { 2 => :house, 3 => :clearing, 4 => :clearing }], [:house, 164, nil, { 2 => :east }],
      [:west, 162, nil, { 2 => :shrine, 3 => :clearing, 4 => :clearing }], [:shrine, 165, nil, { 2 => :west }]
    ]
    GOALS = { :east => [:house, nil, :dh_pz_faraway_h_east], :west => [:shrine, 4, :dh_pz_faraway_h_west],
              :north => [:clearing, 5, :dh_pz_faraway_h_exit] }

    # What comes next (GOALS): the side the player is on while it is pending, then the other, then the way out they open; nil
    # once nothing is left past it.
    def self.goal(room)
      return nil if $game_switches[OVER]
      return :west if !$game_switches[WEST] && ([:west, :shrine].include?(room) || $game_switches[EAST])
      $game_switches[EAST] ? :north : :east
    end
  end
end

PokeAccess::Game.define("darkhorizon") do
  island = PokeAccess::DHFaraway
  PokeAccess::DHWays.new(island::ROOMS, island::GOALS) { |room| island.goal(room) }.declare(self)

  mechanic(:state, 160) do
    auto
    watch :switch => 344, :label => :dh_pz_east, :on => :dh_pz_side_done, :off => :dh_pz_side_left
    watch :switch => 345, :label => :dh_pz_west, :on => :dh_pz_side_done, :off => :dh_pz_side_left
    solved { $game_switches[344] && $game_switches[345] }
  end

  mechanic(:state, 165) do
    auto
    name 4, :dh_pz_tablet
    watch :switch => 345, :label => :dh_pz_west, :on => :dh_pz_side_done, :off => :dh_pz_side_left
    solved { $game_switches[345] }
    hint :dh_pz_tablet_hint
  end
end
