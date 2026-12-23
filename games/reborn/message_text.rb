module PokeAccess
  # Reborn's messages as said: one that carries its own spoken text (\tts[...], for the letters written as numbers of
  # its glitched and leetspeak speakers) is said by it, as the game's reader does, and a sign's painted arrows
  # ("<>- Main Street", "^v - 9th Street", "^ Calcenon City") by the directions they point to.
  module RebornText
    OWN = /\\tts\[([^\]]*)\]/i
    ARROWS = { "<" => :dir_left, ">" => :dir_right, "^" => :dir_up, "v" => :dir_down }
    SIGN = /\A(?:[<>^v]{1,2}\s*[-~]|[<>^]\s+[A-Z])/
    ROW = /([<>^v]{1,2})(?:\s*[-~]\s*|\s+(?=[A-Z]))(.*?)(?=\s+[<>^v]{1,2}(?:\s*[-~]|\s+[A-Z])|\z)/

    # The spoken text a message carries, the last where it has several, or nil.
    def self.own(message)
      message.to_s.scan(OWN).flatten.reject { |t| t.strip.empty? }.last
    end

    # A sign's line with each arrow worded; any other line as it is.
    def self.signed(text)
      return text unless text =~ SIGN
      PokeAccess.sentences(text.scan(ROW).map { |arrows, name| "#{directions(arrows)}: #{name}" })
    end

    def self.directions(arrows)
      arrows.split("").map { |a| PokeAccess::I18n.t(ARROWS[a]) }.join(", ")
    end
  end
end

PokeAccess::Game.define("reborn") do
  override(PokeAccess, :dialogue_text) do |_mod, original, args|
    own = PokeAccess::RebornText.own(args[0])
    said = own ? PokeAccess::KeyHints.localize(PokeAccess.clean(own), nil, true) : original.call
    PokeAccess::RebornText.signed(said)
  end

  # Its pages show the painted letters, not the spoken text: such a message is left to the whole reading.
  override("PokeAccess::DialoguePages", :open) do |_mod, original, args|
    PokeAccess::RebornText.own(args[1]) ? false : original.call
  end
end
