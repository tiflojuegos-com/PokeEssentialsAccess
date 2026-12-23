# Who speaks on the phone. A call shows two portraits (pictures 1 and 2) beside messages with no name box, and the one talking
# is the one animated: each line is led by the name the game's own boxes give them elsewhere, and by none while both are still.
module PokeAccess
  module AshenPhone
    SLOTS = [1, 2]
    # A portrait's file: whose it is and whether it moves (one file spells it Animataed).
    PORTRAIT = /\APhone_([A-Za-z]+)_(?:\w+_)?(Anima|Still)/
    # The portraits whose file does not carry the name the messages give them.
    NAMES = { "Ekat" => "Josie", "Mafioso" => "Barb" }
    # The two who share a line, as the box of that same scene names them (M027).
    TOGETHER = { %w[Michael Josie] => "Josie and Michael" }
    # The text colours that are someone's own, as the game's list of them says (getSkinColor).
    COLOURS = { 12 => "Lustrous", 16 => "Luciano", 19 => "Lucile", 41 => "Eloise", 49 => "Mordecai", 52 => "Hart" }

    # The name that leads a message, or nil: none off the phone, with nobody talking or for a line with a name box. A line in
    # someone else's colour is theirs, cutting in before their portrait moves, and no one's if they are not in sight.
    def self.lead(message)
      text = message.to_s
      return nil if text =~ PokeAccess::NAME_CODES
      call = portraits
      talking = call.select { |_name, moving| moving }.map { |name, _moving| name }
      return nil if talking.empty?
      own = text =~ /\A\\c\[(\d+)\]/i ? COLOURS[$1.to_i] : nil
      return TOGETHER[talking] || talking.join(", ") if own.nil? || talking.include?(own)
      call.assoc(own) ? own : nil
    end

    # The portraits in sight, as [name, whether it moves].
    def self.portraits
      return [] unless $game_screen
      SLOTS.map { |slot| portrait($game_screen.pictures[slot]) }.compact
    end

    # A picture's portrait, or nil for any other picture and for one out of sight.
    def self.portrait(picture)
      return nil unless picture && picture.opacity.to_f > 0 && picture.name.to_s =~ PORTRAIT
      [NAMES[$1] || $1, $2 == "Anima"]
    end
  end
end

PokeAccess::Game.define("ashenfrost") do
  message_speaker { |message| PokeAccess::AshenPhone.lead(message) }
end
