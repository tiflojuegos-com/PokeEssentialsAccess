# Crumbling Canyon (maps 368 to 373), Regirock's and Celebi's way (TimeTravel.rb). Each map holds the present on its
# left and the past on its right, from column SPLIT on. A time teleporter (no graphic, a glitter only under what
# stands on it) moves the player to its pair in the other time, as many columns away. A boulder left on a teleporter
# in the past travels along, and a boulder marked timelinked in the past moves its twin of the present by as much when
# the player comes back. The time the player stands in is told as it changes, by the side of the map; the teleporters
# and the links are the answer. In B3 (map 370) one boulder of the present fills the near hole, and the far one takes
# the past's boulder, carried to the present on a teleporter; the routes plan the pushes and pulls of each leg.
module PokeAccess
  module TecCanyon
    SPLIT = { 368 => 34, 369 => 32, 370 => 32, 371 => 32, 373 => 47 }
    B3 = 370
    PAST_ROCK = 6
    CARRY_PAD = [54, 16]

    # True while the player stands in the past half of the map.
    def self.past?
      split = SPLIT[$game_map.map_id]
      split ? $game_player.x >= split : false
    end

    # A self switch of an event of B3.
    def self.on?(id, letter)
      $game_self_switches[[B3, id, letter]] ? true : false
    end

    # True while the puzzle assist is on and B3's far hole is open.
    def self.going?
      PokeAccess::Puzzles.assist? && !on?(8, "A")
    end

    # True while the past's boulder, not yet carried, stands on the teleporter to the present.
    def self.on_pad?
      ev = $game_map.events[PAST_ROCK]
      !on?(PAST_ROCK, "D") && !ev.nil? && [ev.x, ev.y] == CARRY_PAD
    end

    # The tracked boulder of a leg, to its goal.
    def self.rock(id, goal, label)
      { :event => id, :label => :tec_canyon_rock, :goal => goal, :goal_label => label }
    end

    # A time teleporter's name, by the time it leads to.
    def self.teleporter_label(ev)
      split = SPLIT[$game_map.map_id]
      split && ev.x >= split ? :tec_canyon_to_present : :tec_canyon_to_past
    end
  end
end

PokeAccess::Game.define("tectonic") do
  cy = PokeAccess::TecCanyon
  mechanic(:state, cy::B3, :part => :rocks) do
    auto
    phase lambda { cy.going? && !cy.on?(7, "A") && !cy.past? }, :quiet => true, :hint => :tec_canyon_fill_hint,
          :track => cy.rock(5, [14, 15, 14, 15], :tec_canyon_hole)
    phase lambda { cy.going? && !cy.on?(cy::PAST_ROCK, "D") && !cy.past? }, :quiet => true,
          :hint => :tec_canyon_go_past_hint, :hidden => right_way(4)
    phase lambda { cy.going? && cy.on_pad? }, :quiet => true, :hint => :tec_canyon_go_back_hint, :hidden => right_way(1)
    phase lambda { cy.going? && !cy.on?(cy::PAST_ROCK, "D") }, :quiet => true, :hint => :tec_canyon_carry_hint,
          :track => cy.rock(cy::PAST_ROCK, [54, 16, 54, 16], :tec_canyon_to_present)
    phase lambda { cy.going? && !cy.past? }, :quiet => true, :hint => :tec_canyon_fill_hint,
          :track => cy.rock(cy::PAST_ROCK, [14, 14, 14, 14], :tec_canyon_hole)
    solved { cy.on?(8, "A") }
  end
  mechanic(:state, cy::SPLIT.keys) do
    auto
    name(/timeteleporter/, lambda { |ev| cy.teleporter_label(ev) }, :assist => true)
    name(/boulderhole/, :tec_canyon_hole)
    phase lambda { cy.past? }, :title => :tec_canyon_past, :hint => :tec_canyon_hint
    phase lambda { true }, :title => :tec_canyon_present, :hint => :tec_canyon_hint
  end
end
