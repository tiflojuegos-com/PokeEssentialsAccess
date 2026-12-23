require File.join(Harness::ROOT, "test", "support", "slow_answers")

# Dark Horizon's puzzles of several steps played from what the assist says and lists (games/darkhorizon/puzzles/): the places
# of many rooms (Shadow HQ, the Shadow Factory, the Shadow Lab, Mirage Mansion, Faraway Island) from each room and each state a
# player can be in, taking the step given until the end; Shadow HQ's box room by the pushes its key says, from its start and
# after wrong ones; and Gateon Port's bridges, whichever way they stand. And the Phantom Path (games/darkhorizon/
# phantom_path.rb) walked from every tile of its three paths, both ways, by the presses the info key says and by the routes.

# The puzzle as the map's events keep it: its tiles in walking order, the map it is on, its showings and the question the
# game asks on every step.
class PhantomPath
  PHANTOM_PATHS = [[112, 215, 30]]
  def initialize(tiles); @tiles = tiles; end
  def getPathTiles; @tiles; end
  def pbShowPathRoute; :shown; end
  def pbShowPathRouteDone; :lit; end
  def getPlayerOnGameArea?; $game_player.y.between?(7, 15); end
end

module DarkhorizonHintFiles
  def self.source(name)
    path = File.join(Harness::ROOT, "games", "darkhorizon", "#{name}.rb")
    [Harness.source(path), path]
  end
end
eval(DarkhorizonHintFiles.source("phantom_path")[0], TOPLEVEL_BINDING, DarkhorizonHintFiles.source("phantom_path")[1])

