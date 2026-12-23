# Soulstones 2's own databoxes (games/soulstones2/battle_boxes.rb): the icons of a boss's and of a raid's, and the
# shields a boss's keeps drawn.

# The plugins' databoxes, drawn as they are built. They hold the plugins' class names only while the file binds.
class SS2OwnBox
  def initialize(battler); @battler = battler; refresh; end

  def draw(*icons)
    pbDrawImagePositions(nil, icons.map { |name| ["Graphics/Pictures/#{name}", 0, 0] })
  end
end

class SS2BossBox < SS2OwnBox
  def refresh; draw("shiny"); end
end

class SS2RaidBox < SS2OwnBox
  def refresh; draw("shiny", "Battle/icon_own"); end
end

ss2_boxes = { :BossPokemonDataBox => SS2BossBox, :RaidPokemonDataBox => SS2RaidBox }
ss2_boxes.each { |name, box| Battle::Scene.const_set(name, box) }
begin
  ss2_boxes_file = File.join(Harness::ROOT, "games", "soulstones2", "battle_boxes.rb")
  eval(Harness.source(ss2_boxes_file), TOPLEVEL_BINDING, ss2_boxes_file)
ensure
  ss2_boxes.each_key { |name| Battle::Scene.send(:remove_const, name) }
end

class Ss2BattleBoxesGdTest < PokeAccessTest
  # A battler as its box and the keys read it: a boss or not, with the shields it keeps.
  Fighter = Struct.new(:name, :index, :isbossmon, :shieldCount, :pokemon, :level, :hp, :totalhp, :status)

  test "reads the icons of a boss's box, after what it is, and of a raid's" do
    kept = [SS2BossBox, SS2RaidBox].map do |box|
      foe = fighter(0)
      foe.isbossmon = false if box == SS2RaidBox
      box.new(foe)
      PokeAccess::Battle.shown_marks(foe).length
    end
    assert_equal [2, 2], kept
  end

  test "says a boss as one as its box comes up, then the shields drawn on it, and those again only when they rise" do
    boss = fighter(3)
    box = SS2BossBox.new(boss)
    [3, 1, 2].each { |n| boss.shieldCount = n; box.refresh }
    marks = [PokeAccess::I18n.t(:bt_mark_boss), PokeAccess::I18n.t(:pk_shiny)].join(", ")
    entry = PokeAccess::I18n.t(:bt_marks_entry, :name => "Jefe", :marks => marks)
    assert_equal [[entry, false], [shields(3), false], ["Jefe, #{shields(2)}", false]], SpeakCapture.log
  end

  test "where the marks are left out as it comes up, the shields say whose they are" do
    brief, medium = vb_levels { SpeakCapture.clear; SS2BossBox.new(fighter(3)); SpeakCapture.lines.dup }
    assert_equal [["Jefe, #{shields(3)}"], shields(3)], [brief, medium.last]
  end

  test "counts no shields for a boss on the player's side, whose box draws none, nor for a plain foe" do
    ally = fighter(2, 0)
    plain = Fighter.new("Pidgey", 1, false, 0, Object.new)
    assert_equal [[], []], [ally, plain].map { |b| PokeAccess::Battle.shown_marks(b) }
  end

  test "says the shields once on the HP line at every level of the marks" do
    level = PokeAccess::Config.verbosity
    counts = [:high, :low].map do |lv|
      PokeAccess::Config.verbosity = lv
      PokeAccess::Battle.battler_state(fighter(2), true).scan(shields(2)).length
    end
    assert_equal [1, 1], counts
  ensure
    PokeAccess::Config.verbosity = level
  end

  private

  # A boss with n shields, on the foe's side unless told.
  def fighter(n, index = 1)
    Fighter.new("Jefe", index, true, n, Object.new, 50, 80, 100, :NONE)
  end

  # The shields drawn, as said.
  def shields(n)
    PokeAccess::I18n.t(:ss2_shields, :n => n)
  end
end
