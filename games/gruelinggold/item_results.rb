# What Grueling Gold's items leave without a word: the game cut the messages that told the HP a medicine restores and
# who holds an item given, leaving the party panel to show them. The party's list says its member again when the choice
# comes back to it; where the screen closes instead (the last medicine, an item given from the Bag) or keeps its page
# (the summary), the result is said here.
module PokeAccess
  module GgItemResults
    @from_bag = false
    @giving = false

    # Runs the Bag's use of an item (the block).
    def self.from_bag
      @from_bag = true
      yield
    ensure
      @from_bag = false
    end

    # Runs the party screen that gives an item chosen in the Bag (the block).
    def self.giving
      @giving = true
      yield
    ensure
      @giving = false
    end

    # Runs an item's use on a Pokemon (the block), then says its HP and state where the use changed them without a word
    # and no more of the item is left to choose another.
    def self.use(item, qty, pkmn)
      was = [pkmn.hp, pkmn.status]
      spoken = PokeAccess.spoken_seq
      ret = yield
      silent = PokeAccess.spoken_seq == spoken && [pkmn.hp, pkmn.status] != was
      PokeAccess.speak(PokeAccess::Party.hp_entry(pkmn), false) if @from_bag && silent && $bag.quantity(item) <= qty
      ret
    end

    # Runs the giving of an item (the block), then says who holds it where neither the game nor the screen does.
    def self.give(pkmn, scene)
      spoken = PokeAccess.spoken_seq
      ret = yield
      said = PokeAccess.spoken_seq != spoken || !(@giving || kept_page?(scene))
      PokeAccess.speak(PokeAccess.sentences([pkmn.name, PokeAccess::Summary.item_fact(pkmn)]), false) if ret && !said
      ret
    end

    # Whether the scene is a summary on a page whose text leaves the item out.
    def self.kept_page?(scene)
      return false unless scene.class.name.to_s =~ /Summary/
      PokeAccess.ivar(scene, :@page_id) != :page_info
    end
  end
end

PokeAccess::Game.define("gruelinggold") do
  kernel("pbUseItem", :around) { |_args, nxt| PokeAccess::GgItemResults.from_bag { nxt.call } }
  kernel("pbGiveItemToPokemon", :around) { |args, nxt| PokeAccess::GgItemResults.give(args[1], args[2]) { nxt.call } }
  around("PokemonPartyScreen", :pbPokemonGiveScreen) { |_s, nxt, _a| PokeAccess::GgItemResults.giving { nxt.call } }
end

PokeAccess::Hooks.wrap_singleton("ItemHandlers", "triggerUseOnPokemon", "gg_item_use", :around) do |args, nxt|
  PokeAccess::GgItemResults.use(args[0], args[1], args[2]) { nxt.call }
end
