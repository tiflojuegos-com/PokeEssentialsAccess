module PokeAccess
  # Uranium's region map is two maps joined at an edge (REGIONMAPRELATIVEPOSITIONS), drawn with an arrow where the other
  # one begins: pushing on past the edge redraws the screen with it. The arrow is said as the map opens or changes and
  # on the squares it stands by, and a jump with nowhere left to fly to that way goes to the edge.
  module UraniumRegions
    # The numpad direction of each arrow, by the jump key that way and by its label.
    KEYS = { 2 => :down, 4 => :left, 6 => :right, 8 => :up }
    LABELS = { 2 => :ura_map_on_down, 4 => :ura_map_on_left, 6 => :ura_map_on_right, 8 => :ura_map_on_up }

    # The regions beside the one on show, as [region, numpad direction]; none on a map that does not scroll.
    def self.neighbours(scene)
      return [] unless PokeAccess.ivar(scene, :@canscroll)
      (PokeAccess.const_at("REGIONMAPRELATIVEPOSITIONS") || {})[PokeAccess.ivar(scene, :@region)] || []
    end

    # What the arrow toward a neighbour says, with the region's name.
    def self.line(neighbour)
      name = (pbGetMessage(PokeAccess.const_at("MessageTypes::RegionNames"), neighbour[0]) rescue "")
      PokeAccess::I18n.t(LABELS[neighbour[1]], :region => PokeAccess.clean(name.to_s)).strip
    end

    # The square's column or row on the edge a direction leads out of, as [axis, value].
    def self.edge(scene, dir)
      k = scene.class
      { 2 => [1, k::BOTTOM], 4 => [0, k::LEFT], 6 => [0, k::RIGHT], 8 => [1, k::TOP] }[dir]
    end

    # The arrows a square stands by, as words.
    def self.marks(scene, x, y)
      near = neighbours(scene).select do |n|
        axis, value = edge(scene, n[1])
        [x, y][axis] == value
      end
      near.map { |n| line(n) }
    end

    # The square the player's head is drawn on, as [x, y], or nil on the map that does not hold it.
    def self.player_square(scene)
      head = PokeAccess.sprite(scene, "player")
      map = PokeAccess.sprite(scene, "map")
      return nil unless head && map
      w = scene.class::SQUAREWIDTH
      h = scene.class::SQUAREHEIGHT
      [(head.x + w / 2 - (Graphics.width - map.bitmap.width) / 2) / w,
       (head.y + h / 2 - (Graphics.height - map.bitmap.height) / 2) / h]
    end

    # The arrows drawn on a map as it is shown, less those its first square said.
    def self.arrows(scene)
      said = marks(scene, PokeAccess.ivar(scene, :@mapX), PokeAccess.ivar(scene, :@mapY))
      neighbours(scene).map { |n| line(n) }.reject { |l| said.include?(l) }
    end

    # Whether a jump took the cursor to the edge: with no place to fly to that way and another map beyond it.
    def self.to_edge(scene, dir)
      town = PokeAccess::TownMap
      here = town.cursor(scene)
      beyond = neighbours(scene).find { |n| KEYS[n[1]] == dir }
      return false unless beyond && here && here[0] && town.nearest(town.fly_cache(scene), here[0], here[1], dir).nil?
      axis, value = edge(scene, beyond[1])
      return false if here[axis] == value
      at = here.dup
      at[axis] = value
      town.move(scene, at[0], at[1])
    end
  end
end

PokeAccess::Game.define("uranium") do
  # The places to fly to are those of the map on show.
  before("PokemonRegionMapScene", :pbShowMap) { |scene, _a| PokeAccess::TownMap.opened(scene) }
  after("PokemonRegionMapScene", :pbShowMap, :hook_container => true) do |scene, _r, _a|
    lines = PokeAccess::UraniumRegions.arrows(scene)
    PokeAccess.speak(PokeAccess.sentences(lines), false) unless lines.empty?
  end
  override("PokeAccess::RegionMap", :player_square?) do |_mod, _original, args|
    PokeAccess::UraniumRegions.player_square(args[0]) == [args[1], args[2]]
  end
  override("PokeAccess::RegionMap", :square_marks) do |_mod, original, args|
    original.call.dup.concat(PokeAccess::UraniumRegions.marks(args[0], args[1], args[2]))
  end
  override("PokeAccess::TownMap", :jump) do |_mod, original, args|
    PokeAccess::UraniumRegions.to_edge(args[0], args[1]) || original.call
  end
end
