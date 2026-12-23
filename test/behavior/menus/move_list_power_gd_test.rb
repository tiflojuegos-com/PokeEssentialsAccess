# The hand-drawn move lists' power (MoveList.detail): the figure the relearner paints, display_damage where the
# game's move data has it (v20 to v21.1, and Sky's base power) unless the game declares display_power (Anil) or a
# reader names the one its list paints, else v22's display_power, else the plain figure; each test pins the game's
# figure, the gamedata pass loading Anil's.
class MoveListPowerGdTest < PokeAccessTest
  def setup
    super
    @painted = PokeAccess::SummaryGameData.instance_variable_get(:@painted_power)
    PokeAccess::SummaryGameData.painted_power(:display_damage)
  end

  def teardown
    PokeAccess::SummaryGameData.painted_power(@painted)
    super
  end

  test "a game that declares display_power is read by it where the data has both" do
    PokeAccess::SummaryGameData.painted_power(:display_power)
    with_shown(:display_power, 102) { with_shown(:display_damage, 60) { PokeAccess::MoveList.detail(relearner) } }
    assert_equal [move_line(102)], SpeakCapture.lines
  end

  test "a reader that names the figure its list paints is read by it over the game's" do
    PokeAccess::SummaryGameData.painted_power(:display_power)
    with_shown(:display_power, 102) do
      with_shown(:display_damage, 60) { PokeAccess::MoveList.detail(relearner, :display_damage) }
    end
    assert_equal [move_line(60)], SpeakCapture.lines
  end

  test "v22's move data, with display_power and no display_damage, says the power its relearner paints" do
    with_shown(:display_power, 102) { PokeAccess::MoveList.detail(relearner) }
    assert_equal [move_line(102)], SpeakCapture.lines
  end

  test "display_damage stays first where the data has both, as Sky's relearner paints it" do
    with_shown(:display_power, 102) { with_shown(:display_damage, 60) { PokeAccess::MoveList.detail(relearner) } }
    assert_equal [move_line(60)], SpeakCapture.lines
  end

  test "v21's move data still says its display_damage" do
    with_shown(:display_damage, 120) { PokeAccess::MoveList.detail(relearner) }
    assert_equal [move_line(120)], SpeakCapture.lines
  end

  test "data with neither says the plain power" do
    PokeAccess::MoveList.detail(relearner)
    assert_equal [move_line(40)], SpeakCapture.lines
  end

  test "a display figure that raises gives way to the next" do
    with_shown(:display_damage, nil) do
      GameData::Move.send(:define_method, :display_power) { |_pk, _mv = nil| raise "no Pokemon" }
      begin
        PokeAccess::MoveList.detail(relearner)
      ensure
        GameData::Move.send(:remove_method, :display_power)
      end
    end
    assert_equal [move_line(40)], SpeakCapture.lines
  end

  private

  # TACKLE's line as the list says it from the stub's data, with the power given, led by the Pokemon it teaches.
  def move_line(power)
    t = PokeAccess::I18n
    ["Species1", t.t(:list_entry, :name => "MoveTACKLE", :n => 1, :tot => 1), t.t(:mv_type, :t => "TypeTYPE1"), t.t(:cat_physical), t.t(:mv_power, :p => power.to_s),
     t.t(:mv_acc, :a => 100), "descTACKLE"].join(". ")
  end

  # A relearner teaching a Pokemon, its cursor on TACKLE.
  def relearner
    World.stub_scene(:@pokemon => Poke.build(:name => "Chispa"), :@moves => [:TACKLE],
                     :@sprites => { "commands" => Struct.new(:index).new(0) })
  end

  # Runs the block with GameData::Move answering meth (a display_* name, with the Pokemon and maybe the move) with
  # value.
  def with_shown(meth, value)
    GameData::Move.send(:define_method, meth) { |_pk, _mv = nil| value }
    yield
  ensure
    GameData::Move.send(:remove_method, meth)
  end
end
