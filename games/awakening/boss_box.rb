# Awakening's boss battles (switch 200): every foe has the boss's databox (databox_boss_foe), no battler a sex sign and no
# foe a level, as the databox draws them. Its lives are plugins/battle_lives.rb's.
module PokeAccess
  module AwakeningBossBox
    SWITCH = 200

    def self.on?
      ($game_switches[SWITCH] rescue false) ? true : false
    end

    # Whether a battler is a foe in a boss battle.
    def self.boss?(b)
      on? && (b.index.odd? rescue false) ? true : false
    end
  end
end

PokeAccess::Game.define("awakening") do
  override("PokeAccess::Battle", :boss_box?) { |_mod, _original, args| PokeAccess::AwakeningBossBox.boss?(args[0]) }
  override("PokeAccess::Battle", :shown_sex) do |_mod, original, _args|
    PokeAccess::AwakeningBossBox.on? ? "" : original.call
  end
  override("PokeAccess::Battle", :shown_level) do |_mod, original, args|
    PokeAccess::AwakeningBossBox.boss?(args[0]) ? nil : original.call
  end
end
