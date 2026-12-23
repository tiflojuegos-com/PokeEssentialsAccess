# The Pinkan Berries held on Pinkan Island, drawn as a row of icons along the top of the screen (updatePinkanBerryDisplay):
# said as their number changes, after the message that gave or took them.
module PokeAccess
  module KantoPinkan
    BERRY = :PINKANBERRY

    # How many are held where the game draws them, or nil elsewhere.
    def self.held
      isOnPinkanIsland() ? $PokemonBag.pbQuantity(BERRY).to_i : nil
    end

    # Says the count the icons now show when it is another; off the island, forgets it.
    def self.shown
      n = held
      return @count = nil if n.nil?
      was = @count || 0
      @count = n
      return if n == was
      name = PokeAccess::Data.item_name(BERRY)
      PokeAccess.speak(PokeAccess::I18n.t(:if_ka_pinkan_held, :name => name, :n => n), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("infinitefusion") do
  kernel("updatePinkanBerryDisplay", :after) { |_a, _r| PokeAccess::KantoPinkan.shown }
end
