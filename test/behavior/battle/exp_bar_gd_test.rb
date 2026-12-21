# The Exp bar a databox paints for the player's own Pokemon from v19 on (@showExp in v19 and v20, @show_exp_bar from
# v21), which the HP key says as the share of the level's Exp it fills, Pokemon#exp_fraction as the bar takes it;
# never for a box that hides it.
class ExpBarGdTest < PokeAccessTest
  # v21's databox, which keeps whether it shows the Exp bar in @show_exp_bar.
  class V21Box < Battle::Scene::PokemonDataBox
    def initialize(battler, show); super(battler); @show_exp_bar = show; end
  end

  # v19 and v20's, which keep it in @showExp.
  class V20Box < Battle::Scene::PokemonDataBox
    def initialize(battler, show); super(battler); @showExp = show; end
  end

  # A Pokemon as the bar reads it.
  Mon = Struct.new(:exp_fraction)

  # A battler as the HP key reads it.
  Fighter = Struct.new(:index, :pokemon, :name, :level, :hp, :totalhp, :status)

  test "the player's own box says how much of the bar its level's Exp fills, in each era's box" do
    [V21Box, V20Box].each do |box|
      assert_includes state(box, 0, true, 0.459), t(:bt_exp_bar, :n => 45), box.name
    end
  end

  test "a box that paints no Exp bar, as a foe's, says none" do
    [V21Box, V20Box].each do |box|
      refute_includes state(box, 1, false, 0.5), t(:bt_exp_bar, :n => 50), box.name
    end
  end

  test "a box with no Exp bar flag says none" do
    refute_includes state(Battle::Scene::PokemonDataBox, 0, nil, 0.5), t(:bt_exp_bar, :n => 50)
  end

  private

  def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end

  # The HP key's line for a battler at index whose Pokemon fills fraction of its bar, after a box of klass (showing
  # the Exp bar or not; nil for the bare box) has refreshed.
  def state(klass, index, show, fraction)
    b = Fighter.new(index, Mon.new(fraction), "Pika", 30, 20, 20, :NONE)
    (show.nil? ? klass.new(b) : klass.new(b, show)).refresh
    PokeAccess::Battle.battler_state(b)
  end
end
