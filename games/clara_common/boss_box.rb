# The boss battles of Clara Dragon's games (NO_CAPTURES_SWITCH, each game's own number): the boss, always battler 1, has a
# box of its own, which draws no level (Edas' 0222_UI Battle, Perseida's 0267_NewBattle_UI). Its lives are
# plugins/battle_lives.rb's.
module PokeAccess
  module ClaraBossBox
    # Whether a battler is the boss whose box it is.
    def self.boss?(b)
      ($game_switches[NO_CAPTURES_SWITCH] rescue false) && (b.index rescue nil) == 1 ? true : false
    end
  end
end

PokeAccess::Game.define("clara_common") do
  override("PokeAccess::Battle", :boss_box?) { |_mod, _original, args| PokeAccess::ClaraBossBox.boss?(args[0]) }
  override("PokeAccess::Battle", :shown_level) do |_mod, original, args|
    PokeAccess::ClaraBossBox.boss?(args[0]) ? nil : original.call
  end
end
