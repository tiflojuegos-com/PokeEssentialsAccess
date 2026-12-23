# Motobonde Gym (map 123): six doors (switches 62 to 67) between the entrance and Mwenye (event 39), each opened by a
# floor switch stepped on (events 6, 5, 15, 16, 21 and 22, in the order the rooms lead on); the gym buttons (events 46
# to 49, 53, 55 and 56) are traps that burn the team, cut its HP, call wild Pokémon back or, event 48, send the player
# back to the entrance at (26, 29). DOORS pairs each switch with the door switch it turns on, in the order of the rooms:
# the first still off is reached from anywhere, the doors before it open. Mwenye's badge is switch 7, which also ends the
# buttons.
module PokeAccess
  module BdxMotobondeGym
    MAP = 123
    BADGE = 7
    BACK = [26, 29]
    DOORS = [[6, 62], [5, 63], [15, 64], [16, 65], [21, 66], [22, 67]]
    SWITCHES = DOORS.map { |ev, _door| ev }
    BUTTONS = [46, 47, 48, 49, 53, 55, 56]
    TO_ENTRANCE = 48

    # A gym button's name: with the puzzle assist, that it is a trap.
    def self.button(_ev)
      PokeAccess::Puzzles.assist? ? :bdx_gym_button_trap : :bdx_gym_button
    end

    # The floor switch to step on next, as an event id, or nil once every door is open or Mwenye beaten.
    def self.next_switch
      return nil if $game_switches[BADGE]
      pair = DOORS.find { |_ev, door| !$game_switches[door] }
      pair && pair[0]
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  gym = PokeAccess::BdxMotobondeGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::SWITCHES, :bdx_floor_switch
    name gym::BUTTONS, lambda { |ev| gym.button(ev) }
    avoid gym::BUTTONS, :assist => true
    sent_back :bdx_motobonde_back, :to => gym::BACK, :events => [gym::TO_ENTRANCE]
    gym::SWITCHES.each do |switch|
      phase lambda { PokeAccess::Puzzles.assist? && gym.next_switch == switch }, :quiet => true,
            :hint => :puzzle_right_way_hint, :hidden => right_way(switch)
    end
    solved(nil, :quiet => true) { gym.next_switch.nil? }
  end
end
