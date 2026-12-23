# Lens of Truth tiles (events named with #EOT): with the puzzle assist, a :lens category offered where the map holds one
# (one to get to, while hiding), listed under :all too as the hidden area, and the hidden-area notice said once on
# arriving on one. Without it, only what the lens in use reaches is told, as it is all the screen shows; and an item
# nobody sees drawn is told with the assist alone.
class LensCategoryTest < PokeAccessTest
  Locator = PokeAccess::Locator
  Surfaces = PokeAccess::Surfaces
  # A page that hands an item over.
  ITEM = [TestCmd.new(355, ["pbItemBall(:POTION)"])]

  def setup
    super
    PokeAccess::Config.puzzle_assist = true
  end

  test "without the assist a lens tile is in no list, nor named, nor told on arriving, until the lens in use reaches it" do
    PokeAccess::Config.puzzle_assist = false
    show = on_lens_tile("#EOT SHOW")
    Surfaces.lens_tile
    assert_equal [[], true, false], [SpeakCapture.lines, Locator.hidden?(show), Locator.active_categories.include?(:lens)]
    refute_equal t(:loc_lens), Locator.target_name(show)
    reaching do
      assert_equal [false, true, t(:loc_lens)],
                   [Locator.hidden?(show), Locator.active_categories.include?(:lens), Locator.target_name(show)]
      Surfaces.reset_map_state
      Surfaces.lens_tile
      assert_equal [t(:lens_tile_here)], SpeakCapture.lines
    end
  end

  test "what the lens in use shows on a sheet or as a way through is said by what it is, a piece of the map as the hidden area" do
    warp = [TestCmd.new(201, [0, $game_map.map_id, 20, 8, 0, 0])]
    someone = World.event(:name => "#EOT SHOW", :id => 5, :x => 10, :y => 8, :sprite => "hiker")
    way = World.touch(:name => "#EOT SHOW", :id => 6, :x => 12, :y => 8, :list => warp)
    floor = World.event(:name => "#EOT SHOW", :id => 7, :x => 14, :y => 8, :sprite => "")
    floor.tile_id = 739
    lifted = World.event(:name => "#EOT HIDE", :id => 8, :x => 16, :y => 8, :sprite => "hiker")
    names = lambda { [someone, way, floor, lifted].map { |ev| Locator.target_name(ev) } }
    assert_equal [t(:loc_lens)] * 4, names.call, "not shown yet, told by the assist"
    reaching do
      assert_equal ["hiker", Locator.passage_name(way), t(:loc_lens), t(:loc_lens)], names.call
      def someone.opacity; 0; end
      assert_equal t(:loc_lens), Locator.target_name(someone), "the lens has yet to draw it"
    end
  end

  test "a spot of the lens is told while it holds something or will, with the lens in use only what is there now" do
    find = TestPage.new(:sprite => "Cofre", :list => [TestCmd.new(101, ["Un meteorito."])])
    taken = TestPage.new(:condition => { :self_switch_valid => true, :self_switch_ch => "A" })
    bare = TestPage.new(:list => [TestCmd.new(108, ["por hacer"]), TestCmd.new(0)])
    spots = [[[find, taken], 0], [[bare, find, taken], 0], [[find, taken], 1], [[bare, find, taken], 2], [[bare], 0], [[find], nil]]
    spots = spots.map { |pages, live| lens_spot(pages, live) }
    told = lambda { spots.map { |ev| [:lens, :all].map { |cat| Locator.in_category?(ev, cat) }.uniq } }
    assert_equal [[true], [true], [false], [false], [false], [true]], told.call, "the assist"
    spots.last.instance_variable_set(:@erased, true)
    assert_equal [false], told.call.last, "erased"
    PokeAccess::Config.puzzle_assist = false
    reaching { assert_equal [[true], [false], [false], [false], [false], [false]], told.call, "the lens in use" }
  end

  test "without the assist a wall the lens would lift is unlisted, a door or someone it would lift is said as seen" do
    PokeAccess::Config.puzzle_assist = false
    wall = World.event(:name => "#EOT HIDE", :id => 5, :x => 10, :y => 8, :sprite => "Paredes")
    door = World.touch(:name => "#EOT HIDE", :id => 6, :x => 12, :y => 8, :sprite => "Doors8",
                       :list => [TestCmd.new(201, [0, 9, 1, 1])])
    someone = World.event(:name => "#EOT HIDE", :id => 7, :x => 14, :y => 8, :sprite => "hiker")
    assert_equal [true, false, false, true],
                 [wall, door, someone].map { |ev| Locator.hidden?(ev) }.push(Locator.in_category?(door, :exits))
    refute_match(/EOT/, Locator.target_name(door))
  end

  test "an item nobody sees drawn is listed with the assist alone, or once the player names it; a drawn one, always" do
    buried = World.touch(:name => "HiddenItem", :id => 5, :x => 10, :y => 8, :trigger => 0, :list => ITEM)
    drawn = World.touch(:name => "HiddenItem", :id => 6, :x => 11, :y => 8, :trigger => 0, :sprite => "Object ball", :list => ITEM)
    assert_equal [[false, false], t(:loc_hidden_item)],
                 [[buried, drawn].map { |ev| Locator.hidden?(ev) }, Locator.target_name(buried)]
    PokeAccess::Config.puzzle_assist = false
    assert_equal [true, false], [buried, drawn].map { |ev| Locator.hidden?(ev) }
    refute_includes [t(:loc_hidden_item), "Hidden Item", "HiddenItem"], Locator.target_name(drawn)
    PokeAccess::Tags.set($game_map.map_id, 5, "Poción del jardín")
    assert_equal false, Locator.hidden?(buried)
  ensure
    PokeAccess::Tags.delete($game_map.map_id, 5)
  end

  test "an item on a glint that blinks stays listed through its blank frames, one on a sheet with nothing drawn does not" do
    PokeAccess::Config.puzzle_assist = false
    drawing("Blink" => [1], "Blank" => []) do
      glint = World.touch(:name => "HiddenItem", :id => 5, :x => 10, :y => 8, :trigger => 0, :sprite => "Blink", :list => ITEM)
      blank = World.touch(:name => "HiddenItem", :id => 6, :x => 11, :y => 8, :trigger => 0, :sprite => "Blank", :list => ITEM)
      assert_equal [false, true], [Locator.hidden?(glint), Locator.hidden?(blank)]
      refute_equal t(:loc_hidden_item), Locator.target_name(glint)
    end
  end

  test "a bump against an unseen item sounds as the wall, and as something to use with the assist or once it is drawn" do
    feedback = PokeAccess::Sound::Feedback
    buried = World.touch(:name => "HiddenItem", :id => 5, :x => 10, :y => 8, :trigger => 0, :list => ITEM)
    drawn = World.touch(:name => "HiddenItem", :id => 6, :x => 11, :y => 8, :trigger => 0, :sprite => "Object ball", :list => ITEM)
    ahead = lambda { |ev| facing(ev) { feedback.interact_ahead? } }
    assert_equal [true, true], [ahead.call(buried), ahead.call(drawn)]
    PokeAccess::Config.puzzle_assist = false
    assert_equal [false, true], [ahead.call(buried), ahead.call(drawn)]
  end

  test "an event named with #EOT is a lens tile, whatever else its name says" do
    broken = Object.new
    def broken.name; raise ArgumentError, "no name"; end
    { "Misterio#EOT_HIDE" => true, "#EOT HIDE" => true, "EV010" => false, "#eot" => false, "" => false }.each do |name, want|
      assert_equal want, Locator.lens_tile?(World.event(:name => name, :id => 5)), "named #{name.inspect}"
    end
    assert_equal false, Locator.lens_tile?(broken), "an event whose name cannot be read"
  end

  test "a lens tile with no sprite falls in :lens and under :all alone, a person in :people and under :all" do
    lens = World.touch(:name => "Misterio#EOT_HIDE", :id => 5, :x => 10, :y => 8, :trigger => 0, :sprite => "",
                       :list => [TestCmd.new(121, [5, 5, 0])])
    person = World.event(:name => "EV010", :id => 6, :x => 3, :y => 3)
    { [lens, :lens] => true, [lens, :all] => true, [lens, :people] => false, [lens, :objects] => false,
      [lens, :extras] => false, [lens, :signs] => false, [lens, :exits] => false,
      [person, :lens] => false, [person, :all] => true, [person, :people] => true }.each do |(ev, cat), want|
      assert_equal want, Locator.in_category?(ev, cat), "#{ev.name} in #{cat}"
    end
  end

  test "the player's category for a lens tile wins over :lens, and keeps it under :all" do
    lens = World.event(:name => "Misterio#EOT_HIDE", :id => 5, :x => 10, :y => 8)
    PokeAccess::Tags.set_category($game_map.map_id, 5, :people)
    assert_equal [false, true, true],
                 [Locator.in_category?(lens, :lens), Locator.in_category?(lens, :people), Locator.in_category?(lens, :all)]
  ensure
    PokeAccess::Tags.delete($game_map.map_id, 5)
  end

  test "a lens tile is said as the hidden area" do
    lens = World.event(:name => "Misterio#EOT_HIDE", :id => 5, :x => 10, :y => 8)
    assert_equal PokeAccess::I18n.t(:loc_lens), Locator.target_name(lens)
  end

  test ":lens is offered only on a map that holds a lens tile, after the configured categories" do
    base = PokeAccess::Config.categories
    assert_equal base, Locator.active_categories, "a map with none"
    World.event(:name => "Misterio#EOT_HIDE", :id => 5, :x => 10, :y => 8)
    assert_equal base + [:lens], Locator.active_categories, "a map with one"
    $game_map.events.delete(5)
    assert_equal base, Locator.active_categories, "the tile gone"
  end

  test "a :lens put among the configured categories is offered only where the map holds a lens tile, and once" do
    with_categories(PokeAccess::Config.categories + [:lens]) do
      assert_equal false, Locator.active_categories.include?(:lens), "a map with none"
      World.event(:name => "Misterio#EOT_HIDE", :id => 5, :x => 10, :y => 8)
      assert_equal 1, Locator.active_categories.count(:lens), "a map with one"
    end
  end

  test "a map with no lens tile holds none, nor does the game before it has a map" do
    World.event(:name => "EV010", :id => 6, :x => 3, :y => 3)
    assert_equal false, Locator.any_lens_tile?, "a map with a person alone"
    without_map { assert_equal false, Locator.any_lens_tile?, "no map" }
  end

  test "a map whose events cannot be read holds no lens tile" do
    World.event(:name => "Misterio#EOT_HIDE", :id => 5, :x => 10, :y => 8)
    unreadable_events { assert_equal false, Locator.any_lens_tile? }
  end

  test "while hiding the targets one cannot interact with, a :lens offered has its tile to list" do
    World.event(:name => "Misterio#EOT_HIDE", :id => 5, :x => 10, :y => 8, :sprite => "")
    PokeAccess::Config.hide_noninteractive = true
    assert_equal false, Locator.active_categories.include?(:lens) && listed(:lens).empty?
  end

  test "while hiding, :lens is left out when its only tiles cannot be got to" do
    sealed_room
    World.event(:name => "#EOT HIDE", :id => 7, :x => 29, :y => 5)
    PokeAccess::Config.hide_unreachable = :unreachable
    assert_equal false, Locator.active_categories.include?(:lens)
  end

  test "with hiding off, :lens is offered though its tiles cannot be got to" do
    sealed_room
    World.event(:name => "#EOT HIDE", :id => 7, :x => 29, :y => 5)
    assert_equal true, Locator.active_categories.include?(:lens)
  end

  test "while hiding, :lens is offered when one of its tiles can be got to, and lists that one alone" do
    sealed_room
    World.event(:name => "#EOT HIDE", :id => 7, :x => 29, :y => 5)
    World.event(:name => "#EOT HIDE", :id => 8, :x => 10, :y => 5)
    PokeAccess::Config.hide_unreachable = :unreachable
    assert_equal true, Locator.active_categories.include?(:lens), "offered"
    assert_equal [8], listed(:lens).map { |t| t.id }, "listing only the tile the player can get to"
  end

  test "while hiding, :lens comes at the next frame once the person in the way to its tile leaves the map" do
    hpa_fresh_grid(["##########", "#@.....#.#", "#........#", "##########"])
    World.event(:name => "#EOT HIDE", :id => 7, :x => 8, :y => 1)
    World.event(:kind => :npc, :id => 9, :x => 7, :y => 2).blocking = true
    PokeAccess::Config.hide_unreachable = :unreachable
    assert_equal false, Locator.active_categories.include?(:lens), "the way to the tile shut"
    $game_map.events.delete(9)
    assert_equal false, Locator.active_categories.include?(:lens), "the same frame"
    World.next_frame
    assert_equal true, Locator.active_categories.include?(:lens), "the next frame"
  end

  test "while hiding, :lens is offered while the regions cannot tell yet" do
    sealed_room
    World.event(:name => "#EOT HIDE", :id => 7, :x => 29, :y => 5)
    PokeAccess::Config.hide_unreachable = :unreachable
    PokeAccess::Config.route_limit = :time
    PokeAccess::Config.route_budget_ms = -1000
    assert_equal true, Locator.active_categories.include?(:lens), "offered"
    assert_equal false, PokeAccess::Routes::Regions.foot.done?, "the regions' walk being cut short"
  end

  test "while hiding, :lens is offered when asking whether its tiles can be got to fails" do
    sealed_room
    World.event(:name => "#EOT HIDE", :id => 7, :x => 29, :y => 5)
    PokeAccess::Config.hide_unreachable = :unreachable
    failing_reach { assert_equal true, Locator.active_categories.include?(:lens) }
  end

  test "arriving on a lens tile says the hidden area, queued" do
    on_lens_tile
    Surfaces.lens_tile
    assert_equal [[PokeAccess::I18n.t(:lens_tile_here), false]], SpeakCapture.log
  end

  test "the frames that follow on the lens tile say nothing" do
    on_lens_tile
    Surfaces.lens_tile
    SpeakCapture.clear
    3.times { Surfaces.lens_tile }
    assert_nothing_spoken
  end

  test "coming back onto a lens tile says the hidden area again" do
    on_lens_tile
    Surfaces.lens_tile
    $game_player.x += 1
    Surfaces.lens_tile
    $game_player.x -= 1
    SpeakCapture.clear
    Surfaces.lens_tile
    assert_equal [PokeAccess::I18n.t(:lens_tile_here)], SpeakCapture.lines
  end

  test "arriving on a tile whose event is no lens tile says nothing" do
    World.event(:name => "EV010", :id => 5, :x => $game_player.x, :y => $game_player.y)
    Surfaces.reset_map_state
    SpeakCapture.clear
    Surfaces.lens_tile
    assert_nothing_spoken
  end

  test "the hidden-area notice looks at the map's events once per tile entered, not at every frame" do
    on_lens_tile
    counting_looks do |looks|
      4.times { Surfaces.lens_tile }
      $game_player.x += 1
      Surfaces.lens_tile
      $game_player.x -= 1
      Surfaces.lens_tile
      assert_equal 3, looks[0], "one look on arrival, one off the tile, one back on it"
    end
  end

  test "the hidden-area notice says nothing when the map's events cannot be read" do
    on_lens_tile
    failing_looks { Surfaces.lens_tile }
    assert_nothing_spoken
  end

  private

  def t(key); PokeAccess::I18n.t(key); end

  # A 32x12 map: an open room with the player at (1, 1), and a strip at x 29 and 30 walled off from it.
  def sealed_room
    rows = ["#" * 32, "#@" + "." * 26 + "#..#"]
    9.times { rows.push("#" + "." * 27 + "#..#") }
    rows.push("#" * 32)
    hpa_fresh_grid(rows)
  end

  # An event the lens shows, on one of its pages by its index, or with none live.
  def lens_spot(pages, live)
    ev = TestGameEvent.new(:name => "#EOT SHOW", :id => 5, :x => 10, :y => 8, :pages => pages, :active_page => pages[live || 0])
    { :@active => nil, :@list => nil, :@character_name => "" }.each { |k, v| ev.instance_variable_set(k, v) } if live.nil?
    ev
  end

  # A lens tile under the player, that a page hides something at, nothing said or remembered yet; its event.
  def on_lens_tile(name = "Misterio#EOT_HIDE")
    ev = World.touch(:name => name, :id => 5, :x => $game_player.x, :y => $game_player.y, :trigger => 0, :sprite => "",
                     :list => [TestCmd.new(121, [5, 5, 0])])
    Surfaces.reset_map_state
    SpeakCapture.clear
    ev
  end

  # Runs the block with the sheets drawing only in those columns ({ sheet => [pattern, ...] }), put back after.
  def drawing(sheets)
    real = Locator.method(:frame_drawn?)
    Locator.define_singleton_method(:frame_drawn?) { |name, _dir, pattern| sheets.key?(name) ? sheets[name].include?(pattern) : true }
    yield
  ensure
    Locator.define_singleton_method(:frame_drawn?, real)
  end

  # Runs the block with the player facing ev, put back after.
  def facing(ev)
    feedback = PokeAccess::Sound::Feedback
    real = feedback.method(:facing)
    feedback.define_singleton_method(:facing) { [ev, ev.x, ev.y] }
    yield
  ensure
    feedback.define_singleton_method(:facing, real)
  end

  # Runs the block with the lens in use reaching every event, put back after.
  def reaching
    lens = PokeAccess::World::Lens
    real = lens.method(:reaches?)
    lens.define_singleton_method(:reaches?) { |_ev| true }
    yield
  ensure
    lens.define_singleton_method(:reaches?, real)
  end

  # The targets the locator lists in category cat, rebuilt now, the category shown put back after.
  def listed(cat)
    was = Locator.instance_variable_get(:@cat_id)
    Locator.instance_variable_set(:@cat_id, cat)
    Locator.rebuild_targets
    Locator.instance_variable_get(:@targets)
  ensure
    Locator.instance_variable_set(:@cat_id, was)
  end

  # Runs the block with the configured categories set to cats, put back after.
  def with_categories(cats)
    was = PokeAccess::Config.categories
    PokeAccess::Config.categories = cats
    yield
  ensure
    PokeAccess::Config.categories = was
  end

  # Runs the block with no map loaded, as before the game has one.
  def without_map
    was = $game_map
    $game_map = nil
    yield
  ensure
    $game_map = was
  end

  # Runs the block with Routes::Planner.reach raising, the real one put back after.
  def failing_reach
    planner = PokeAccess::Routes::Planner
    real = planner.method(:reach)
    planner.define_singleton_method(:reach) { |*_a| raise IOError, "the regions cannot be read" }
    yield
  ensure
    planner.define_singleton_method(:reach, real)
  end

  # Runs the block with the map's events unreadable (nil, as a map not set up yet), the map's own reader put back after.
  def unreadable_events
    $game_map.define_singleton_method(:events) { nil }
    yield
  ensure
    $game_map.singleton_class.send(:remove_method, :events)
  end

  # Runs the block with Control.event_at counting its calls in looks[0], the real one put back after.
  def counting_looks
    ctl = PokeAccess::Control
    real = ctl.method(:event_at)
    looks = [0]
    ctl.define_singleton_method(:event_at) { |x, y| looks[0] += 1; real.call(x, y) }
    yield looks
  ensure
    ctl.define_singleton_method(:event_at, real)
  end

  # Runs the block with Control.event_at raising, the real one put back after.
  def failing_looks
    ctl = PokeAccess::Control
    real = ctl.method(:event_at)
    ctl.define_singleton_method(:event_at) { |_x, _y| raise IOError, "the events cannot be read" }
    yield
  ensure
    ctl.define_singleton_method(:event_at, real)
  end
end
