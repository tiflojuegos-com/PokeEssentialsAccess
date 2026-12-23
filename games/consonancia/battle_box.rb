# Consonancia's databox draws no types beside a battler that has Mega Evolved, gone Primal, Ultra Burst, Dynamaxed or
# Terastallized.
module PokeAccess
  module ConsonanciaBattleBox
    # Whether a battler stands in a form its box draws no types for.
    def self.transformed?(b)
      b.mega? || b.primal? || b.ultra? || b.dynamax? || b.pokemon.terastallized ? true : false
    end
  end
end

PokeAccess::Game.define("consonancia") do
  override("PokeAccess::Battle", :own_types) do |_mod, original, args|
    PokeAccess::ConsonanciaBattleBox.transformed?(args[0]) ? [] : original.call
  end
end
