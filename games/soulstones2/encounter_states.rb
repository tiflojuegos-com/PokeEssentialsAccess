# Soulstones 2's edited Encounter List UI (002_UI_Encounters, drawPresent) hides no species: one never seen shows its grey
# icon under the mark of a seen one, as any other not caught, so the list and its cursor say it by its name, seen.
PokeAccess::Game.define("soulstones2") do
  override("PokeAccess::EncounterList", :entry) do |_mod, original, _args|
    name, state = original.call
    [name, state == :dex_unknown ? :dex_seen : state]
  end
end
