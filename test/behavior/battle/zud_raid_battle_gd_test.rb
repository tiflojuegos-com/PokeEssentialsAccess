# ZUD's Max Raid battle (plugins/zud_raid_battle.rb): the turns, the knock outs and the barrier the boss's databox paints
# in place of its level and sex, said as they change and on its HP key line; no other battler's line changes.
require File.expand_path("ebdx_stand_ins", File.dirname(__FILE__))
EbdxStandIns.load_plugin

module PBEffects
  { :Dynamax => 206, :MaxRaidBoss => 211, :RaidShield => 212, :MaxShieldHP => 213, :KnockOutCount => 215 }.each do |name, id|
    const_set(name, id) unless const_defined?(name)
  end
end

class ZudRaidBattleGdTest < PokeAccessTest
  RAID = PokeAccess::ZudRaidBattle

  # A battler as the HP key asks it, with the raid's effects.
  class Boss
    attr_reader :battle, :effects, :level, :hp, :totalhp, :status, :stages, :name

    def initialize(boss, turns, kos, bars = 0)
      @battle = Object.new
      @effects = { PBEffects::MaxRaidBoss => boss, PBEffects::Dynamax => turns, PBEffects::KnockOutCount => kos,
                   PBEffects::RaidShield => bars, PBEffects::MaxShieldHP => 4 }
      @name = "Gengar"
      @level = 60
      @hp = @totalhp = 100
      @status = :NONE
      @stages = {}
    end

    def index; 1; end
    def displayGender; 0; end
  end

  test "the boss's first paint says the turns, one less than the count, and the knock outs left, queued" do
    boss = Boss.new(true, 11, 4)
    painted(boss)
    assert_equal [["#{t(:ss2_raid_turns, :n => 10)}, #{t(:ss2_raid_kos, :n => 4)}", false]], SpeakCapture.log
  end

  test "a repaint says what changed alone, and the barrier each time it is up again" do
    boss = Boss.new(true, 11, 4)
    painted(boss)
    SpeakCapture.clear
    painted(boss)
    assert_empty SpeakCapture.log
    boss.effects[PBEffects::RaidShield] = 4
    painted(boss)
    boss.effects[PBEffects::Dynamax] = 10
    boss.effects[PBEffects::RaidShield] = 0
    painted(boss)
    boss.effects[PBEffects::RaidShield] = 4
    painted(boss)
    bars = t(:ss2_raid_shield, :n => 4, :max => 4)
    assert_equal [bars, t(:ss2_raid_turns, :n => 9), bars], SpeakCapture.log.map(&:first)
  end

  test "the boss's HP line has the counters and neither level nor sex" do
    line = PokeAccess::Battle.battler_state(Boss.new(true, 6, 1, 2), true)
    assert_equal "#{t(:bt_state_nolevel, :name => 'Gengar', :hp => t(:bt_hp_pct, :n => 100))}, #{t(:ss2_raid_turns, :n => 5)}, " \
                 "#{t(:ss2_raid_kos, :n => 1)}, #{t(:ss2_raid_shield, :n => 2, :max => 4)}", line
  end

  test "another battler keeps its level and says no counter" do
    other = Boss.new(false, 0, -1)
    painted(other)
    assert_empty SpeakCapture.log
    assert_equal 60, PokeAccess::Battle.shown_level(other)
    refute_includes PokeAccess::Battle.battler_state(other, true), t(:ss2_raid_kos, :n => 0)
  end

  private

  def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end

  # A repaint of the battler's databox, as every kind of box tells it.
  def painted(battler)
    box = Object.new
    box.instance_variable_set(:@battler, battler)
    PokeAccess::Battle.note_marks(box, [])
  end
end
