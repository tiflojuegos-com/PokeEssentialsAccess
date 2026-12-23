# Hero Legacy's trainer card (99_HL Fixes, 009_Trainer Medals.rb): the medals it draws once earned, four gold ones for the
# story and eight silver ones for achievements, and the colour the card takes with the greater feats, all pictures. Said
# behind the card's front.
module PokeAccess
  module HeroLegacyCard
    STORY = { :AOROA_CHAMPION => :hl_medal_champion, :HERO_LEGACY => :hl_medal_legacy, :QUEST_MASTER => :hl_medal_quests,
              :NATIONAL_DEX => :hl_medal_dex }
    COLOURS = { "card_1" => :hl_card_green, "card_2" => :hl_card_silver, "card_3" => :hl_card_gold,
                "card_4" => :hl_card_black }

    # The card's colour, where it is not the first one, and the medals on it by name, or nil with neither.
    def self.line
      game = ::HLTrainerMedals
      gold = game::STORY_MEDALS.select { |m| game.story_medal_unlocked?(m) }.map { |m| PokeAccess::I18n.t(STORY[m]) }
      silver = game::ACHIEVEMENT_MEDALS.select { |m| game.achievement_medal_unlocked?(m) }.map { |m| achievement(m) }
      colour = COLOURS[game.trainer_card_filename]
      t = PokeAccess.sentences([colour ? PokeAccess::I18n.t(colour) : nil, listed(:hl_medals_gold, gold),
                                listed(:hl_medals_silver, silver)])
      t.empty? ? nil : t
    end

    # The medals of one metal after its word, or nil for none.
    def self.listed(key, names)
      names.empty? ? nil : PokeAccess::I18n.t(key, :list => names.join(", "))
    end

    # An achievement's medal by the name the game's list of achievements gives it, or the creator's battle, which has none.
    def self.achievement(medal)
      entry = (::Achievements.list[medal.to_s] rescue nil)
      entry ? _INTL(entry["name"]) : PokeAccess::I18n.t(:hl_medal_creator)
    end
  end
end

PokeAccess::Game.define("herolegacy") do
  override("PokeAccess::TrainerCard", :read_face) do |_mod, original, args|
    ret = original.call
    medals = args[1] ? (PokeAccess::HeroLegacyCard.line rescue nil) : nil
    PokeAccess.speak(medals, false) if medals
    ret
  end
end
