# Essentials 18's battle box draws an icon of its own for a bad poisoning (0149_PokeBattle_SceneElements).
PokeAccess::Game.define("thisgymofmine") do
  override("PokeAccess::Battle", :badly_poisoned?) do |_mod, _original, args|
    (args[0].status rescue nil) == PBStatuses::POISON && (args[0].statusCount rescue 0).to_i > 0
  end
end
