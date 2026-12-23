# Revival's copy of the DBK battler panel paints the types of a species not met yet too.
PokeAccess::Game.define("revival") do
  override("PokeAccess::DBKBattlerInfo", :hides_types?) { |_mod, _original, _args| false }
end
