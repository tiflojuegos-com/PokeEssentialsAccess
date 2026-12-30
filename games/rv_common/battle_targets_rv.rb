# The engine's further target choices in doubles, on the info keys as core has its pbChooseTarget and its Ball's: the one
# for a move with a single foe or ally to pick (Reborn, Rejuvenation) and Acupressure's (Desolation).
PokeAccess::Game.define("rv_common") do
  [:pbChooseTargetOneSide, :pbChooseTargetAcupressure].each do |meth|
    around("PokeBattle_Scene", meth, :optional => true) do |scene, nxt, args|
      PokeAccess::BattleG6.with_target_choice(scene, args[0]) { nxt.call }
    end
  end
end
