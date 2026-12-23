# Martin's farm, quest 42, on both halves of Route 24 (maps 418 and 419, its north): while switch 175 is on, six spots
# with no graphic by the pens, where the player looks at the farm's Pokémon, each add to variable 78, and at 6 Martin
# goes on. The pen of Wooloo and Mareep answers only facing up, so the tile below it is listed until it does; the Miltank,
# Tauros and Bouffalant spots fire by stepping on them. The ones left are told with the assist alone, and later (variable
# 79 at 3) the tile by the Tauros pen where the shiny one attacks, which nothing shows.
module PokeAccess
  module HeroLegacyFarm
    FARM = 418
    NORTH = 419
    PENS = [[FARM, 14, [:SKIDDO]], [FARM, 16, [:PONYTA]], [FARM, 17, [:WOOLOO, :MAREEP]], [FARM, 21, [:MILTANK]],
            [FARM, 22, [:TAUROS]], [NORTH, 7, [:BOUFFALANT]]]
    AMBUSH = 39
    # The pen that answers only facing up, and the tile to do it from.
    FROM_BELOW = 17
    BELOW = [50, 14]

    # The Pokémon of a pen, by the game's names.
    def self.names(ids)
      ids.map { |id| PokeAccess::Data.species_name(id).to_s }.join(", ")
    end

    # What a pen's spot is called.
    def self.label(ids)
      PokeAccess::I18n.t(:hl_farm_pen, :name => names(ids))
    end

    # Whether Martin still waits for the player to see every pen.
    def self.looking?
      $game_switches[175] && $game_variables[78].to_i < PENS.length ? true : false
    end

    # Whether the pen that answers only facing up is still to be seen.
    def self.below?
      $game_switches[175] && !$game_self_switches[[FARM, FROM_BELOW, "A"]] ? true : false
    end

    # What the tile below that pen is called.
    def self.below_label
      pen = PENS.find { |_map, ev, _ids| ev == FROM_BELOW }
      PokeAccess::I18n.t(:hl_farm_pen_up, :name => names(pen[2]))
    end

    # What the tile where the shiny Tauros attacks is called, or nil while Martin does not wait for it.
    def self.ambush
      $game_variables[79] == 3 ? label([:TAUROS]) : nil
    end

    # The assist's line: the pens not seen yet, the one on the north half with its place.
    def self.left
      rest = PENS.reject { |map, ev, _ids| $game_self_switches[[map, ev, "A"]] }
      list = rest.map do |map, _ev, ids|
        map == NORTH ? PokeAccess::I18n.t(:hl_farm_north, :name => names(ids)) : names(ids)
      end
      [:hl_farm_left, { :list => list.join("; ") }]
    end
  end
end

PokeAccess::Game.define("herolegacy") do
  farm = PokeAccess::HeroLegacyFarm
  [farm::FARM, farm::NORTH].each do |map|
    mechanic(:state, map) do
      auto
      farm::PENS.each do |m, id, ids|
        name id, lambda { |_ev| id == farm::FROM_BELOW && farm.below? ? nil : farm.label(ids) } if m == map
      end
      if map == farm::FARM
        name farm::AMBUSH, lambda { |_ev| farm.ambush }, :assist => true
        hide farm::FROM_BELOW, :when => lambda { |_ev| farm.below? }
        spot :at => farm::BELOW, :onto => true, :label => lambda { farm.below_label }, :when => lambda { farm.below? }
      end
      phase lambda { farm.looking? }, :quiet => true, :hint => lambda { farm.left }
    end
  end
end
