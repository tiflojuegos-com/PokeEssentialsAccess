module PokeAccess
  # The words Rejuvenation's summary paints under "To Next Lv." in place of a figure for a Pokemon held at the level cap
  # or at the top level (getEXPBarText).
  module RejuvLevelCap
    # Those words, or nil while the page paints the experience left.
    def self.words(pk)
      t = PokeAccess.clean(pk.getEXPBarText.to_s)
      t =~ /\A-?\d+\z/ ? nil : t
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  override("PokeAccess::Summary", :exp_next_fact) do |_mod, original, args|
    PokeAccess::RejuvLevelCap.words(args[0]) || original.call
  end
end
