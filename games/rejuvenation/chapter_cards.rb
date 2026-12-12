module PokeAccess
  # Rejuvenation's chapter cards (common events 60 to 75): each activates its chapter's quest, then shows ChapterNN_0 to
  # _3 with the title painted on the last ones; chapter 16 is one sheet, Chapter16_0, shifted to the cell of its part
  # and route (V731, V810-V812, V910-V912). The title is said as the card paints it when its first picture shows, for
  # the chapter quest active: the same pictures in a flashback (Map420) belong to a finished chapter and say nothing.
  module RejuvChapters
    # The chapter quests a card is shown for and the title it paints, transcribed.
    TITLES = {
      :Chapter1 => "Chapter 1. Crossroads of Destiny",
      :Chapter2 => "Chapter 2. Redemption",
      :Chapter3 => "Chapter 3. Tainted Light",
      :Chapter4 => "Chapter 4. Isolation",
      :Chapter5 => "Chapter 5. Imprisoned",
      :Chapter6 => "Chapter 6. Nimpossible Predicament",
      :Chapter7 => "Chapter 7. A Teila Fire and Ice",
      :Chapter8 => "Chapter 8. End of Act 1. Those We Lose",
      :Chapter9 => "Chapter 9. No Time Left to Lose",
      :Chapter10 => "Chapter 10. Stopped in Our Tracks",
      :Chapter11 => "Chapter 11. Through the Looking Mask",
      :Chapter12 => "Chapter 12. Remember, I Love You",
      :Chapter13 => "Chapter 13. Conflicting Ren-Union",
      :Chapter14 => "Chapter 14. Death of One, Birth of Another",
      :Chapter15 => "Chapter 15. Vague Clarity",
      :Chapter16Part1 => "Chapter 16, Part 1. End of Act 2. Between Heaven and Hell",
      :Chapter16Part2 => "Chapter 16, Part 2. End of Act 2. All in Vain",
      :Chapter16Part3 => "Chapter 16, Part 3. End of Act 2. Final Gambit",
      :Chapter16RenePart1 => "Chapter 16, Part 1. End of Act 2. Above Heaven and Hell",
      :Chapter16RenePart2 => "Chapter 16, Part 2. End of Act 2. Core Corruption",
      :Chapter16RenePart3 => "Chapter 16, Part 3. End of Act 2. Final Banquet"
    }

    # A card's first picture, with its chapter number.
    FIRST = /\AChapter(\d\d)_0\z/

    # The title of the newest active quest of chapter n that has a card, or nil.
    def self.title(n)
      quests = ($PokemonGlobal.quests.active_quests rescue nil)
      return nil unless quests.is_a?(Array)
      own = /\AChapter#{n.to_i}(?:\D|\z)/
      quest = quests.reverse.find { |q| (q.id rescue nil).to_s =~ own && TITLES[q.id.to_s.to_sym] }
      quest ? TITLES[quest.id.to_s.to_sym] : nil
    end

    # Says a chapter's title, queued, as its card's first picture shows: chapter 16's sheet at its first cell only.
    # param x, y where the picture is shown
    def self.shown(name, x, y)
      m = FIRST.match(name.to_s)
      return unless m && x.to_i == 0 && y.to_i == 0
      t = title(m[1])
      PokeAccess.speak(t, false) if t
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  on_picture { |name, args| PokeAccess::RejuvChapters.shown(name, args[2], args[3]) }
end
