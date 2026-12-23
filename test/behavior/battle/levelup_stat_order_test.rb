# The level-up line from pbLevelUp's old stats: v16-17 pass hp, atk, def, speed, spatk, spdef after the Pokemon and
# battler, both Infinite Fusion (v18 hybrids) hp, atk, def, spatk, spdef, speed; same arity, so the era is passed in.
# The gen-6 battle hooks are evaluated again over a PokeBattle_Scene made here.
class LevelupStatOrderTest < PokeAccessTest
  T = PokeAccess::I18n

  # Gen 6's battle scene as far as its level-up goes: pbLevelUp shows the gains' panel and then the totals', which the
  # modal panel reader would read.
  Scene = Class.new do
    def pbLevelUp(_pokemon, _battler, *_old)
      PokeAccess::ModalPanel.say("Ataque +1")
      PokeAccess::ModalPanel.say("Ataque 101")
      :leveled
    end
  end

  test "reads a v16-17 call's last three old stats as speed, special attack and special defense" do
    line = PokeAccess::Battle.levelup_from_args(call_args(99, 98, 97, 96, 95, 94), false)
    assert_equal gains([:st_hp, 1], [:st_atk, 2], [:st_def, 3], [:st_spatk, 5], [:st_spdef, 6], [:st_speed, 4]), line
  end

  test "reads a v18 call's last three old stats as special attack, special defense and speed" do
    line = PokeAccess::Battle.levelup_from_args(call_args(99, 98, 97, 96, 95, 94), true)
    assert_equal gains([:st_hp, 1], [:st_atk, 2], [:st_def, 3], [:st_spatk, 4], [:st_spdef, 5], [:st_speed, 6]), line
  end

  test "names only the stats that grew, in the summary's order" do
    mon = Poke.build(:totalhp => 50, :attack => 30, :defense => 28, :spatk => 33, :spdef => 26, :speed => 40)
    assert_equal gains([:st_hp, 5], [:st_spatk, 1], [:st_speed, 3]),
                 PokeAccess::Battle.levelup_text(mon, 45, 30, 28, 32, 26, 37)
  end

  test "leaves out a stat whose old value the call did not pass" do
    mon = Poke.build(:totalhp => 50, :attack => 31)
    assert_equal gains([:st_atk, 1]), PokeAccess::Battle.levelup_text(mon, nil, 30, 28, 32, 26, 35)
  end

  test "has no line when nothing grew or there is no Pokemon" do
    mon = Poke.build
    same = [mon.totalhp, mon.attack, mon.defense, mon.spatk, mon.spdef, mon.speed]
    assert_nil PokeAccess::Battle.levelup_text(mon, *same), "nothing grew"
    assert_nil PokeAccess::Battle.levelup_text(nil, 1, 1, 1, 1, 1, 1), "no Pokemon"
  end

  test "says a gen-6 battle's level-up in the v16-17 order, queued, the gains' own panel muted, then the totals" do
    with_scene { |scene| scene.pbLevelUp(*call_args(99, 98, 97, 96, 95, 94)) }
    line = gains([:st_hp, 1], [:st_atk, 2], [:st_def, 3], [:st_spatk, 5], [:st_spdef, 6], [:st_speed, 4])
    assert_equal [[line, false], ["Ataque 101", false]], SpeakCapture.log
  end

  test "keeps what the scene's level-up answers" do
    with_scene { |scene| assert_equal :leveled, scene.pbLevelUp(*call_args(100, 100, 100, 100, 100, 100)) }
  end

  test "the scene holds the game's class name only while the hooks bind, not while a test runs" do
    held = with_scene { |_scene| Object.const_defined?(:PokeBattle_Scene) ? Object.const_get(:PokeBattle_Scene) : nil }
    refute_same Scene, held
  end

  private

  # pbLevelUp's arguments for a Pokemon whose six stats are now 100, with the six old values in the call's order.
  def call_args(*old)
    mon = Poke.build(:totalhp => 100, :attack => 100, :defense => 100, :spatk => 100, :spdef => 100, :speed => 100)
    [mon, nil] + old
  end

  # The level-up line for [stat key, gain] pairs, as the game's level-up panel lists them.
  def gains(*pairs)
    pairs.map { |key, n| T.t(:lvl_stat, :stat => T.t(key), :n => n) }.join(", ")
  end

  # Yields a new scene with the gen-6 battle hooks bound to it.
  def with_scene
    with_files("core/battle/gen6/battle_g6.rb", :named => { :PokeBattle_Scene => Scene }) { yield Scene.new }
  end
end
