# What a declaration is given and nothing reads (PokeAccess::Declared): noted once with the line of the profile that gave
# it, in the log and the diagnostic dump, the declaration going on with the rest.
class DeclaredTest < PokeAccessTest
  Declared = PokeAccess::Declared
  MAP = 9_999

  test "each verb of a puzzle notes the options it does not read and takes the ones it does" do
    { "watch :swich" => lambda { |b| b.watch(:switch => 1, :swich => 1, :label => :x) },
      "name :asist" => lambda { |b| b.name(3, :x, :asist => true) },
      "hide :wen" => lambda { |b| b.hide(3, :wen => 1) },
      "obstacle :mving" => lambda { |b| b.obstacle(/x/, :mving => true) },
      "phase :hnt" => lambda { |b| b.phase(lambda { true }, :hnt => :x) },
      "phase :track :gol" => lambda { |b| b.phase(lambda { true }, :track => { :event => 1, :gol => [1, 1, 1, 1] }) },
      "phase :spots :lable" => lambda { |b| b.phase(lambda { true }, :spots => [{ :at => [1, 1], :lable => :x }]) },
      "right_choice :takes :swtch" => lambda { |b| b.right_choice(3, :takes => { :swtch => 1 }) },
      "count :hide_zeros" => lambda { |b| b.count(:x, :var => 1, :hide_zeros => true) },
      "watch without :switch or :var or :self or :event" => lambda { |b| b.watch(:label => :x) },
      "spot without :at or :event" => lambda { |b| b.spot(:label => :x) } }.each do |want, verb|
      assert_equal [want], noted { verb.call(PokeAccess::World::Mechanics::Builder.new(:state)) }, want
    end
  end

  test "what a phase and a right choice take as a word or a lambda is left alone" do
    got = noted do
      b = PokeAccess::World::Mechanics::Builder.new(:state)
      b.phase(lambda { true }, :spots => lambda { [] }, :progress => { :var => 3, :label => :x })
      b.right_choice(3, :takes => [:transfer, { :switch => 4 }], :avoids => :battle)
    end
    assert_equal [], got
  end

  test "a profile's words out of the lists they belong to are noted, and the right ones are not" do
    { "event_category :objets" => lambda { |d| d.event_category(:objets) { false } },
      "battle_call :traner" => lambda { |d| d.battle_call(/zzz_never/, :traner) },
      "name_event :sprit" => lambda { |d| d.name_event(:loc_exit, :map => MAP, :event => 1, :sprit => "x") },
      "name_event :loc_exit without :map and :event, or :sprite alone" => lambda { |d| d.name_event(:loc_exit, :when => 1) },
      "read_on_open :timing :befor" => lambda { |d| d.read_on_open("ZzNoScene", :pbStartScene, :timing => :befor) { nil } },
      "focus_reader ZzNoScene :indx" => lambda { |d| d.focus_reader("ZzNoScene", :indx => :@sel) { nil } },
      "hook on ZzNoScene#pbUpdate :hook_containr" => lambda { |d| d.after("ZzNoScene", :pbUpdate, :hook_containr => true) { nil } },
      "config :sound_nav, :fulll" => lambda { |d| d.config(:sound_nav, :fulll) },
      "mechanic :stat" => lambda { |d| d.mechanic(:stat, MAP) } }.each do |want, call|
      assert_equal [want], noted { profile(&call) }, want
    end
    right = noted do
      profile do |d|
        d.event_category(:objects) { false }
        d.read_on_open("ZzNoScene", :pbStartScene, :timing => :before) { nil }
        d.config(:sound_nav, PokeAccess::Config.sound_nav)
      end
    end
    assert_equal [], right
  end

  test "a setting of a kind there is none of is noted, and giving it a value raises nothing" do
    cfg = PokeAccess::Config
    had = cfg.settings.dup
    got = noted do
      profile do |d|
        d.setting(:zz_declared, true, :flg, :general, :lbl_language, :help_language)
        d.config(:zz_declared, false)
      end
    end
    assert_equal ["setting :zz_declared of kind :flg"], got
  ensure
    cfg.settings.replace(had)
  end

  test "a note says the file and line, is kept once and shows in the diagnostic dump" do
    lines = keeping_notes do
      2.times { Declared.options("verb", { :a => 1, :b => 2 }, [:a]) }
      [Declared.unknown.dup, PokeAccess::Keys.diag_build([:diag_focus])]
    end
    assert_equal 1, lines[0].length
    assert_match(/\Averb :b \(.*declared_test\.rb:\d+\)\z/, lines[0][0])
    assert_includes lines[1], "declared: unknown=#{lines[0].inspect}"[0, 60]
  end

  private

  # What the block's declarations leave noted, each without its place.
  def noted
    keeping_notes do
      yield
      Declared.unknown.map { |line| line.sub(/ \([^()]*\)\z/, "") }
    end
  end

  # Runs the block with no notes kept, and puts back the notes, the rules and the setting it may touch.
  def keeping_notes
    loc = PokeAccess::Locator
    was = Declared.unknown.dup
    kept = [loc.instance_variable_get(:@rules)[:category].dup, loc::BATTLE_CALLS.dup, PokeAccess::Config.sound_nav]
    named = loc.instance_variable_get(:@named)[:places].dup
    Declared.unknown.clear
    yield
  ensure
    Declared.unknown.replace(was)
    loc.instance_variable_get(:@rules)[:category].replace(kept[0])
    loc::BATTLE_CALLS.replace(kept[1])
    loc.instance_variable_get(:@named)[:places].replace(named)
    PokeAccess::Config.sound_nav = kept[2]
    PokeAccess::World::Mechanics.instance_variable_get(:@defs).delete(MAP)
  end

  def profile(&blk)
    blk.call(PokeAccess::Game::Definition.new("generic"))
  end
end
