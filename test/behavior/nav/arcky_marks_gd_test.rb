# Arcky's region map (Decades, Hero Legacy, Royal): the species grid said as its icons show each species, the encounter
# table with its type, what the map's mode marks on a square, a quest's card, the corner's own notes, the key box, the
# marked squares J/K/L/I jump between, and the player's head and the fly icons on core's line for a square. Gamedata pass.
class ArckyMarksGdTest < PokeAccessTest
  Arcky = PokeAccess::ArckyRegionMap
  Region = PokeAccess::RegionMap
  Layer = Struct.new(:visible)
  Tone = Struct.new(:gray)
  Tint = Struct.new(:red, :green, :blue, :alpha)
  Icon = Struct.new(:species, :tone, :color)
  Box = Struct.new(:sub, :shown) do
    def isSubTwo; sub == 2; end
    def isShown; shown ? true : false; end
    def isUpdated; false; end
  end
  # The rows of the panel's second page as getSpeciesInfoPageTwo lays them out: [text, source, x, y].
  COUNTS = [["This Area", :positions, 100, 10], ["Global", :positions, 200, 10], ["Seen", :positions, 10, 30],
            ["3", :positions, 100, 30], ["9", :positions, 200, 30], ["Caught", :positions, 10, 50],
            ["1", :positions, 100, 50], ["2", :positions, 200, 50]]

  def setup
    super
    Object.const_set(:Settings, Module.new) unless Object.const_defined?(:Settings)
    ::Settings.const_set(:BERRIES_ON_MAP_SHOW_PRIORITY, [:ReadyToPick, :HasPests, :NeedsWater, :HasWeeds])
  end

  def teardown
    ::Settings.send(:remove_const, :BERRIES_ON_MAP_SHOW_PRIORITY)
    PokeAccess::TownMap.closed(nil)
    super
  end

  test "the grid says a caught or seen species by the bar's name, and one never met as unknown" do
    scene = grid
    bar(scene, "Alolan Raichu")
    Arcky.species(scene, 0)
    Arcky.species(scene, 1)
    bar(scene, "Route 1 1/3")
    Arcky.species(scene, 2)
    lines = SpeakCapture.lines
    assert_match(/\AAlolan Raichu.*#{t(:dex_caught)}/, lines[0])
    assert_match(/\AAlolan Raichu.*#{t(:dex_seen)}/, lines[1])
    assert_match(/\A#{t(:dex_unknown)}/, lines[2])
    refute_match(/MEW|Route/, lines[2])
  end

  test "a species drawn as its black silhouette is said unknown after the name the bar gives it, and never as seen" do
    scene = grid
    scene.instance_variable_get(:@encSprites)[1].color = Tint.new(0, 0, 0, 255)
    bar(scene, "Pikachu")
    Arcky.species(scene, 1)
    assert_match(/\APikachu #{t(:dex_unknown)}/, SpeakCapture.lines[0])
    refute_match(/#{t(:dex_seen)}/, SpeakCapture.lines[0])
    assert_equal [:dex_caught, :dex_unknown, :dex_unknown], Arcky.shown_species(scene, [:RAICHU, :PIKACHU, :MEW]).map { |e| e[1] }
  end

  test "the grid's bar line for the cell just said is not said again" do
    scene = grid
    bar(scene, "Pikachu")
    Arcky.species(scene, 1)
    Arcky.place_bar("Species 2/3")
    refute PokeAccess::Cursor.changed?(nil, :regionmap, "Species 2/3")
    Arcky.place_bar("Route 9")
    assert PokeAccess::Cursor.changed?(nil, :regionmap, "Route 9")
  end

  test "the panel's second page is said as it turns, each figure after its column's head" do
    scene = grid
    bar(scene, "Pikachu")
    Arcky.species(scene, 0)
    SpeakCapture.clear
    Arcky.species(scene, 0, 1, COUNTS)
    Arcky.species(scene, 0, 1, COUNTS)
    assert_equal [["Seen: This Area 3, Global 9. Caught: This Area 1, Global 2", true]], SpeakCapture.log
  end

  test "an encounter table says its page, its type and its species, unknown ones as unknown" do
    scene = grid(1)
    bar(scene, "Route 1 2/3", "Page 1/2", "Land")
    Arcky.table(scene)
    line = SpeakCapture.lines[0]
    assert_match(/\APage 1\/2\. .*Land/, line)
    refute_match(/MEW/, PokeAccess::Info.info_text)
    assert_match(/\ARoute 1 2\/3/, PokeAccess::Info.info_text)
  end

  test "the table drawn behind the grid's cursor is left to the grid" do
    scene = grid(2)
    bar(scene, "Route 1", "Page 1/2", "Land")
    Arcky.table(scene)
    assert_nothing_spoken
  end

  test "a square's mark is said once per visit, with its berries' state in their mode" do
    scene = map(3)
    Arcky.marked("Oran Berry")
    Arcky.marked("")
    Arcky.marked("Oran Berry")
    Arcky.marked("Cheri Berry")
    ready = t(:berry_ready)
    assert_equal [["Oran Berry, #{ready}", false], ["Cheri Berry, #{ready}", false]], SpeakCapture.log
    scene.instance_variable_set(:@mapX, 5)
    Arcky.marked("Oran Berry")
    assert_equal "Oran Berry", SpeakCapture.lines.last
  end

  test "Ctrl+T says a square's marks after it, those of its mode alone" do
    scene = map(3)
    PokeAccess::Info.set_info(:text, nil, "Route 5")
    2.times { Arcky.marked("Oran Berry") }
    Arcky.marked("")
    Arcky.marked("Cheri Berry")
    ready = t(:berry_ready)
    assert_equal "Route 5. Oran Berry, #{ready}, Cheri Berry, #{ready}", PokeAccess::Info.row_text
    scene.instance_variable_set(:@mode, 2)
    Arcky.marked("")
    assert_equal "Route 5", PokeAccess::Info.row_text, "in a mode that marks nothing there"
    PokeAccess::Info.set_info(:text, nil, "Route 6")
    scene.instance_variable_set(:@mapX, 5)
    Arcky.marked("Lost Skiddo")
    assert_equal "Route 6. Lost Skiddo", PokeAccess::Info.row_text
  end

  test "a card is said whole under the bar's name and kept for the info key" do
    scene = map(2)
    bar(scene, "")
    PokeAccess.sprite(scene, "mapbottom").instance_variable_set(:@previewName, "Lost Skiddo")
    Arcky.card_note("outside a card")
    Arcky.card_start
    Arcky.card_note("Which quest would you like to view info about?")
    Arcky.marked("Lost Skiddo")
    Arcky.card_note("<c2=7FFF0000>Find it")
    Arcky.card_note("Route 24")
    Arcky.card_end(scene)
    assert_equal [["Lost Skiddo. Find it. Route 24", true]], SpeakCapture.log
    assert_equal "Lost Skiddo. Find it. Route 24", PokeAccess::Info.info_text
  end

  test "turning down the list of a square with several cards says nothing and leaves the info keys on the square" do
    scene = square(map(2), "Route 5", "Lab")
    Arcky.card_start
    Arcky.marked("Lost Skiddo")
    Arcky.card_note("Find it")
    Arcky.card_end(scene)
    SpeakCapture.clear
    PokeAccess::RegionMap.remember_details(scene, 4, 6)
    Arcky.card_start
    Arcky.card_note("Which quest would you like to view info about?")
    Arcky.card_end(scene)
    assert_nothing_spoken
    assert_equal ["Lab", "Route 5, Lab"], [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
  end

  test "a card's own name is no mark of the square, which the info keys go back to as its box closes" do
    scene = square(map(2), "Route 5", "Lab")
    box = scene.instance_variable_set(:@previewBox, Box.new(nil, true))
    PokeAccess::RegionMap.remember_details(scene, 4, 6)
    Arcky.marked("2 Active Quests")
    Arcky.card_start
    Arcky.marked("Quest: Lost Skiddo")
    Arcky.card_note("Find it")
    bar(scene, "")
    Arcky.card_end(scene)
    assert_equal ["2 Active Quests", "Find it"], SpeakCapture.lines
    Arcky.card_closed(scene)
    assert_equal ["Find it", nil], [PokeAccess::Info.info_text, PokeAccess::Info.row_text], "its box still up"
    box.shown = false
    Arcky.card_closed(scene)
    Arcky.marked("2 Active Quests")
    assert_equal ["Lab", "Route 5, Lab. 2 Active Quests"], [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
    assert_equal 2, SpeakCapture.lines.length, "nothing said again"
  end

  test "the corner's own note is said as the mode, a mode of the plugin's left to its reader" do
    scene = map(0)
    corner = Object.new
    scene.instance_variable_get(:@sprites)["modeName"] = Struct.new(:bitmap).new(corner)
    Arcky.corner_note(corner, [["Normal Mode", 0, 0]])
    Arcky.corner_note(Object.new, [["Elsewhere", 0, 0]])
    Arcky.corner_note(corner, [["Zoom Mode", 0, 0]])
    Arcky.corner_note(corner, [["Zoom Mode", 0, 0]])
    assert_equal [[t(:arm_mode, :m => "Zoom Mode"), false]], SpeakCapture.log
  end

  test "each action of the key box is said with its key the first time it is offered" do
    scene = map(0)
    def scene.convertButtonToString(b); b.to_s; end
    offer(scene, [{ :button => "Z", :text => "Change Mode" }, { :text => "no key" }])
    offer(scene, [{ :button => "Z", :text => "Change Mode" }, { :button => "A", :text => "Quick Fly" }])
    assert_equal ["Z: Change Mode", "A: Quick Fly"], SpeakCapture.lines
  end

  test "the marked squares are the mode's" do
    assert_equal [[4, 6]], Arcky.marked_squares(map(3))
    assert_equal [[1, 2]], Arcky.marked_squares(map(5))
    assert_equal [[8, 9]], Arcky.marked_squares(map(0))
  end

  test "the roaming mode's squares are the active roaming Pokémon's places on this region's map" do
    scene = map(4)
    def scene.getActiveRoaming(pos); pos[0] != 1; end
    def scene.getRoamingTownMapPos(pos); pos[1] == 30 ? nil : [0, pos[1], 7]; end
    with_roaming(0 => 10, 1 => 20, 2 => 30) { assert_equal [[10, 7]], Arcky.marked_squares(scene) }
  end

  test "the map jumps between its marks at its own size alone, and says there is none by the mode" do
    scene = map(5)
    assert Arcky.jumpable?(scene)
    assert_equal :arm_no_mark, PokeAccess::TownMap.none_key(scene)
    assert_equal :tm_no_fly, PokeAccess::TownMap.none_key(map(0))
    scene.instance_variable_set(:@zoomLevel, 2)
    refute Arcky.jumpable?(scene)
  end

  test "the opening square is said as the player's, whose head the plugin draws among its map's sprites, and so again" do
    scene = drawn_map(0, true)
    Region.announce(scene, "Beatha Town", 4, 6)
    Region.opened(scene)
    cursor_to(scene, 5, 6, "Route 1")
    cursor_to(scene, 4, 6, "Beatha Town")
    assert_equal [["Beatha Town", false], [t(:rmap_you), false], ["Route 1", true], ["Beatha Town, #{t(:rmap_you)}", true]],
                 SpeakCapture.log
  end

  test "a head the plugin hides, or does not draw on another region's map, is not said" do
    [false, nil].each do |head|
      SpeakCapture.clear
      scene = drawn_map(0, head)
      Region.announce(scene, "Beatha Town", 4, 6)
      Region.opened(scene)
      assert_equal ["Beatha Town"], SpeakCapture.lines, head.inspect
    end
  end

  test "the fly mode says the squares of a place the player can fly to, and neither a greyed icon's nor another mode's" do
    scene = drawn_map(1, nil)
    said = [[4, 6], [5, 6], [8, 9], [1, 1]].map { |x, y| Region.fly_here?(scene, x, y) }
    assert_equal [true, true, false, false], said
    Region.announce(scene, "Beatha Town", 4, 6)
    scene.instance_variable_set(:@mode, 0)
    Region.announce(scene, "Beatha Town", 4, 6)
    assert_equal ["Beatha Town, #{t(:brm_fly)}", "Beatha Town"], SpeakCapture.lines
  end

  test "the place the plugin asks for of the player's square as it opens is not said with the cursor on another" do
    scene = drawn_map(0, true)
    Region.announce(scene, "Beatha Town", 4, 6)
    Region.announce(scene, "Route 9", 3, 6)
    Region.opened(scene)
    assert_equal ["Beatha Town", t(:rmap_you)], SpeakCapture.lines
  end

  private

  # The open map in one of its modes, as the plugin lays it: the head on its map's sprites, shown or hidden, or absent for
  # nil; and two places with a fly icon, one of two squares the player has reached and one out of reach, greyed.
  def drawn_map(mode, head)
    scene = map(mode)
    layers = { "map" => Layer.new(true), "FlyIcons" => Layer.new(mode == 1) }
    layers["player"] = Layer.new(head) unless head.nil?
    reached = { :name => "mapFly", :x => 4.5, :y => 6.0, :originalpos => [{ :x => 4, :y => 6 }, { :x => 5, :y => 6 }] }
    greyed = { :name => "mapFlyDis", :x => 8.0, :y => 9.0, :originalpos => [{ :x => 8, :y => 9 }] }
    scene.instance_variable_set(:@spritesMap, layers)
    scene.instance_variable_set(:@mapInfo, { :BeathaTown => { :flyicons => [reached] }, :Peak => { :flyicons => [greyed] },
                                             :Route1 => { :flyicons => [] } })
    scene
  end

  # Moves the map's cursor to a square and asks for its place, as the map's loop does.
  def cursor_to(scene, x, y, name)
    scene.instance_variable_set(:@mapX, x)
    scene.instance_variable_set(:@mapY, y)
    Region.announce(scene, name, x, y)
  end

  # The grid of a map with three species: one caught, one seen, one never met.
  def grid(sub = 2)
    icons = [Icon.new(:RAICHU, Tone.new(0)), Icon.new(:PIKACHU, Tone.new(255)), Icon.new(nil, Tone.new(0))]
    World.stub_scene(:@list => [:RAICHU, :PIKACHU, :MEW], :@encSprites => icons, :@extendedBox => Box.new(sub),
                     :@sprites => { "mapbottom" => Object.new })
  end

  # What the bottom bar holds: its name, place and detail.
  def bar(scene, name, place = "", detail = "")
    sprite = PokeAccess.sprite(scene, "mapbottom")
    unless sprite
      sprite = Object.new
      scene.instance_variable_get(:@sprites)["mapbottom"] = sprite
    end
    sprite.instance_variable_set(:@mapname, name)
    sprite.instance_variable_set(:@maplocation, place)
    sprite.instance_variable_set(:@mapdetails, detail)
  end

  # The open map in one of its modes with the cursor on (4, 6), where a ready berry grows.
  def map(mode)
    scene = World.stub_scene(:@mode => mode, :@mapX => 4, :@mapY => 6, :@region => 0, :@berryIcons => { [0, 4, 6] => 0 },
                             :@trainerData => [{ :mapX => 1, :mapY => 2 }], :@sprites => {},
                             :@modeInfo => { :normal => { :text => "Normal Mode" } })
    def scene.adjustPosX(x, _add = false, _region = 0); x; end
    def scene.adjustPosY(y, _add = false, _region = 0); y; end
    def scene.getFlyLocations; [{ :x => 8, :y => 9 }]; end
    PokeAccess::TownMap.opened(scene)
    scene
  end

  # Gives the map a place and a detail for its squares.
  def square(scene, place, detail)
    scene.define_singleton_method(:pbGetMapLocation) { |_x, _y| place }
    scene.define_singleton_method(:pbGetMapDetails) { |_x, _y| detail }
    scene
  end

  # The roaming Pokemon's maps by their number, as $PokemonGlobal keeps them.
  def with_roaming(places)
    was = $PokemonGlobal
    $PokemonGlobal = Struct.new(:roamPosition).new(places)
    yield
  ensure
    $PokemonGlobal = was
  end

  def offer(scene, actions)
    scene.instance_variable_set(:@prevAvActions, actions)
    Arcky.actions(scene)
  end

  def t(key, vars = {}); PokeAccess::I18n.t(key, vars); end
end
