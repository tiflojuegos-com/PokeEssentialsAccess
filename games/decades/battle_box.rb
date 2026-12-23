module PokeAccess
  # Decades took out the message of a Pokémon that levels up in battle and the panels of its gains: only its box shows the
  # new level, said once the experience is in and before the moves it brings.
  module DecadesBattleBox
    # Runs what a party Pokémon gains, the block, with the level its box shows noted; one with no box shows nothing.
    def self.gaining(battle, party_index)
      @battler = battle.pbFindBattler(party_index)
      @level = @battler ? @battler.level : nil
      ret = yield
      level_shown
      ret
    ensure
      @battler = nil
    end

    # Says the level the box shows when it is not the one last said, queued.
    def self.level_shown
      return if @battler.nil? || @battler.level == @level
      @level = @battler.level
      PokeAccess.speak(PokeAccess::I18n.t(:mep_level_up, :name => @battler.name, :n => @level), false)
    end
  end
end

PokeAccess::Game.define("decades") do
  around("Battle", :pbGainExpOne, :hook_container => true) do |battle, nxt, args|
    PokeAccess::DecadesBattleBox.gaining(battle, args[0]) { nxt.call }
  end
  before("Battle", :pbLearnMove) { |_battle, _args| PokeAccess::DecadesBattleBox.level_shown }
end
