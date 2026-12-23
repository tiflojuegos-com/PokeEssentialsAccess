# Cracked floors that give way: Sky Pillar's later copy (maps 576 and 578, over 575 and 577) and Mirage Tower (maps 810
# and 811, over 809 and 810). Each tile holds once if crossed by bike with a direction key held, gives way otherwise or
# on a second step, and drops the player to the floor below; arriving mends every tile. On map 578 the way up is a fall:
# only the tiles at (6,5) and (7,5) land in the closed room of map 577 whose stairs, at (8,2), come up by the last ones;
# the one at (1,11) lands in a wall, with no way out. The upper Granite Cave (map 144) has cracked ground that holds
# only while riding a bike, and drops a walker to map 145. Checked by a search over the floors, riding and falling. OVER
# names the test that tells each floor is done with, for the info key to go back to its own line.
module PokeAccess
  module EmCrumble
    FALL_MAP = 578
    FALL_FROM = [5, 5]
    PIT = 30
    OVER = { 576 => :told?, 578 => :told?, 810 => :fossil?, 811 => :fossil? }
    TILES = { 576 => [1, 2, 6, 7].concat((9..42).to_a), 578 => (9..11).to_a.concat((13..42).to_a),
              810 => (6..10).to_a.concat((12..38).to_a), 811 => (42..70).to_a.concat((74..78).to_a) }
    GRANITE = [10].concat((14..72).to_a)

    # What a cracked tile shows: whole, or broken after its first step.
    def self.label(ev)
      $game_self_switches[[$game_map.map_id, ev.id, "A"]] ? :em_crack_broken : :em_crack
    end

    # Whether the player is past the fall, on the ledge of map 578 with the last stairs.
    def self.past_fall?
      $game_player.x < 8 && $game_player.y < 4
    end

    # The assist's line on map 578: where to ride to and get off, to fall through the tile on its right.
    def self.fall_hint
      [:em_crumble_fall_hint, { :place => PokeAccess::EmPuzzles.place(FALL_FROM[0], FALL_FROM[1]) }]
    end

    # Whether Zinnia's tale is over, when an Abra carries the player to the top of Sky Pillar and back.
    def self.told?
      $game_variables[132].to_i >= 7
    end

    # Whether a fossil of Mirage Tower has been chosen.
    def self.fossil?
      $game_switches[531] || $game_switches[532] ? true : false
    end

    # Whether the ground of Granite Cave gives way under the player: on foot.
    def self.walking?
      !($PokemonGlobal.bicycle rescue false)
    end
  end
end

PokeAccess::Game.define("emerald") do
  floors = PokeAccess::EmCrumble
  floors::TILES.each do |map, ids|
    mechanic(:state, map) do
      auto
      name ids, lambda { |ev| floors.label(ev) }, :grouped => true
      arrival_hint :em_crumble_rule, :once => true
      if map == floors::FALL_MAP
        avoid floors::PIT, :assist => true
        spot :at => floors::FALL_FROM, :label => :em_crumble_spot, :onto => true, :assist => true,
             :when => lambda { !floors.past_fall? }
        phase lambda { PokeAccess::Puzzles.assist? && !floors.past_fall? }, :quiet => true,
              :hint => lambda { floors.fall_hint }
      else
        hint :em_crumble_hint
      end
      solved(nil, :quiet => true) { floors.send(floors::OVER[map]) }
    end
  end

  mechanic(:state, 144) do
    auto
    name floors::GRANITE, :em_crack, :grouped => true
    arrival_hint :em_bike_floor_rule, :once => true
    hint :em_bike_floor_hint
    active { PokeAccess::Puzzles.assist? && floors.walking? }
  end
end
