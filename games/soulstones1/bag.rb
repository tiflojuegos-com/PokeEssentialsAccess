# Soulstones' own bag (Window_PokemonBag#drawItem and PokemonBag_Scene#pbChooseItem, 0152_PScreen_Bag.rb).
module PokeAccess
  # Its D sorts the pocket (by name, machines by number) and repaints the list with no message.
  module Soulstones1Bag
    @choosing = false

    # Runs one item choice, the loop that listens to the sort key.
    def self.choosing
      was = @choosing
      @choosing = true
      yield
    ensure
      @choosing = was
    end

    # Says the sort when a repaint of the choice comes from its key.
    def self.repainted
      return unless @choosing && Input.trigger?(Input::Z)
      PokeAccess.speak(PokeAccess::I18n.t(:ss1_bag_sorted), true)
    end
  end
end

PokeAccess::Game.define("soulstones1") do
  # The registered icon goes on any registered item, a Repel too, and the frame for one that could be registered sits
  # behind a test comparing pbCanRegisterItem?'s true or false with the item's number, so it never shows.
  override("PokeAccess::Menus", :bag_registered_mark?) { |menus, _original, args| menus.bag_registered?(args[0], args[1]) }
  override("PokeAccess::Menus", :bag_registrable?) { |_mod, _original, _args| false }

  around("PokemonBag_Scene", :pbChooseItem) { |_scene, nxt, _args| PokeAccess::Soulstones1Bag.choosing { nxt.call } }
  after("PokemonBag_Scene", :pbRefresh) { |_scene, _result, _args| PokeAccess::Soulstones1Bag.repainted }

  # Shift, the mod's modifier, marks an item to move in its bag (Input::SHIFT, 0152_PScreen_Bag): that goes on Alt.
  remap_extra(:ss1_mark, 0x10, :ss1_key_shift, :button => :SHIFT)
  key_defaults(:ss1_mark => "Alt")
end
