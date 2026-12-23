# The Altering Cave's two floors (maps 255 and 256) as the game has them, walked by a player who does only what the hint
# and the puzzles list say: the floors are read off the maps, and the boulders, the crack and the holes answer as the
# events' pages do (EV24 upstairs, EV12 downstairs, a boulder with no page to be seen on still in the way of another).
class SeviiAlteringCaveTest < PokeAccessTest
  # The walkable columns of each row, as [first, last] spans, every event out of the way; the ledges are hopped rightwards.
  LOWER = { 7 => [[15, 25], [27, 29], [31, 32]], 8 => [[15, 32]], 9 => [[26, 27], [31, 32]], 10 => [[26, 27], [31, 31]],
            11 => [[31, 32]], 12 => [[31, 32]], 13 => [[31, 32]], 14 => [[31, 32]], 15 => [[25, 31], [33, 35]],
            16 => [[25, 31], [33, 33], [35, 35]], 17 => [[23, 26], [33, 35]], 18 => [[23, 26]], 19 => [[23, 24]],
            20 => [[23, 24]], 21 => [[23, 24]], 22 => [[23, 24]], 23 => [[23, 24]], 24 => [[23, 24]], 25 => [[23, 24]],
            26 => [[23, 24]], 27 => [[23, 24]], 28 => [[21, 24]], 29 => [[21, 25]], 30 => [[20, 25]], 31 => [[22, 25]],
            32 => [[21, 22], [24, 24]] }
  UPPER = { 7 => [[15, 20]], 8 => [[15, 20]], 9 => [[19, 20]], 10 => [[19, 20], [26, 31]], 11 => [[5, 7], [19, 20], [26, 31]],
            12 => [[4, 11], [19, 19], [22, 24], [26, 28], [30, 31]], 13 => [[3, 11], [18, 19], [24, 24], [26, 31]],
            14 => [[3, 11], [17, 24], [27, 31]], 15 => [[3, 11], [17, 25], [28, 30]], 16 => [[3, 12], [17, 26], [28, 32]],
            17 => [[4, 14], [17, 24], [26, 32]], 18 => [[5, 26], [28, 32]], 19 => [[7, 13], [15, 23]], 20 => [[16, 23]],
            21 => [[16, 23]], 22 => [[16, 22]], 23 => [[19, 22]] }
  LEDGES = [[32, 15], [32, 16]]
  # The Rock Smash rocks, left standing.
  ROCKS = { 255 => [[26, 16], [25, 18], [31, 16], [17, 14], [7, 19], [16, 22], [22, 19], [23, 21], [11, 5], [30, 10],
                    [32, 18], [11, 12]],
            256 => [[25, 31], [23, 20], [23, 8]] }
  START = { 255 => { 22 => [19, 16], 16 => [22, 15], 2 => [28, 17] }, 256 => { 10 => [22, 29], 11 => [24, 28] } }
  DOOR = { 255 => [20, 23], 256 => [34, 15] }
  CRACK = [8, 15]
  STEPS = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }

  def setup
    super
    Harness.load_puzzles("sevii")
    PokeAccess::Config.puzzle_assist = true
    $game_self_switches = {}
    enter(255)
  end

  test "from the cave's door the hint alone fills both holes" do
    assert_equal :solved, follow
  end

  test "boulders pushed the wrong way are taken from where they are, or put back by leaving as the hint says" do
    shove(22, 6)
    shove(22, 6)
    2.times { shove(16, 4) }
    assert_equal :solved, follow
    [[10, 8, 1], [10, 6, 1], [11, 2, 2], [11, 8, 9]].each do |id, d, n|
      clear_cave
      n.times { shove(id, d) }
      assert_equal :solved, follow, "EV#{id} pushed #{n} times toward #{d}"
    end
  end

  test "a boulder pushed onto the crack before it is open is pushed off it, and then the crack is ridden over" do
    boulder(22, [8, 15])
    $game_player.x = 10
    $game_player.y = 15
    settle
    assert_equal :push, cave.step[0]
    assert_equal :solved, follow
  end

  test "with EV11 in the southern hole the hint takes EV10 to the northern one, and says not to leave before" do
    clear_cave
    spend_southern_hole([24, 29])
    keyed { assert_includes hint_text, "{sevii_altering_stay}" }
    assert_equal :solved, follow
    refute_includes @visited, :left
  end

  test "once that floor is left the northern hole cannot be filled, and the hint says so, upstairs too" do
    clear_cave
    spend_southern_hole([24, 29])
    enter(256)
    assert_equal :sevii_altering_dead, cave.step
    enter(255)
    assert_equal :sevii_altering_dead, cave.step
  end

  test "beside the southern hole EV11 is never told to be dropped there while EV10 is about" do
    clear_cave
    boulder(10, [23, 27])
    boulder(11, [22, 30])
    settle
    refute_equal :press, (cave.step.is_a?(Array) ? cave.step[0] : nil)
    assert_equal :solved, follow
    assert_includes @dropped, [10, 8]
  end

  test "boulders that shut the player in with no push left ask for a way out that needs no walk" do
    clear_cave
    boulder(10, [24, 22])
    boulder(11, [24, 21])
    $game_player.x = 23
    $game_player.y = 30
    settle
    assert_equal :sevii_altering_trapped, cave.step
  end

  test "past the ledge the boulders are only reached by falling again, and the one still upstairs is asked for" do
    clear_cave
    $game_player.x = 34
    $game_player.y = 15
    settle
    assert_equal :sevii_altering_far, cave.step
    $game_variables[53] = 1
    $game_self_switches[[256, 8, "A"]] = $game_self_switches[[256, 10, "A"]] = true
    enter(256)
    assert_equal :sevii_altering_second, cave.step
    $game_variables[53] = 0
    $game_self_switches = {}
    enter(256)
    assert_equal :sevii_altering_none, cave.step
  end

  def cave; PokeAccess::SeviiAlteringCave; end

  # Loads a floor as the game does: each boulder on its own tile, the player at the door or where the fall lands.
  def enter(map)
    @map = map
    spans = map == 256 ? LOWER : UPPER
    rows = (0..40).map { |y| (0..44).map { |x| (spans[y] || []).any? { |a, b| x >= a && x <= b } ? "." : "#" }.join }
    $game_map.map_id = map
    $game_map.load_grid(rows)
    LEDGES.each { |x, y| $game_map.place_ledge(x, y, 6) } if map == 256
    @at = {}
    START[map].each { |id, xy| @at[id] = xy }
    $game_player.x, $game_player.y = map == 256 ? [23, 30] : DOOR[255]
    settle
  end

  # Lays the floor's events on the page their switches ask for.
  def settle
    $game_map.events.clear
    ROCKS[@map].each_with_index { |(x, y), i| lay(100 + i, x, y, "HGSS_268") }
    if @map == 256
      { 8 => [21, 30], 2 => [27, 8] }.each { |id, (x, y)| lay(id, x, y, "bike_slide", on?(256, id)) }
      lay(12, 21, 26, "")
      @at.each { |id, (x, y)| lay(id, x, y, seen?(id) ? "HGSS_091" : "", drops < cave::NEEDS[id]) }
    else
      lay(6, 8, 15, on?(255, 6) ? "bike_slide" : "", true)
      @at.each { |id, (x, y)| lay(id, x, y, seen?(id) ? "HGSS_091" : "") }
    end
    World.next_frame
  end

  def lay(id, x, y, sprite, through = false)
    page = TestPage.new(:sprite => sprite, :through => through, :list => [TestCmd.new(101, ["..."])])
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page])
    ev.through = through
    $game_map.events[id] = ev
  end

  def on?(map, id); $game_self_switches[[map, id, "A"]] ? true : false; end
  def drops; $game_variables[53].to_i; end

  # Whether a boulder is drawn: down here once dropped upstairs, and until it goes into a hole.
  def seen?(id)
    !on?(@map, id) && (@map == 255 || drops >= cave::NEEDS[id])
  end

  def boulder(id, xy); @at[id] = xy; end

  # Straight to the lower floor with both boulders down.
  def clear_cave
    $game_self_switches = {}
    $game_variables[53] = 2
    enter(256)
  end

  # EV11 dropped in the southern hole with EV10 at xy, the player where they pressed.
  def spend_southern_hole(xy)
    boulder(10, xy)
    boulder(11, [21, 30])
    $game_self_switches[[256, 8, "A"]] = $game_self_switches[[256, 11, "A"]] = true
    $game_player.x = 23
    $game_player.y = 30
    settle
  end

  def tile?(x, y); ((@map == 256 ? LOWER : UPPER)[y] || []).any? { |a, b| x >= a && x <= b }; end

  # Whether an event stops the player on a tile, or a boulder.
  def stops?(x, y, boulder)
    $game_map.events.values.any? { |ev| ev.x == x && ev.y == y && !ev.through && (boulder || !ev.character_name.empty?) }
  end

  # The tiles the player walks to from where they stand, the crack not stepped on.
  def walk
    seen = { [$game_player.x, $game_player.y] => true }
    todo = seen.keys
    until todo.empty?
      x, y = todo.pop
      STEPS.each do |d, (dx, dy)|
        to = [x + dx, y + dy]
        to = [to[0] + 1, to[1]] if d == 6 && @map == 256 && LEDGES.include?(to)
        next if seen[to] || !tile?(*to) || stops?(to[0], to[1], false) || (@map == 255 && to == CRACK)
        seen[to] = true
        todo.push(to)
      end
    end
    seen
  end

  # Pushes a boulder a tile from behind it, as Strength does: nothing moves where the floor or an event stops it.
  def shove(id, d)
    x, y = @at[id]
    dx, dy = STEPS[d]
    assert walk[[x - dx, y - dy]], "EV#{id} cannot be got behind to push it toward #{d}"
    to = [x + dx, y + dy]
    assert tile?(*to) && !stops?(to[0], to[1], true), "EV#{id} does not move toward #{d}"
    @at[id] = to
    $game_player.x = x
    $game_player.y = y
    drop_through_crack(id) if @map == 255
    settle
  end

  def drop_through_crack(id)
    return unless on?(255, 6) && id != 2 && @at[id] == CRACK
    $game_variables[53] += 1
    $game_self_switches[[255, id, "A"]] = true
    @at[id] = id == 22 ? [14, 13] : [14, 12]
  end

  # A press beside a hole, as EV12 reads it: EV10 first, and EV11 only with EV10 off the hole's columns.
  def press(d)
    me = [$game_player.x, $game_player.y]
    at = d == 4 ? [me[0] - 1, me[1]] : [me[0], me[1] + 1]
    hole = { [[23, 30], 4] => 8, [[21, 28], 2] => 8, [[29, 8], 4] => 2 }[[me, d]]
    id = hole == 8 && [21, 22].include?(@at[10][0]) ? 10 : [11, 10].find { |i| @at[i] == at }
    assert hole && id && @at[id] == at && seen?(id) && !on?(256, hole), "the press drops nothing"
    (@dropped ||= []).push([id, hole])
    $game_self_switches[[256, hole, "A"]] = true
    $game_self_switches[[256, hole == 2 ? 11 : id, "A"]] = true
    @at[id] = hole == 8 ? [21, 30] : [27, 8]
    settle
  end

  # Does what the hint says, from the tile the list gives where there is one, until the puzzle is over or the hint ends.
  def follow
    @visited = []
    300.times do
      line = cave.step
      return :solved if line.nil? && on?(256, 8) && on?(256, 2)
      if line.is_a?(Array)
        go_to_listed_tile
        dir = keyed { hint_text }[/sevii_dir_(\w+)/, 1]
        d = { "down" => 2, "left" => 4, "right" => 6, "up" => 8 }[dir]
        if keyed { hint_text } =~ /sevii_altering_press/
          press(d)
        else
          keyed { hint_text }[/ n=(\d+)/, 1].to_i.times { shove(@at.keys.find { |id| seen?(id) && @at[id] == ahead(d) }, d) }
        end
      else
        obey(line) || (return line)
      end
    end
    :endless
  end

  def ahead(d); [$game_player.x + STEPS[d][0], $game_player.y + STEPS[d][1]]; end

  def go_to_listed_tile
    names = [:sevii_altering_push_here, :sevii_altering_press_here].map { |k| PokeAccess::I18n.t(k) }
    spots = PokeAccess::Puzzles.category_targets.select { |t| names.include?(t.name) }
    assert_equal 1, spots.length
    assert walk[[spots[0].x, spots[0].y]], "the tile listed is out of reach"
    $game_player.x = spots[0].x
    $game_player.y = spots[0].y
  end

  # The lines that are no push: the ride over the crack, the falls and the ways out, each open for real.
  def obey(line)
    case line
    when :sevii_altering_upper_bike then ride
    when :sevii_altering_upper_down then fall
    when :sevii_altering_upper_reset then leave && enter(255)
    when :sevii_altering_lower_reset then leave && fall_again
    when :sevii_altering_second then leave && enter(255)
    end
  end

  def leave
    @visited.push(:left)
    assert walk[DOOR[@map]], "the way out is shut"
    true
  end

  def ride
    from = STEPS.values.find { |dx, dy| walk[[8 - dx, 15 - dy]] && tile?(8 + dx, 15 + dy) && !stops?(8 + dx, 15 + dy, false) }
    assert from && !stops?(8, 15, false), "the crack cannot be ridden over"
    $game_self_switches[[255, 6, "A"]] = true
    $game_player.x = 8 + from[0]
    $game_player.y = 15 + from[1]
    settle
    true
  end

  # Walking onto the crack, open or not: it mends behind.
  def fall
    assert !stops?(8, 15, false) && STEPS.values.any? { |dx, dy| walk[[8 + dx, 15 + dy]] }, "the crack cannot be walked onto"
    $game_self_switches[[255, 6, "A"]] = nil
    enter(256)
    true
  end

  # Back through the cave's other door, with the boulders upstairs on their tiles.
  def fall_again
    enter(255)
    fall
  end

  def hint_text; PokeAccess::Puzzles.label_of(cave.hint); end

  # Runs the block with I18n.t answering each key and its values as "{key name=value ...}".
  def keyed
    i18n = PokeAccess::I18n.singleton_class
    i18n.send(:alias_method, :sevii_kept_t, :t)
    i18n.send(:define_method, :t) { |key, vars = nil| "{#{[key.to_s].concat((vars || {}).map { |k, v| "#{k}=#{v}" }.sort).join(' ')}}" }
    yield
  ensure
    i18n.send(:alias_method, :t, :sevii_kept_t)
    i18n.send(:remove_method, :sevii_kept_t)
  end
end
