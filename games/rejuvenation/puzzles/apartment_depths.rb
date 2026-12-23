# The Apartment Depths (map 591): the player, Ren and Aelita (whom a key brings in turn) each cross on their own ledges
# until the player reaches (76, 29). Aelita pushes two boulders down (events 11 and 12, variable 605), each a step for the
# player below, and stops at a leap too long for her (50, 24, variable 606 at 3) until Ren, on his cable, meets her there
# (event 22, 606 at 4).
module PokeAccess
  module RejuvApartmentDepths
    # The step to take now, or nil out of the crossing: who is to move and where to.
    def self.step
      return nil unless $game_variables[602].to_i == 45
      pushed = $game_variables[605].to_i
      leap = $game_variables[606].to_i
      return :boulder if pushed < 1
      return :leap if leap < 3
      return :boost if leap == 3
      pushed < 2 ? :boulder_two : :cross
    end

    # Each step's place, by event or tile.
    PLACES = { :boulder => { :event => 11 }, :leap => { :at => [50, 24] }, :boost => { :at => [50, 26] },
               :boulder_two => { :event => 12 }, :cross => { :at => [76, 29] } }
  end
end

PokeAccess::Game.define("rejuvenation") do
  depths = PokeAccess::RejuvApartmentDepths

  mechanic(:state, 591) do
    auto
    active { depths.step ? true : false }
    depths::PLACES.each do |step, place|
      phase lambda { PokeAccess::Puzzles.assist? && depths.step == step }, :quiet => true, :hint => "rj_depths_#{step}".to_sym,
            :spots => [place.dup.merge!(:label => :rj_depths_spot, :assist => true)]
    end
  end
end
