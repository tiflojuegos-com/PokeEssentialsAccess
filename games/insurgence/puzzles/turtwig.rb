module PokeAccess
  # The Delta Turtwig of Holon Lake (maps 488, 457 and 490): it stands in the open inside a ring of invisible tiles, and
  # stepping on any of them makes it disappear, with no text, counted in variable 150; after five times it waits in a
  # cave (map 558, event 1), where it can be fought.
  module InsurgenceTurtwig
    COUNT = 150
    # Where it stands after each time, as [map, x, y].
    PLACES = [[488, 125, 21], [488, 36, 35], [457, 98, 26], [488, 59, 83], [490, 59, 24]]
    # The lake's surface, its map under water and the cave.
    SURFACE = 488
    UNDER = 457
    CAVE = 558

    # Whether it is still to be fought.
    def self.loose?
      !$game_self_switches[[CAVE, 1, "A"]]
    end

    # Where it is now, for the puzzle assist.
    def self.hint
      n = $game_variables[COUNT]
      map, x, y = PLACES[n]
      surface = PokeAccess::Locator.map_name(SURFACE)
      return PokeAccess::I18n.t(:ins_turtwig_cave, :map => surface) if map.nil?
      where = map == UNDER ? PokeAccess::I18n.t(:ins_turtwig_under, :map => surface) : PokeAccess::Locator.map_name(map)
      PokeAccess::I18n.t(:ins_turtwig_hint, :map => where, :x => x, :y => y, :n => n)
    end
  end
end

PokeAccess::Game.define("insurgence") do
  turtwig = PokeAccess::InsurgenceTurtwig
  mechanic(:state, [457, 488, 490], :part => :turtwig) do
    auto
    watch :var => turtwig::COUNT, :say => :ins_turtwig_off
    hint lambda { turtwig.hint }
    active { turtwig.loose? }
  end
end
