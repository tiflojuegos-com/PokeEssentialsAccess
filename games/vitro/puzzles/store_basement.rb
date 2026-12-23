# Vitro's department store basement (map 129): three crates of two by two tiles (events 4 to 6) close the ways to its items, each
# beside the frame painted on the floor for it. With Strength the game steps one from any tile of its side, but only down or
# left, since its other tiles stop it up and to the right; the routes push boulders of one tile and leave these out.
module PokeAccess
  module VitroStoreBasement
    # Each crate's event => the way it is pushed and the row or column where it leaves its way open.
    CRATES = { 4 => [2, 20], 5 => [4, 1], 6 => [4, 6] }

    # The pushes a crate still needs, as steps.
    def self.pushes(id)
      dir, last = CRATES[id]
      ev = $game_map.events[id]
      n = dir == 2 ? last - ev.y : ev.x - last
      n > 0 ? [dir] * n : []
    end

    # The crates that still close their way.
    def self.closing; CRATES.keys.sort.reject { |id| pushes(id).empty? }; end

    # Where each of them stands and how it is pushed, and the ways none of them goes.
    def self.hint
      lines = closing.map do |id|
        ev = $game_map.events[id]
        PokeAccess::I18n.t(:vitro_crate_push, :x => ev.x, :y => ev.y, :steps => PokeAccess::Routes::Text.steps(pushes(id)))
      end
      PokeAccess.sentences(lines.push(PokeAccess::I18n.t(:vitro_crates_hint)))
    end
  end
end

PokeAccess::Game.define("vitro") do
  mechanic(:state, 129) do
    name PokeAccess::VitroStoreBasement::CRATES.keys, :vitro_crate
    active { !PokeAccess::VitroStoreBasement.closing.empty? }
    hint lambda { PokeAccess::VitroStoreBasement.hint }
  end
end
