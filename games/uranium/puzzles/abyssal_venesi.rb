# Abyssal Venesi (map 71), the dream maze: a Master, drawn as a flower, rolls the good branch of its stage into variable 35
# (0 to 2) and shows Antarki at it for a moment; the stage sits in variable 30. The good branch moves on and puts variable
# 35 at 4 or leaves it; any other sends the player back beside the first Master, or from the last stage's left branch to
# where that stage begins, with the stage as it was, which only the first Master sets to 0. The branches lead to five parts
# of the map, each with the Masters of the stages that go through it.
module PokeAccess
  # The maze's part, stage and rolled branch as the assisted hints read them.
  module UraniumAbyss
    # Each Master by the part of the maze it is reached from and its stage: its event, whether it is spoken to rather than
    # stepped on, and for its branches 0, 1 and 2 the tile to stand on and the way to step from it.
    def self.masters
      { [:start, 0] => [27, false, [[12, 73, 4], [23, 71, 8], [25, 74, 6]]],
        [:west, 1] => [38, false, [[3, 72, 4], [4, 76, 2], [7, 73, 6]]],
        [:north, 1] => [66, false, [[25, 50, 2], nil, nil]],
        [:north, 2] => [77, false, [[17, 26, 4], [25, 28, 8], [25, 30, 2]]],
        [:bridge, 2] => [44, true, [nil, nil, nil]],
        [:east, 2] => [44, true, [[49, 73, 4], [54, 71, 8], [62, 70, 8]]],
        [:east, 3] => [57, false, [[45, 48, 4], [50, 48, 8], [55, 48, 8]]] }
    end

    # The events that stand for the branches, each where Antarki shows.
    def self.branches; [24, 25, 28, 37, 43, 42, 67, 78, 80, 74, 53, 54, 45, 58, 60, 59]; end

    # Where Antarki shows, on the map and from the player; nothing on the player's own tile, the branch already taken.
    def self.shown(id)
      ev = $game_map.events[id]
      place = PokeAccess::Puzzles.offset_phrase(ev.x - $game_player.x, ev.y - $game_player.y)
      place.empty? ? "" : [:ura_po_abyss_antarki, { :x => ev.x, :y => ev.y, :place => place }]
    end

    # Where the north's second stage starts: an opening to its room that only lets the player up.
    def self.opening; [25, 32, 8]; end

    def self.stage; $game_variables[30].to_i; end

    # The part of the maze the player stands in: the first room, the way over its bridge, or where the branches lead.
    def self.part
      x, y = $game_player.x, $game_player.y
      return :west if x < 12
      return :east if x > 40
      return :north if y < 70 && x > 16
      x > 26 ? :bridge : :start
    end

    # The Master that rolls the player's next branch; the first one where the stage has none in this part, as after a
    # wrong branch.
    def self.master
      masters[[part, stage]] || masters[[:start, 0]]
    end

    # The good branch rolled, as the tile to stand on and the way to step, or nil with none rolled in this part.
    def self.branch
      return opening if part == :north && stage == 2 && $game_player.y > 31
      row = masters[[part, stage]]
      drawn = $game_variables[35].to_i
      row && drawn.between?(0, 2) ? row[2][drawn] : nil
    end

    # Whether the maze is still to be gone through: the four stages, until the good branch of the last.
    def self.live?; stage.between?(0, 3); end

    # The next step: the good branch's, or the flower that rolls it.
    def self.hint
      way = branch
      return [:ura_po_abyss_hint, { :x => way[0], :y => way[1], :way => PokeAccess::Routes::Text.toward(way[2]) }] if way
      event, spoken = master
      ev = $game_map.events[event]
      [spoken ? :ura_po_abyss_speak : :ura_po_abyss_touch, { :x => ev.x, :y => ev.y }]
    end
  end
end

PokeAccess::Game.define("uranium") do
  maze = PokeAccess::UraniumAbyss

  mechanic(:state, 71) do
    auto
    arrival_hint :ura_po_abyss_rule, :once => true
    solved(nil, :quiet => true) { maze.stage > 3 }
    maze.branches.each { |id| watch :event => id, :as => "antarki", :say => lambda { maze.shown(id) } }
    name [27, 38, 44, 57, 66, 77], lambda { |ev| ev.character_name.to_s.empty? ? nil : :zo_flower }
    avoid lambda { |ev| [27, 38, 57, 66, 77].include?(ev.id) && maze.live? && !maze.branch.nil? }
    maze.masters.values.map { |row| row[2] }.flatten(1).compact.push(maze.opening).each do |step|
      spot :at => step[0, 2], :label => :ura_po_abyss_way, :assist => true, :onto => true,
           :when => lambda { maze.live? && maze.branch == step }
    end
    phase lambda { maze.live? }, :quiet => true, :hint => lambda { maze.hint }
  end
end
