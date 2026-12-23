# Soulstones 2's use of the Modern Quest System (plugins/quest_ui.rb): the overview takes the stage
# (getQuestDescription(quest, stage)), completed quests have no "new" badge, and the main story's quests are told apart
# by their red name alone.
PokeAccess::Game.define("soulstones2") do
  override("PokeAccess::QuestUI", :overview) do |_mod, _original, args|
    $quest_data.getQuestDescription(args[0], args[1])
  end

  override("PokeAccess::QuestUI", :new_badge?) do |_mod, original, args|
    original.call && !(getCompletedQuests.include?((args[0].id rescue nil)) rescue false)
  end

  override("PokeAccess::QuestUI", :color_mark) do |_mod, _original, args|
    (args[0].color == colorQuest("red") rescue false) ? PokeAccess::I18n.t(:quest_story) : nil
  end
end
