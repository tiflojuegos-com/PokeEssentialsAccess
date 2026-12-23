# Core's badge counts said in Decades' own word: its Type Masters give Type Emeralds, which its save and continue panels
# count as "Emeralds".
PokeAccess::Game.define("decades") do
  override("PokeAccess::I18n", :t) do |_mod, original, args|
    args[0] == :tr_badges ? PokeAccess::I18n.t(:dec_emeralds, args[1]) : original.call
  end
end
