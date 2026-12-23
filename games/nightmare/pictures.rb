# The pictures Nightmare's events show with something to tell. The intro (Map001 event 3) opens on two info screens of a
# few seconds each, then shows both characters for "Left / Right" and the one picked alone for "Are you sure?";
# the school's tournament shows its bracket before each round (Map010 event 32), Theodore the machine part his quest asks
# for (Map113) and the Hall of Fame ends on a thanks (Map143). The characters are described, interrupting, and the pick
# said as its sex before the question; the info screens and the thanks are the game's own words, queued behind what is
# being said, and so are the bracket's pairs, told by the sprites it draws, and the part, named with its look.
module PokeAccess
  module NightmarePictures
    INFO_1 = "The development of this game started during Relic Castle Game Jam #9. Please, before playing the game, " \
             "read the thread at: https://reliccastle.com/threads/7028/ We provided some really useful information " \
             "there, which can have an effect on your playthrough. You can also join our Discord server: " \
             "https://discord.gg/RAr9G5jj"
    # The speed key goes in the %s, as the player has it now.
    INFO_2 = "For example, you can: change the speed of the game using \"%s\" button, check useful info during " \
             "battles using \"M\" and \"N\" buttons, learn and forget moves in the summary menu, turn level caps on " \
             "and off. We hope you will enjoy the game!"
    THANKS = "Thank you for playing!"
    # The brackets of the tournament, by round; each has a copy with the girl's sprite.
    BRACKETS = { "scoreboard_1" => :nmr_bracket_1, "scoreboard_2" => :nmr_bracket_2, "scoreboard_3" => :nmr_bracket_3 }

    # What a picture tells, or nil for one with nothing to tell.
    def self.text(name)
      case name.to_s
      when "InfoPicture1" then INFO_1
      when "InfoPicture2" then format(INFO_2, PokeAccess::KeyHints.key(:l, "Q"))
      when "thanks" then THANKS
      when /\Ascoreboard_/
        key = BRACKETS[name.to_s.sub(/_Female\z/, "")]
        key ? PokeAccess::I18n.t(key, :player => $player.name) : nil
      when "TheodoreParts"
        PokeAccess::I18n.t(:nmr_machine_part, :item => PokeAccess::Data.item_name(PokeAccess::NightmareParts::ITEM))
      end
    end

    # Says a picture just shown, queued, if it tells something.
    def self.shown(name)
      t = text(name)
      PokeAccess.speak(t, false) if t
    end
  end
end

PokeAccess::Game.define("nightmare") do
  picture_texts(
    "choosecharacter" => :nmr_choose_character,
    "introBoy" => :ap_boy,
    "introGirl" => :ap_girl
  )

  on_picture { |name, _args| PokeAccess::NightmarePictures.shown(name) }
end
