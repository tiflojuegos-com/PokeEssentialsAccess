# Sevii's quest log (Easy Questing): the story's quests are written in white and the rest in the colour of their group,
# said after the quest's name from medium.
module PokeAccess
  module SeviiQuests
    # The colours that mark a quest, as pbColor gives them, and the key each is said with; white marks nothing.
    MARKS = [[[255, 160, 50], :sv_quest_gold], [[226, 104, 250], :quest_in_pink], [[35, 203, 255], :quest_in_blue],
             [[18, 235, 170], :edas_quest_blue], [[197, 252, 70], :edas_quest_green]]

    # The spoken mark of a quest's colour, or nil.
    def self.mark(quest)
      c = quest.color
      row = c && MARKS.find { |rgb, _key| rgb == [c.red.to_i, c.green.to_i, c.blue.to_i] }
      row ? PokeAccess::I18n.t(row[1]) : nil
    end
  end
end

PokeAccess::Game.define("sevii") do
  override("PokeAccess::Quests", :color_mark) { |_mod, _original, args| PokeAccess::SeviiQuests.mark(args[0]) }
end
