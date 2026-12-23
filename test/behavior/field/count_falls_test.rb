# The counts whose pieces can each leave their place by themselves: a boulder off its plate, a gem out of its socket, a
# lever put back. Such a fall is said by the count alone, and no line says that the puzzle starts over.
class CountFallsTest < PokeAccessTest
  include PuzzleMapHelpers

  SWITCHES = (87..93).to_a + (185..190).to_a + (380..383).to_a + (465..472).to_a + [94, 444, 479, 684, 685, 796, 797, 1158]
  VARS = [42, 74, 188, 216, 532, 533, 750]

  def setup
    super
    @selfs = $game_self_switches
  end

  def teardown
    $game_self_switches = @selfs
    super
  end

  # Sets switches or variables, given as {:switch => [ids], :to => value} or {:var => id, :to => value}.
  def self.flags(opts)
    lambda do |_test|
      (opts[:switch] || []).each { |s| $game_switches[s] = opts[:to] }
      $game_variables[opts[:var]] = opts[:to] if opts[:var]
    end
  end

  # Sets self switch A of some events of a map.
  def self.selfs(map, ids, to)
    lambda { |_test| ids.each { |id| $game_self_switches[[map, id, "A"]] = to } }
  end

  # Stands events, placed the first time, on tiles, {id => [x, y]}, by the editor name given.
  def self.stand(tiles, name = "Piece")
    lambda { |test| tiles.each { |id, (x, y)| test.stand(id, x, y, name) } }
  end

  # Each count as [game, map, label, total, how its first two pieces go in, how one of them comes out].
  COUNTS = [
    ["reborn", 209, :rbd_bx_count, 5, flags(:switch => [185, 186], :to => true), flags(:switch => [186], :to => false)],
    ["reborn", 277, :rbf_byx_count, 3, flags(:switch => [380, 381], :to => true), flags(:switch => [381], :to => false)],
    ["reborn", 360, :rbb_r2_holes, 4, flags(:switch => [469, 470], :to => true), flags(:switch => [470], :to => false)],
    ["reborn", 358, :rbb_r2_holes, 3, flags(:switch => [465, 467], :to => true), flags(:switch => [467], :to => false)],
    ["reborn", 606, :rbe_gum_placed, 29, stand(3 => [15, 14], 4 => [14, 16]), stand(4 => [14, 17])],
    ["reborn", 789, :rbc2_logic_count, 16, stand(5 => [19, 20], 6 => [26, 20]), stand(6 => [27, 20])],
    ["keishou", 94, :ks_sockets_set, 5, flags(:var => 42, :to => 2), flags(:var => 42, :to => 1)],
    ["keishou", 87, :ks_o_minior_set, 5, flags(:var => 74, :to => 2), flags(:var => 74, :to => 1)],
    ["solarlight", 222, :solar_sario_stones, 5, flags(:var => 188, :to => 2), flags(:var => 188, :to => 1)],
    ["uranium", 69, :ura_pz_boulders, 7, flags(:switch => [87, 88], :to => true), flags(:switch => [88], :to => false)],
    ["infinitefusion", 813, :ifp_plates_right, 6, selfs(813, [68, 69], true), selfs(813, [69], false)],
    ["infinitefusion", 813, :ifp_rocks_in_column, 7, stand(1 => [42, 14], 2 => [42, 15]), stand(2 => [43, 15])],
    ["realidea", 273, :rea_library_placed, 4, stand(2 => [11, 42], 3 => [22, 42]), stand(3 => [30, 42])],
    ["realidea", 318, :rea_daruma_lit, 6, stand({ 1 => [3, 19], 2 => [4, 19] }, "daruma"), stand({ 2 => [6, 19] }, "daruma")],
    ["rejuvenation", 135, :rjv_slabs_lit, 7, flags(:var => 216, :to => 2), flags(:var => 216, :to => 1)]
  ]

  COUNTS.each do |game, map, label, total, into, out|
    test "a piece out of its place is told by the count alone: #{game} #{map}, #{label}" do
      on(game, map) do
        assert_includes frame { into.call(self) }, count(label, 2, total)
        lines = frame { out.call(self) }
        assert_includes lines, count(label, 1, total)
        refute lines.any? { |line| line.include?(t(:puzzle_reset)) }, lines.inspect
      end
    end
  end

  test "a count that does start over still says so, with where it stands" do
    on("sevii", 240) do
      $game_variables[51] = 2
      frame
      told = PokeAccess.sentences([t(:puzzle_reset), count(:sevii_tanoby_count, 0, 7)])
      assert_includes frame { $game_variables[51] = 0 }, told
    end
  end

  test "Espurr's friendship, which only the info key tells, says nothing as it drops" do
    on("rejuvenation", 95) do
      frame { $game_variables[532] = 300 }
      assert_equal [], frame { $game_variables[532] = 240 }
      assert_includes PokeAccess::Info.map_text.to_s, count(:rj_espurr_friendship, 240, 1000)
    end
  end

  # Stands event id on (x, y), placing it if the map does not have it.
  def stand(id, x, y, name)
    ev = $game_map.events[id] || place(id, x, y, name)
    ev.x = x
    ev.y = y
  end

  private

  def t(*args); PokeAccess::I18n.t(*args); end

  # The line of a count.
  def count(label, n, total); t(:puzzle_progress, :label => t(label), :n => n, :of => total); end

  # The puzzles of a game on a map, with the assist, its floor lit in Realidea's room where its pieces are to go.
  def on(game, map)
    Harness.load_puzzles(game)
    on_map(map, 1, 1)
    $game_variables[750] = 12
    PokeAccess::Config.puzzle_assist = true
    lit = $game_map.method(:terrain_tag)
    $game_map.define_singleton_method(:terrain_tag) { |x, y, *_rest| x < 6 && y == 19 ? 43 : 0 }
    frame
    yield
  ensure
    $game_map.define_singleton_method(:terrain_tag, lit) if lit
  end

  def frame
    SpeakCapture.clear
    yield if block_given?
    World.next_frame
    PokeAccess::Puzzles.tick
    SpeakCapture.lines
  end
end
