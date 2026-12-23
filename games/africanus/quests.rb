# Africanvs' quest log (Easy Questing): some quests' names are painted in a colour of their own, said after the name from
# medium; the rest are white.
module PokeAccess
  module AfricanusQuests
    # The colours of the game's quests, as pbColor gives them (:LIGHTPURPLE, :LIGHTORANGE and :LIGHTBLUE), and the key
    # each is said with.
    MARKS = [[[168, 107, 226], :af_quest_purple], [[255, 186, 107], :quest_in_orange],
             [[18, 235, 170], :edas_quest_blue]]

    # The spoken mark of a quest's colour, or nil.
    def self.mark(quest)
      c = quest.color
      row = c && MARKS.find { |rgb, _key| rgb == [c.red.to_i, c.green.to_i, c.blue.to_i] }
      row ? PokeAccess::I18n.t(row[1]) : nil
    end
  end
end

PokeAccess::Game.define("africanus") do
  override("PokeAccess::Quests", :color_mark) { |_mod, _original, args| PokeAccess::AfricanusQuests.mark(args[0]) }
end
