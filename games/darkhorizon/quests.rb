# Dark Horizon's quest journal (003_Quest_UI.rb): a quest's one page paints its client under the place, with no key to the
# plugin's second page.
PokeAccess::Game.define("darkhorizon") do
  override("PokeAccess::QuestUI", :description_lines) do |mod, original, args|
    giver = mod.shown(($quest_data.getQuestGiver(args[1]) rescue nil))
    original.call.push(PokeAccess::I18n.t(:quest_giver, :who => giver))
  end
end
