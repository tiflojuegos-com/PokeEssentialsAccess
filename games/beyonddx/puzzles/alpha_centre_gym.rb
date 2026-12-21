# Alpha Centre Gym (map 171): fifteen trash cans with no graphic over the cans the tiles draw. Four of them (events 27 to
# 30) are switches, opened in an order that map 170 draws at random (variable 62, 1 to 4), each turning on the next of
# switches 76 to 79; the rest answer a number, as the switches do while not next. A can's number is how many cans away,
# along rows and columns, the next switch is. The fourth turns on switch 80, which takes away the beam (events 17 to 19)
# before Edison; leaving the gym before that turns 76 to 79 off. ORDER holds each variant's switches, read from their
# pages; Edison's badge is switch 11.
module PokeAccess
  module BdxAlphaCentreGym
    MAP = 171
    VARIANT = 62
    STEPS = [76, 77, 78, 79]
    BEAM_OFF = 80
    BADGE = 11
    CANS = (6..16).to_a + (27..30).to_a
    BEAM = [17, 18, 19]
    ORDER = { 1 => [27, 28, 29, 30], 2 => [30, 29, 28, 27], 3 => [29, 27, 28, 30], 4 => [28, 30, 29, 27] }

    # The switch can to open next, as an event id, or nil once the beam is off or the variant is not drawn yet.
    def self.next_can
      return nil if $game_switches[BEAM_OFF]
      order = ORDER[$game_variables[VARIANT]]
      step = STEPS.index { |s| !$game_switches[s] }
      order && step ? order[step] : nil
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  gym = PokeAccess::BdxAlphaCentreGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::CANS, :bdx_trash_can
    name gym::BEAM, :bdx_beam, :when => lambda { |_ev| !$game_switches[gym::BEAM_OFF] }
    gym::ORDER.values.flatten.uniq.each do |can|
      phase lambda { PokeAccess::Puzzles.assist? && gym.next_can == can }, :quiet => true,
            :hint => :bdx_alpha_hint, :hidden => right_way(can)
    end
    solved(nil, :quiet => true) { $game_switches[gym::BEAM_OFF] || $game_switches[gym::BADGE] }
  end
end
