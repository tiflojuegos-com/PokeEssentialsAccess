# Anil's boss battles: the box of each foe is the boss's, a wide one (databox_special_foe).
PokeAccess::Game.define("anil") do
  override("PokeAccess::Battle", :boss_box?) do |_mod, _original, args|
    PokeAccess.ivar(args[1], :@is_boss_battle) && args[0].index.odd? ? true : false
  end
end
