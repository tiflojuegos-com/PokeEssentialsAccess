# Solar Light's Victory Isle and Tropic Jungle on the shipped profile: the hint for each side of the isle, and the flowers
# of the gardener's errand, with the number he takes for the assist alone.
class SolarlightPulidoTest < PokeAccessTest
  test "Victory Isle's hint follows the side of the isle, with the assist alone" do
    on_map(227)
    stand(176, 46)
    refute_includes info_key.to_s, t(:solar_isle_h_east)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:solar_isle_h_east)
    stand(84, 21)
    assert_includes info_key, t(:solar_isle_h_east)
    by_water(:yes) do
      stand(62, 47)
      assert_includes info_key, t(:solar_isle_h_west)
      stand(88, 35)
      assert_includes info_key, t(:solar_isle_h_west)
    end
  end

  test "the sea around the west of Victory Isle, which leads nowhere, is told the way through the cave" do
    on_map(227)
    PokeAccess::Config.puzzle_assist = true
    by_water(:no) do
      stand(40, 95)
      assert_includes info_key, t(:solar_isle_h_east)
    end
    by_water(:unknown) do
      stand(62, 47)
      assert_includes info_key, t(:solar_isle_h_west)
    end
  end

  test "Tropic Jungle lists its flowers by colour while the gardener's errand is on, and the assist gives his number" do
    was = $game_self_switches
    $game_self_switches = {}
    on_map(196)
    assert_equal [], flowers
    errand("A")
    assert_equal({ t(:solar_flower_red) => 14, t(:solar_flower_blue) => 9 }, flowers.group_by { |n| n }.map { |n, all| [n, all.length] }.to_h)
    refute_includes info_key.to_s, t(:solar_flowers_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:solar_flowers_hint)
    errand("B")
    assert_equal [], flowers
    refute_includes info_key.to_s, t(:solar_flowers_hint)
  ensure
    $game_self_switches = was
  end

  private

  # Runs the block with League Gateway within reach by water, out of it, or not known yet (:yes, :no, :unknown).
  def by_water(answer)
    regions = (class << PokeAccess::Routes::Regions; self; end)
    regions.send(:alias_method, :spec_water, :water)
    regions.send(:define_method, :water) { Struct.new(:answer) { def status(_tiles); [answer]; end }.new(answer) }
    yield
  ensure
    regions.send(:alias_method, :water, :spec_water)
    regions.send(:remove_method, :spec_water)
  end

  def flowers
    PokeAccess::Puzzles.category_targets.map { |tg| tg.name }
  end

  def errand(letter)
    $game_self_switches[[199, 11, letter]] = true
    World.next_frame
  end

  def t(key, vars = {})
    PokeAccess::I18n.t(key, vars)
  end

  def on_map(map)
    Harness.load_puzzles("solarlight")
    PokeAccess::Config.puzzle_assist = false
    $game_map.map_id = map
    stand(1, 1)
  end

  def stand(x, y)
    $game_player.x = x
    $game_player.y = y
    World.next_frame
  end

  def info_key
    PokeAccess::Info.map_text
  end
end
