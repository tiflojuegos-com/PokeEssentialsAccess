# The Battle Camera shows a battle's first message ("¡Un ... salvaje te corta el paso!") in its intro, and the scene then
# drops the one the battle asks for (@ebs_suppress_next_paused), which the core would say as its method starts.
module PokeAccess
  module WfBattleIntro
    # A message the battle hands its scene: kept while the scene is to drop it. A replay asks for it as a plain one.
    def self.asked(battle, message)
      drops = PokeAccess.ivar(battle.scene, :@ebs_suppress_next_paused)
      @dropped = drops ? PokeAccess.dialogue_text(message) : nil
    end

    # Whether a line is the message the scene drops.
    def self.dropped?(message)
      @dropped ? PokeAccess.dialogue_text(message) == @dropped : false
    end
  end
end

PokeAccess::Game.define("worldfrontier") do
  before("Battle", :pbDisplayPaused) { |battle, args| PokeAccess::WfBattleIntro.asked(battle, args[0]) }
  before("Battle", :pbDisplay) { |battle, args| PokeAccess::WfBattleIntro.asked(battle, args[0]) }
  override(PokeAccess, :say_dialogue) do |_mod, original, args|
    original.call unless PokeAccess::WfBattleIntro.dropped?(args[0])
  end
end
