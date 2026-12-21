module PokeAccess
  # Zeta's bag rows (Window_PokemonBag#drawItem, 0097_PokemonBag.rb) badge an item registered to one of its three keys
  # (registeredItem to registeredItem3, the Controls screen's "Registered #1" to "#3", Q, W and E by default) with
  # that key's icon (bagReg to bagReg3, which paint Q, W and E), whatever its count. The three are drawn in one spot,
  # opaque and in that order, so an item on several keys shows the last one alone.
  module ZetaBag
    SLOTS = [[:registeredItem, 16, "Q"], [:registeredItem2, 17, "W"], [:registeredItem3, 18, "E"]]

    # The name stands as the game gives it.
    def self.name(_ad, _itemid)
      nil
    end

    # The row's badge as a bag mark: the key of the last slot it is registered to, the icon left on top.
    def self.marks(bag, itemid)
      shown = SLOTS.reverse.find { |slot, _row, _letter| (bag.send(slot) rescue nil) == itemid }
      shown ? [[:zo_bag_key, { :key => key_name(shown[1], shown[2]) }]] : []
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # The key the game's Controls screen binds to that row ($PokemonSystem.gameControls), else its default letter.
    def self.key_name(row, letter)
      control = (($PokemonSystem.gameControls rescue nil) || [])[row]
      name = (control.keyName rescue nil).to_s
      name.empty? ? letter : name
    end
  end
end

unless PokeAccess::Menus.bag_decorators.include?(PokeAccess::ZetaBag)
  PokeAccess::Menus.bag_decorators.push(PokeAccess::ZetaBag)
end

# The key badges stand for the core's single registered mark.
PokeAccess::Game.define("zetaomicron") do
  override("PokeAccess::Menus", :bag_registered?) { |_m, _original, _a| false }
end
