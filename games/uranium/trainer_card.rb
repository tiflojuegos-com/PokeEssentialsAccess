module PokeAccess
  # Uranium's trainer card front, which draws the game's rules (Nuzlocke, Randomizer or both) as one icon in its
  # corner: the icon's words join what the core reads off the card, where the icon sits. The time it paints is the
  # save's own and the real time since it was loaded.
  module UraniumCard
    # Where pbDrawTrainerCardFront draws the rules icon.
    RULES_AT = [480, 15]

    # Notes the rules the card's icon shows into the capture of the card being read.
    def self.note_rules
      modes = PokeAccess::UraniumLoad.modes($PokemonGlobal)
      return if modes.empty?
      PokeAccess::PaintCapture.note(modes.join(", "), :positions, RULES_AT[0], RULES_AT[1])
    end

    # The play time in seconds as the card works it out, or nil before a save is loaded.
    def self.playtime_seconds
      return nil unless $totalPlayTime && $loadTime
      $totalPlayTime + (Time.now.to_i - $loadTime)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("uranium") do
  around("PokemonTrainerCardScene", :pbDrawTrainerCardFront) do |_s, nxt, _a|
    r = nxt.call
    PokeAccess::UraniumCard.note_rules
    r
  end
  override("PokeAccess::Util", :playtime_seconds) { |_mod, _original, _args| PokeAccess::UraniumCard.playtime_seconds }
end
