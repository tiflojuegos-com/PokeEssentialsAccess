# Perseida's quest detail (0237_Quest_UI) moves the location to the second page and paints neither the stage count nor the
# time, and its reward stays in sight while the quest runs: each page is said as this copy paints it.
PokeAccess::Game.define("perseida") do
  override("PokeAccess::QuestUI", :description_lines) do |mod, _original, args|
    quest, id = args
    [mod.labeled(:quest_overview, ($quest_data.getQuestDescription(id) rescue nil)),
     mod.labeled(:quest_task, ($quest_data.getStageDescription(id, (quest.stage rescue nil)) rescue nil))]
  end
  override("PokeAccess::QuestUI", :other_lines) do |mod, _original, args|
    quest, id = args
    place = ($quest_data.getStageLocation(id, (quest.stage rescue nil)) rescue nil)
    [PokeAccess::I18n.t(:quest_location, :text => mod.shown(place)),
     PokeAccess::I18n.t(:quest_giver, :who => mod.shown(($quest_data.getQuestGiver(id) rescue nil))),
     PokeAccess::I18n.t(:quest_where, :where => mod.shown((quest.location rescue nil))),
     PokeAccess::I18n.t(:quest_reward, :what => mod.shown(($quest_data.getQuestReward(id) rescue nil)))]
  end
end