class DarkhorizonHintsTest < PokeAccessTest
  include SlowAnswers

  LANGS = %w[es en de fr pl pt]

  # The box room's floor (x 67 to 78, y 7 to 15): "." walked on, "#" shut, a chest's tile "c"; then its boxes.
  BOX_ROOM = ["##.c.....###", "###.t.....##", "#####....###", "#c###...####", "#..##...###c", "##..#....##.", "###.###.....",
              "#c...###.##.", "###......##c"]
  BOX_AT = [[72, 10], [73, 9], [74, 10], [75, 13], [73, 11], [70, 14], [72, 12]]
  STEPS = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }

  PATHS = [[[9, 15], [9, 14], [10, 14], [11, 14], [11, 13], [11, 12], [11, 11], [10, 11], [9, 11], [8, 11], [8, 12], [7, 12],
            [6, 12], [6, 11], [6, 10], [6, 9], [6, 9], [7, 9], [8, 9], [9, 9], [9, 8], [9, 7]],
           [[9, 15], [9, 14], [8, 14], [7, 14], [6, 14], [6, 13], [6, 12], [7, 12], [8, 12], [9, 12], [10, 12], [11, 12],
            [12, 12], [12, 11], [12, 10], [11, 10], [10, 10], [9, 10], [8, 10], [7, 10], [6, 10], [6, 9], [6, 8], [6, 7]],
           [[9, 15], [9, 14], [9, 13], [9, 12], [10, 12], [11, 12], [11, 13], [11, 14], [12, 14], [13, 14], [13, 13], [13, 12],
            [13, 11], [13, 10], [12, 10], [12, 9], [12, 8], [12, 7]]]
  # The Phantom Path's room: its two shores, a wide row and a narrow one each, and the grid between them.
  PHANTOM_ROOM = ["####################"] * 5 + ["#######.....########"] + ["#####.........######"] * 11 +
                 ["#######.....########"] + ["####################"] * 2
  NORTH = [[9, 5], [7, 5], [11, 5], [5, 6], [13, 6]]
  SOUTH = [[9, 17], [7, 17], [11, 17], [5, 16], [9, 16], [13, 16]]

  # Shadow HQ's things, as {[room, event] => what using it does}, and the rooms whose scene gives a gem.
  HQ_USES = {
    [:scientist, 51] => [:gain, :KEY_HQ_NUCLEUS], [:laser, 43] => [:spend, :KEY_HQ_NUCLEUS, 171],
    [:boxes, 68] => [:gain, :KEY_HQ_NOX], [:teleports, 54] => [:gain, :KEY_HQ_NOVA], [:teleports, 35] => [:spend, :KEY_HQ_NOVA, 172],
    [:bases, 18] => [:set, :RUBY, 111, 18], [:bases, 19] => [:set, :SAPPHIRE, 111, 19], [:emerald_base, 22] => [:set, :EMERALD, 113, 22],
    [:phantom_end, 28] => [:switch, 177]
  }
  HQ_GEMS = { :lyssa => :RUBY, :victor => :SAPPHIRE, :ardos => :EMERALD }
  # What a player holds and has done, and the rooms no one is in by then: those past what is still shut.
  PAST_PATH = [:phantom, :phantom_end, :emerald_base, :ardos_hall, :ardos, :last_door]
  HQ_STATES = [
    [[], [], [:medicine, :bases_stairs, :oxygen, :bases, :lyssa, :west_hall, :victor].concat(PAST_PATH)],
    [[:KEY_HQ_NUCLEUS], [171], [:lyssa, :west_hall, :victor].concat(PAST_PATH)],
    [[:KEY_HQ_NUCLEUS, :KEY_HQ_NOX, :KEY_HQ_NOVA, :RUBY], [171, 172], PAST_PATH],
    [[:KEY_HQ_NUCLEUS, :KEY_HQ_NOX, :KEY_HQ_NOVA, :SAPPHIRE], [171, 172, 180], PAST_PATH],
    [[:KEY_HQ_NUCLEUS, :KEY_HQ_NOX, :KEY_HQ_NOVA, :RUBY, :SAPPHIRE], [171, 172, 180], PAST_PATH],
    [[:KEY_HQ_NUCLEUS, :KEY_HQ_NOX, :KEY_HQ_NOVA, :placed], [171, 172, 180, 215, 177], []],
    [[:KEY_HQ_NUCLEUS, :KEY_HQ_NOX, :KEY_HQ_NOVA, :placed, :EMERALD], [171, 172, 180, 215, 177], []]
  ]
  # Doors a step may only take with what opens them.
  HQ_LOCKS = { [:hall, 27] => 180, [:laser, 40] => 171, [:laser, 41] => 171, [:teleports, 39] => 172, [:west_lobby, 15] => :KEY_HQ_NEXUS,
               [:east_lobby, 18] => :KEY_HQ_NEXUS, [:nox_door, 46] => :KEY_HQ_NOX, [:laser, 39] => nil }
  LAB_LOCKS = { [:entrance, 43] => 139, [:central, 41] => 146, [:orville_hall, 25] => 140, [:randall_hall, 52] => 141, [:far_hall, 18] => 142 }

  class Bag
    attr_reader :items

    def initialize(items); @items = items.dup; end

    def has?(item); @items.include?(item); end
  end

  class << self
    attr_accessor :declared
  end

  def setup
    super
    @kept = [$game_self_switches, $bag]
    self.class.declared ||= begin
      Harness.load_puzzles("darkhorizon")
      mechanics.instance_variable_get(:@defs)[115]
    end
    $game_self_switches = {}
    PokeAccess::Config.puzzle_assist = true
  end

  def teardown
    $game_self_switches, $bag = @kept
    super
  end

  test "every door a place names leads to a room of it, and no line of its steps is over three hundred characters in any language" do
    [PokeAccess::DHHeadquarters, PokeAccess::DHFactory, PokeAccess::DHShadowLab, PokeAccess::DHMirage, PokeAccess::DHFaraway, PokeAccess::DHCitadark].each do |place|
      rooms = place::ROOMS.map { |name, _map, _box, _doors| name }
      assert_equal rooms.uniq, rooms
      ends = place::ROOMS.map { |row| row[3].values }.flatten.uniq.reject { |to| rooms.include?(to) }
      assert_equal({ PokeAccess::DHHeadquarters => [:last_zone], PokeAccess::DHFaraway => [:north] }.fetch(place, []), ends)
      LANGS.each do |code|
        PokeAccess::Config.language = code.to_sym
        place::GOALS.each_value do |goal|
          line = PokeAccess.sentences([PokeAccess::Puzzles.label_of(goal[2]), t(:puzzle_right_way_hint)])
          assert_operator line.length, :<, 300, line
          refute_includes line, "%{"
        end
      end
    end
  end

  test "Shadow HQ's steps lead from every room, whatever is done already, to the three gems set and the last zone" do
    hq = PokeAccess::DHHeadquarters
    ways = PokeAccess::DHWays.new(hq::ROOMS, hq::GOALS, hq::SHUT) { |room| hq.goal(room) }
    HQ_STATES.each do |items, switches, beyond|
      hq::ROOMS.map { |row| row[0] }.reject { |name| beyond.include?(name) || name == :phantom }.each do |from|
        fresh(items, switches)
        trail = follow(hq::ROOMS, ways, from, :last_zone, HQ_LOCKS) { |room, thing| in_hq(room, thing) }
        assert_equal [true] * 3, [[111, 18], [111, 19], [113, 22]].map { |map, id| $game_self_switches[[map, id, "A"]] }, trail.inspect
      end
    end
  end

  test "a step is worked out once a map frame, however many doors ask for it, and again in the next one" do
    asked = 0
    ways = PokeAccess::DHWays.new([[:here, 110, nil, { 4 => :there }], [:there, 111, nil, {}]], { :end => [:there, 9, :puzzle_right_way] }) do |_room|
      asked += 1
      :end
    end
    $game_map.map_id = 110
    2.times do |i|
      in_frame { 3.times { assert_equal 4, ways.step } }
      assert_equal i + 1, asked
    end
    in_frame do
      assert_equal 4, ways.step
      PokeAccess::Config.puzzle_assist = false
    end
    assert_nil ways.step
  end

  test "the factory's steps lead from every room to the cards in their order and the last room, the third only from its own" do
    factory = PokeAccess::DHFactory
    ways = PokeAccess::DHWays.new(factory::ROOMS, factory::GOALS, factory.shut) { |room| factory.goal(room) }
    cards = { [:chest, 48] => :KEY_FACTORY_1, [:hall, 40] => :KEY_FACTORY_2, [:lab, 34] => :KEY_FACTORY_3 }
    locks = { [:west_rooms, 15] => :KEY_FACTORY_2, [:west_hall, 20] => :KEY_FACTORY_2, [:past_card, 39] => :KEY_FACTORY_1,
              [:before_card, 38] => :KEY_FACTORY_1, [:before_card, 37] => :KEY_FACTORY_2, [:lab, 19] => :KEY_FACTORY_2,
              [:lab, 29] => :KEY_FACTORY_2, [:lab, 28] => :KEY_FACTORY_3 }
    3.times do |held|
      factory::ROOMS.map { |row| row[0] }.reject { |name| [:last_room, :third_door, :lab_end].include?(name) }.each do |from|
        fresh([:KEY_FACTORY_1, :KEY_FACTORY_2].first(held), [])
        trail = follow(factory::ROOMS, ways, from, :last_room, locks) { |room, thing| $bag.items.push(cards.fetch([room, thing])) if thing }
        assert_equal [:KEY_FACTORY_1, :KEY_FACTORY_2], $bag.items.first(2), trail.inspect
        assert_includes $bag.items, :KEY_FACTORY_3, "met on the way: #{trail.inspect}"
      end
    end
    fresh([:KEY_FACTORY_2], [105])
    put_in(factory::ROOMS, :hall)
    assert_nil ways.step
  end

  test "the Shadow Lab's steps lead from every room to the card, each code and the last room, the floor of tiles between" do
    lab = PokeAccess::DHShadowLab
    ways = PokeAccess::DHWays.new(lab::ROOMS, lab::GOALS, lab::SHUT) { |room| lab.goal(room) }
    uses = { [:randall, 56] => 143, [:paper, 29] => 139, [:central, 66] => 146, [:sensor, 42] => 140, [:orville, 47] => 141 }
    order = [143, 139, 146, 140, 141]
    (0..5).each do |done|
      lab::ROOMS.map { |row| row[0] }.each do |from|
        next if [:last_room, :tiles].include?(from) || (done < 5 && [:worker, :orville].include?(from)) || (done < 3 && lab_west?(from))
        fresh([], order.first(done))
        $game_self_switches[[102, 56, "A"]] = done > 0
        follow(lab::ROOMS, ways, from, :last_room, LAB_LOCKS) do |room, thing|
          switch(142) if room == :worker
          next $game_self_switches[[102, 56, "A"]] = true if thing == 55
          assert_equal order.find { |id| !$game_switches[id] }, switch(uses.fetch([room, thing])) if thing
        end
      end
    end
    fresh([], [143, 139])
    put_in(lab::ROOMS, :tiles)
    assert_nil ways.step, "in the floor of tiles its own hint goes on"
  end

  test "the mansion's steps lead from every room to each page in reach, the storeroom's last, and then to the shelf" do
    mirage = PokeAccess::DHMirage
    ways = PokeAccess::DHWays.new(mirage::ROOMS, mirage::GOALS) { |room| mirage.goal(room) }
    maps = mirage::ROOMS.map { |name, map, _box, _doors| [name, map] }.to_h
    mirage::ROOMS.map { |row| row[0] }.each do |from|
      fresh([], [316])
      follow(mirage::ROOMS, ways, from, lambda { |_at| $game_switches[187] }) do |room, thing|
        next unless thing
        next switch(187) if room == :library
        refute $game_self_switches[[maps[room], thing, "A"]], "read twice"
        assert_equal 4, $game_variables[31] if room == :storeroom
        $game_self_switches[[maps[room], thing, "A"]] = true
        $game_variables[31] += 1
      end
      assert_equal 5, $game_variables[31]
    end
    fresh([], [])
    put_in(mirage::ROOMS, :hall)
    assert_nil ways.step, "before the opening scene"
  end

  test "the island's steps lead from every room to each side and out to the north" do
    island = PokeAccess::DHFaraway
    ways = PokeAccess::DHWays.new(island::ROOMS, island::GOALS) { |room| island.goal(room) }
    [[], [344], [345], [344, 345]].each do |done|
      island::ROOMS.map { |row| row[0] }.each do |from|
        fresh([], done)
        follow(island::ROOMS, ways, from, lambda { |at| at == :north }) do |room, thing|
          switch(344) if room == :house
          switch(345) if thing == 4
        end
        assert $game_switches[344] && $game_switches[345]
      end
    end
  end

  test "Gateon's steps lead to the chest from every place, however the bridges stand, each of them one that can be taken" do
    port = PokeAccess::DHGateon
    places = port::PLACES.map { |name, _box| name }.uniq.push(:south)
    laid = { :middle_one => 0, :middle_two => 1 }
    [true, false, nil].product([true, false, nil], places).each do |flat, north, place|
      next if laid[place] && [flat, north][laid[place]].nil?
      next if place == :platform && north.nil? && !flat
      at = [place, flat, north]
      made = 0
      until (step = port.next_step(*at)) == :chest
        move = port.moves(*at).find { |name, *_to| name == step }
        refute_nil move, at.inspect
        refute_nil at[1], at.inspect if step == :to_one
        refute_nil at[2], at.inspect if step == :to_two
        at = move.drop(1)
        assert_operator (made += 1), :<, 12, at.inspect
      end
    end
    assert_equal :chest, port.next_step(:east, false, true)
    LANGS.each do |code|
      PokeAccess::Config.language = code.to_sym
      port::STEPS.each_value do |_at, label|
        line = PokeAccess.sentences([PokeAccess::Puzzles.label_of(label), t(:puzzle_right_way_hint), t(:dh_o_bridges_rule)])
        assert_operator line.length, :<=, 310, line
      end
    end
  end

  test "the box room's key says the push due from wherever the boxes stand, made to the chest, and to start over only with no way" do
    in_box_room do |boxes|
      refute beside?(walk_from([73, 7], places_of(boxes)), [68, 10]), "the way is shut at first"
      LANGS.each do |code|
        lay(boxes)
        PokeAccess::Config.language = code.to_sym
        assert_operator obey(boxes), :>, 1, code
      end
      PokeAccess::Config.language = :en
      lay(boxes)
      told = wrong_ways(boxes).map do |state, at|
        lay(boxes, state, at)
        line = @room.hint
        next obey(boxes) ? :way : flunk(state.inspect) unless line.include?(t(:dh_pz_boxes_lost))
        assert @room.start_over? ? walk_from(at, state)[[73, 7]] : @room.spot, state.inspect
        :lost
      end
      assert_equal [:lost, :way], told.uniq.sort
    end
  end

  test "in the box room the first push is said on coming in, the way lost and the way open as a push brings them, and nothing without the assist" do
    in_box_room do |boxes|
      mechanics.instance_variable_get(:@defs)[115] = self.class.declared
      mechanics.forget
      first = heard
      assert_includes first, @room.hint
      assert_equal "", heard
      lost = wrong_ways(boxes).find do |state, at|
        lay(boxes, state, at)
        @room.start_over?
      end
      lay(boxes)
      heard
      lay(boxes, *lost)
      assert_equal PokeAccess.sentences([t(:dh_pz_boxes_lost), t(:dh_pz_boxes_reset)]), heard
      assert_equal [[73, 6]], spots.select { |_x, _y, name| name == t(:puzzle_right_way) }.map { |x, y, _name| [x, y] }
      lay(boxes)
      obey(boxes)
      assert_equal t(:dh_pz_boxes_open), heard
      PokeAccess::Config.puzzle_assist = false
      stand(60, 8)
      heard
      lay(boxes)
      assert_equal t(:dh_pz_boxes_rule), heard
      obey(boxes)
      assert_equal "", heard
    end
  end

  test "in the box room each thing is said once though its answer takes some frames to come, and nothing while it does" do
    in_box_room do |boxes|
      mechanics.instance_variable_get(:@defs)[115] = self.class.declared
      lost, ways = wrong_ways(boxes).partition do |state, at|
        lay(boxes, state, at)
        @room.start_over?
      end
      ways = ways.reject { |state, at| lay(boxes, state, at) && @room.lost }
      slowly do
        lay(boxes)
        mechanics.forget
        first = t(:dh_pz_boxes_push, :x => "", :y => "", :way => "")[0, 12]
        assert_equal 1, heard.scan(first).length
        lay(boxes, *ways[0])
        assert_equal "", heard
        lay(boxes, *lost[0])
        assert_equal PokeAccess.sentences([t(:dh_pz_boxes_lost), t(:dh_pz_boxes_reset)]), heard
        lay(boxes, *lost[1])
        assert_equal "", heard
        lay(boxes)
        obey(boxes)
        assert_equal t(:dh_pz_boxes_open), heard
      end
    end
  end

  test "the box room's key says the push that opens the door the boxes shut, with the chest taken or out of reach" do
    in_box_room do |boxes|
      lay(boxes, [[72, 10], [74, 9], [74, 13], [75, 13], [73, 10], [70, 14], [72, 12]], [73, 11])
      assert_equal PokeAccess.sentences([t(:dh_pz_boxes_lost), pushed([73, 10], 8, 2)]), @room.hint
      refute @room.start_over?
      $game_self_switches[[115, 68, "A"]] = true
      lay(boxes, [[72, 8], [73, 9], [74, 10], [76, 13], [73, 12], [69, 14], [72, 12]], [70, 14])
      refute @room.open?
      assert_equal pushed([73, 9], 6, 1), @room.hint
      lay(boxes, [[72, 8], [74, 9], [74, 10], [76, 13], [73, 12], [69, 14], [72, 12]], [73, 9])
      assert @room.open?
    end
  end

  test "the Phantom Path is told without the assist only once the game has lit it, and the routes tell nothing of it before" do
    in_phantom_room(PATHS[0]) do
      path = $game_variables[90]
      stand_and_step(9, 17)
      refute_nil PokeAccess::DHPhantomPath.info
      PokeAccess::Config.puzzle_assist = false
      assert_nil PokeAccess::DHPhantomPath.info
      refute PokeAccess::DHPhantomPath.drop?(5, 7)
      path.pbShowPathRoute
      assert_equal t(:dh_phantom_left, :route => PokeAccess::DHPhantomPath.route_text(9, 17, PATHS[0])), PokeAccess::DHPhantomPath.info
      assert PokeAccess::DHPhantomPath.drop?(5, 7)
      $game_variables[90] = PhantomPath.new(PATHS[1])
      assert_nil PokeAccess::DHPhantomPath.info, "another path, not lit yet"
      World.event(:id => 88, :x => 9, :y => 16).instance_variable_set(:@erased, true)
      refute_nil PokeAccess::DHPhantomPath.info, "lit before the game was saved"
      $game_map.events.delete(88)
      switch(215)
      refute_nil PokeAccess::DHPhantomPath.info, "walked already, it stays lit"
    end
  end

  test "the presses the info key says walk the Phantom Path from either shore and from each of its tiles, both ways" do
    PATHS.each do |tiles|
      in_phantom_room(tiles) do
        SOUTH.each { |s| assert_equal tiles.last, pressed(s, s, tiles), "from #{s.inspect}" }
        NORTH.each { |s| assert_equal tiles.first, pressed(s, s, tiles), "from #{s.inspect}" }
        tiles.each do |tile|
          assert_equal [tiles.last, tiles.first], [pressed(SOUTH[0], tile, tiles), pressed(NORTH[0], tile, tiles)], tile.inspect
        end
      end
    end
  end

  test "the info key says the way back to who sets out from the north, and what is left to who comes from the south" do
    in_phantom_room(PATHS[0]) do
      stand_and_step(9, 17)
      stand_and_step(9, 8)
      assert_equal t(:dh_phantom_left, :route => leg(1, 8)), PokeAccess::DHPhantomPath.info
      stand_and_step(9, 6)
      stand_and_step(9, 14)
      assert_equal t(:dh_phantom_back, :route => leg(1, 2)), PokeAccess::DHPhantomPath.info
    end
  end

  test "a path lit on a later visit is said from the north door along the shore's wide row" do
    in_phantom_room(PATHS[1]) do
      stand(9, 5)
      assert_equal :lit, $game_variables[90].pbShowPathRouteDone
      assert SpeakCapture.lines[0].include?([leg(1, 2), leg(3, 4), leg(4, 2)].join(", ")), SpeakCapture.lines.inspect
    end
  end

  test "routes across the grid keep to the path, whichever is lit, and with none kept the grid is open" do
    PATHS.each do |tiles|
      in_phantom_room(tiles) do
        [[SOUTH[0], [9, 5]], [NORTH[0], [9, 17]]].each do |from, to|
          assert_equal to, walked(from, route(from, to), tiles)
        end
      end
    end
    in_phantom_room(nil) { assert_equal 12, route([9, 17], [9, 5]).length }
  end

  private

  # Runs the block as a map frame of its own.
  def in_frame
    frame = PokeAccess::Frame
    frame.instance_variable_set(:@serial, frame.serial + 1)
    frame.instance_variable_set(:@depth, 1)
    yield
  ensure
    frame.instance_variable_set(:@depth, 0)
  end

  def t(*args); PokeAccess::I18n.t(*args); end

  def leg(n, d); PokeAccess::Routes::Text.leg(d, n); end

  def mechanics; PokeAccess::World::Mechanics; end

  def switch(id)
    (@switched ||= []).push(id)
    $game_switches[id] = true
    id
  end

  # A player with some items and switches, the first two gems set for :placed, and nothing else done.
  def fresh(items, switches)
    (@switched || []).each { |id| $game_switches[id] = false }
    @switched = []
    $game_self_switches = {}
    $bag = Bag.new(items.reject { |item| item == :placed })
    [18, 19].each { |id| $game_self_switches[[111, id, "A"]] = true } if items.include?(:placed)
    $game_variables[31] = 0
    @came_from = nil
    switches.each { |id| switch(id) }
  end

  def row(rooms, name); rooms.find { |r| r[0] == name }; end

  # Stands the player in a room, on a tile no room before it takes.
  def put_in(rooms, name)
    _name, map, box, _doors = row(rooms, name)
    $game_map.map_id = map
    stand(*(box ? [box[0] + (box[1] - box[0]) / 2, box[2] || 5] : [40, 40]))
  end

  # Takes the steps the plan gives from a room to the last (a name, or a test), telling the block each room come into and each thing used;
  # the way gone. A door locks names is only taken with its item in the bag or its switch on.
  def follow(rooms, ways, from, last, locks = {})
    done = last.respond_to?(:call) ? last : lambda { |at| at == last }
    at = from
    trail = [at]
    70.times do
      return trail if done.call(at)
      put_in(rooms, at)
      yield at, nil
      return trail if done.call(at)
      step = ways.step
      refute_nil step, trail.inspect
      to = row(rooms, at)[3][step]
      lock = locks[[at, step]]
      assert lock.is_a?(Symbol) ? $bag.has?(lock) : $game_switches[lock], "shut: #{trail.inspect} #{step}" if to && lock
      yield at, step unless to
      at = to || at
      trail.push(to || step)
    end
    flunk trail.inspect
  end

  # What a room or a thing of Shadow HQ does.
  def in_hq(room, thing)
    switch(180) if room == :hall && @came_from == :bases
    @came_from = room
    gem = HQ_GEMS[room]
    placed = gem && $game_self_switches[{ :RUBY => [111, 18, "A"], :SAPPHIRE => [111, 19, "A"], :EMERALD => [113, 22, "A"] }[gem]]
    $bag.items.push(gem) if thing.nil? && gem && !placed && !$bag.has?(gem)
    switch(215) if room == :phantom
    return unless thing
    act, item, *rest = HQ_USES.fetch([room, thing])
    return switch(item) if act == :switch
    return $bag.items.push(item) if act == :gain
    assert $bag.has?(item), "#{thing} without #{item}"
    return switch(rest[0]) if act == :spend
    $bag.items.delete(item)
    $game_self_switches[[rest[0], rest[1], "A"]] = true
  end

  # The part of the lab past the floor of tiles.
  def lab_west?(room); [:lift, :crossing, :sensor_way, :sensor, :central, :central_east].include?(room); end

  # Runs the block in the box room, its boxes as events.
  def in_box_room
    with_files("games/darkhorizon/field_moves.rb") do
      $game_map.map_id = 115
      $game_map.load_grid(["#" * 82] * 7 + BOX_ROOM.map { |r| "#" * 67 + r.tr("ct", "#") + "###" } + ["#" * 82] * 3)
      ids = [49, 50, 51, 52, 53, 55, 61]
      ids.zip(BOX_AT) { |id, xy| box(id, xy) }
      World.event(:id => 41, :x => 73, :y => 6, :kind => :door)
      stand(73, 7)
      World.next_frame
      @room = PokeAccess::DHBoxes.new
      yield ids
    end
  end

  def box(id, xy)
    page = TestPage.new(:trigger => 1, :sprite => "object_boulder", :list => [TestCmd.new(355, ["pbPushThisBoulder"]), TestCmd.new(0, [])])
    ev = TestGameEvent.new(:id => id, :x => xy[0], :y => xy[1], :name => "StrengthBoulder", :pages => [page])
    ev.through = false
    $game_map.events[id] = ev
  end

  # What some frames say by themselves, in a line.
  def heard
    SpeakCapture.clear
    60.times do
      World.next_frame
      PokeAccess::Puzzles.tick
    end
    SpeakCapture.lines.join(". ")
  end

  def spots; PokeAccess::Puzzles.category_targets.map { |tg| [tg.x, tg.y, tg.name] }; end

  # The line for a push, n tiles toward d.
  def pushed(tile, d, n)
    way = "#{n} #{t({ 8 => :dir_up, 2 => :dir_down, 4 => :dir_left, 6 => :dir_right }[d])}"
    t(:dh_pz_boxes_push, :x => tile[0], :y => tile[1], :way => way)
  end

  def places_of(ids); ids.map { |id| [$game_map.events[id].x, $game_map.events[id].y] }; end

  def lay(ids, tiles = BOX_AT, at = [73, 7])
    ids.zip(tiles) { |id, xy| $game_map.events[id].x, $game_map.events[id].y = xy }
    stand(*at)
    World.next_frame
  end

  # Makes each push the room's line says, read from its words, until the chest can be used; how many.
  def obey(ids)
    made = 0
    until @room.open?
      line = @room.hint
      x, y, n = line.scan(/\d+/).map { |v| v.to_i }
      d = { 8 => :dir_up, 2 => :dir_down, 4 => :dir_left, 6 => :dir_right }.find { |_k, key| line.end_with?("#{n} #{t(key)}") }[0]
      dx, dy = STEPS[d]
      assert_equal [x - dx, y - dy], @room.spot
      assert walk_from([$game_player.x, $game_player.y], places_of(ids))[@room.spot], line
      id = ids.find { |i| [$game_map.events[i].x, $game_map.events[i].y] == [x, y] }
      n.times do
        to = [$game_map.events[id].x + dx, $game_map.events[id].y + dy]
        assert floor?(to) && !places_of(ids).include?(to), "#{line} onto #{to.inspect}"
        stand($game_map.events[id].x, $game_map.events[id].y)
        $game_map.events[id].x, $game_map.events[id].y = to
      end
      World.next_frame
      assert_operator (made += 1), :<, 12, line
    end
    assert beside?(walk_from([$game_player.x, $game_player.y], places_of(ids)), [68, 10])
    made
  end

  # Where each first push and each second one after it leave the boxes and the player, no thought given to the way.
  def wrong_ways(ids)
    first = pushes_from(places_of(ids), [73, 7])
    first.concat(first.map { |state, at| pushes_from(state, at) }.flatten(1)).uniq
  end

  def pushes_from(state, at)
    walked = walk_from(at, state)
    state.each_with_index.map do |xy, i|
      STEPS.map do |d, (dx, dy)|
        to = [xy[0] + dx, xy[1] + dy]
        next unless walked[[xy[0] - dx, xy[1] - dy]] && floor?(to) && !state.include?(to) && !(d == 8 && to[1] < 8)
        [state.dup.tap { |s| s[i] = to }, xy]
      end
    end.flatten(1).compact
  end

  def floor?(xy)
    row = xy[1] >= 7 ? BOX_ROOM[xy[1] - 7] : nil
    !row.nil? && xy[0] >= 67 && row[xy[0] - 67, 1] == "."
  end

  # The tiles walked to from at with the boxes where they are.
  def walk_from(at, boxes)
    seen = { at => true }
    queue = [at]
    until queue.empty?
      x, y = queue.shift
      STEPS.each_value do |dx, dy|
        n = [x + dx, y + dy]
        next if seen[n] || !floor?(n) || boxes.include?(n)
        seen[n] = true
        queue.push(n)
      end
    end
    seen
  end

  def beside?(seen, xy); STEPS.values.any? { |dx, dy| seen[[xy[0] - dx, xy[1] - dy]] }; end

  def stand(x, y)
    $game_player.x = x
    $game_player.y = y
  end

  # The player on (x, y) as the game's step check of the puzzle finds them.
  def stand_and_step(x, y)
    stand(x, y)
    PhantomPath.new([]).getPlayerOnGameArea?
  end

  # Where the presses the info key says from tile leave a player who set out from shore.
  def pressed(shore, tile, tiles)
    stand_and_step(*shore)
    stand(*tile)
    ph = PokeAccess::DHPhantomPath
    walked(tile, ph.presses(tile[0], tile[1], ph.left(PhantomPath.new(tiles))), tiles)
  end

  # Where the presses leave a player from from; fails where the room is shut or the grid drops them.
  def walked(from, presses, tiles)
    presses.inject(from) do |(x, y), d|
      dx, dy = STEPS[d]
      n = [x + dx, y + dy]
      flunk "shut at #{n.inspect}" unless PHANTOM_ROOM[n[1]][n[0], 1] == "."
      flunk "dropped at #{n.inspect}" if n[1].between?(7, 15) && !tiles.include?(n)
      n
    end
  end

  # The presses of the route from one tile onto another.
  def route(from, to)
    stand(*from)
    PokeAccess::Routes::Planner.plan(to[0], to[1], true).route.to_a
  end

  # Runs the block in the puzzle's room with a path of tiles kept in its variable, none with nil, with the assist.
  def in_phantom_room(tiles)
    was = $game_map.map_id
    $game_map.map_id = 112
    $game_map.load_grid(PHANTOM_ROOM)
    PokeAccess::Pathfinder.invalidate_cache(true)
    $game_variables[90] = PhantomPath.new(tiles) if tiles
    yield
  ensure
    $game_variables.delete(90)
    $game_map.map_id = was
    $game_map.clear_grid
  end
end
