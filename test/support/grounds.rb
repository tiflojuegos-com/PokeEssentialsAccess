# A map whose tiles are bare terrain tags, for the grounds a profile names (games/<profile>/terrain.rb).
module GroundsHelpers
  # tags: [x, y] => a tag number, or its three layers; as a tile's id is its tag, the map is its own tileset.
  class GroundsMap
    attr_accessor :map_id, :tileset_name

    def initialize(tags); @tags = tags; end
    def width; 12; end
    def height; 2; end
    def valid?(x, y); x >= 0 && y >= 0 && x < width && y < height; end
    def data; self; end
    def [](x, y, layer); layers(x, y)[layer]; end
    def terrain_tags; @terrain_tags ||= Hash.new { |_h, id| id }; end
    def terrain_tag(x, y, *_bridge); tag_of(layers(x, y).reverse.find { |t| t != 0 && !skipped(t) } || 0); end

    # The tags the game's own terrain_tag passes over, and the tag object of a number: a game's stand-in overrides them.
    def skipped(_tag); false; end
    def tag_of(number); number; end

    private

    def layers(x, y)
      t = @tags[[x, y]] || 0
      t.is_a?(Array) ? t : [t, 0, 0]
    end
  end

  # The labels a profile's terrain file gives a row of tags on a map, with its encounters.
  def ground_labels(tags, options = {})
    held = [$game_map, $PokemonEncounters]
    map = (options[:map] || GroundsMap).new(tags.each_with_index.inject({}) { |h, (t, x)| h.merge([x, 0] => t) })
    map.map_id = options[:id] || 950
    map.tileset_name = options[:tileset]
    $game_map = map
    $PokemonEncounters = options[:encounters]
    PokeAccess::World.reset!
    (0...tags.length).map { |x| PokeAccess::World::Terrain.label(x, 0) }
  ensure
    $game_map, $PokemonEncounters = held
    PokeAccess::World.reset!
  end
end
