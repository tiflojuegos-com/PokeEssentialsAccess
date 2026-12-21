# The Exp bar a gen-6 databox paints for the player's own Pokemon (its @showexp), which the HP key says as the share of
# the level's Exp it fills, worked out from PBExperience as the box's refreshExpLevel does; never for a box that hides
# it, a foe's among them.
class ExpBarTest < PokeAccessTest
  # A gen-6 databox that keeps whether it shows the Exp bar, as v16-v18's do.
  class ExpBox < PokemonDataBox
    def initialize(battler, show); super(battler); @showexp = show; end
  end

  # A Pokemon on gen-6's data: its level, its Exp and its growth rate.
  Mon = Struct.new(:level, :exp, :growthrate)

  # A battler as the HP key reads it.
  Fighter = Struct.new(:index, :pokemon, :name, :level, :hp, :totalhp, :status)

  # Gen-6's experience table, shaped for the test: each level starts at a hundred Exp per level, up to level 100.
  module Table
    def self.pbGetStartExperience(level, _rate); [level, 100].min * 100; end
  end

  test "the player's own box says how much of the bar its level's Exp fills" do
    assert_includes state(Mon.new(10, 1045, 0), 0, true), t(:bt_exp_bar, :n => 45)
  end

  test "a box that paints no Exp bar, as a foe's, says none" do
    refute_includes state(Mon.new(10, 1045, 0), 1, false), exp_word
  end

  test "at the top level, where both starts meet, the bar is empty" do
    assert_includes state(Mon.new(100, 10000, 0), 0, true), t(:bt_exp_bar, :n => 0)
  end

  private

  def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end

  # The fixed part of the Exp line, without its number.
  def exp_word
    t(:bt_exp_bar, :n => "").strip
  end

  # The HP key's line for a battler at index holding pk, after its box (showing the Exp bar or not) has refreshed,
  # with the test's table as PBExperience.
  def state(pk, index, show)
    ours = !defined?(PBExperience)
    Object.const_set(:PBExperience, Table) if ours
    b = Fighter.new(index, pk, "Pika", pk.level, 20, 20, 0)
    ExpBox.new(b, show).refresh
    PokeAccess::Battle.battler_state(b)
  ensure
    Object.send(:remove_const, :PBExperience) if ours
  end
end
