module PokeAccess
  # Insurgence's bag rows (Window_PokemonBag#drawItem, 100_PokemonBag.rb) badge an item registered to one of its five
  # keys with that key's letter (registeredItem to registeredItem5: Q, W, E, T, Y), said as the key that uses it, which the
  # Controls screen or the mod may have moved; a piece of clothing worn ($Trainer.clothes 0 to 4) with its slot's icon; and
  # a mega stone shows its count, important item though it is.
  module InsurgenceBag
    KEYS = [[:registeredItem, "Q"], [:registeredItem2, "W"], [:registeredItem3, "E"], [:registeredItem4, "T"],
            [:registeredItem5, "Y"]]

    # The name stands as the game gives it.
    def self.name(_ad, _itemid)
      nil
    end

    # The key that uses the nth registered item: the one the game's Controls screen gives it, else its letter, and for the
    # fourth, still on its letter, the mod's info key, the key it is moved to.
    def self.key_name(n, letter)
      key = PokeAccess::InsurgenceChallenges.game_keys("Registered ##{n}") || letter
      n == 4 && key == letter ? PokeAccess::KeyHints.key(:ins_item4, letter) : key
    end

    # The row's badges as bag marks: the key it is registered to, and worn.
    def self.marks(bag, itemid)
      out = []
      KEYS.each_with_index do |(slot, letter), i|
        out.push([:ins_bag_key, { :key => key_name(i + 1, letter) }]) if (bag.send(slot) rescue nil) == itemid
      end
      worn = ($Trainer.clothes rescue nil)
      out.push(:shop_worn) if worn.is_a?(Array) && worn[0, 5].include?(itemid)
      out
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end
  end
end

unless PokeAccess::Menus.bag_decorators.include?(PokeAccess::InsurgenceBag)
  PokeAccess::Menus.bag_decorators.push(PokeAccess::InsurgenceBag)
end

# The key badges stand for the core's single registered mark; the item storage, which paints no mega stone's count,
# keeps the core's rule.
PokeAccess::Game.define("insurgence") do
  override("PokeAccess::Menus", :bag_registered?) { |_m, _original, _a| false }
  override("PokeAccess::Menus", :bag_row_hides_qty?) do |_m, original, args|
    (pbIsMegaStone?(args[0]) rescue false) ? false : original.call
  end
end
