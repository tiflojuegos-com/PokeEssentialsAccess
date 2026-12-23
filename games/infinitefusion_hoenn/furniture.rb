# The furniture of the secret bases (SecretBasesController.rb): a copy of one template event each, said by the game's name
# for the item. Moving one turns the player into it with no text: what is held, the way it faces as it turns and how it
# ends are said. The turn is said before the menu it is chosen on reopens, whose row queues behind.
module PokeAccess
  module IF2Furniture
    # The furniture of the base the player is in, each with its event.
    def self.items
      base = respond_to?(:getEnteredSecretBase, true) ? getEnteredSecretBase : nil
      list = base ? base.layout.items : nil
      list.is_a?(Array) ? list : []
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # The game's name for the item an event draws, or nil.
    def self.name_of(ev)
      item = items.find { |i| (i.getMainEvent rescue nil).equal?(ev) }
      item ? item.name.to_s : nil
    end

    # The game's name for an item by its instance, or nil.
    def self.item_name(id)
      item = items.find { |i| i.instanceId == id }
      item ? item.name.to_s : nil
    end

    def self.held?
      $game_temp.moving_furniture ? true : false
    end

    # Says what the player now is, with the keys that move it while key hints are said.
    def self.held
      name = held? ? item_name($game_temp.moving_furniture) : nil
      return unless name
      t = PokeAccess::I18n
      keys = { :left => PokeAccess::KeyHints.key(:r, t.t(:key_page_down)),
               :right => PokeAccess::KeyHints.key(:l, t.t(:key_page_up)) }
      line = PokeAccess::Verbosity.with_hint(t.t(:if_ho_fur_held, :name => name), t.t(:if_ho_fur_hint, keys))
      PokeAccess.speak(line, false)
    end

    # Says the way an item faces after a turn.
    def self.turned(direction)
      dir = PokeAccess::Routes::Text.dir(direction)
      PokeAccess.speak(PokeAccess::I18n.t(:if_ho_fur_facing, :dir => dir), true)
      @turned_at = PokeAccess.spoken_seq
    end

    # Whether nothing was said since the last turn.
    def self.just_turned?
      !@turned_at.nil? && @turned_at == PokeAccess.spoken_seq
    end

    # Runs the end of a move, or an item put away, and says how it ended: nothing where the item is still held, as the
    # game's message says there is no room.
    def self.ending(id, key)
      name = item_name(id)
      ret = yield
      PokeAccess.speak(PokeAccess::I18n.t(key, :name => name), false) if name && !held?
      ret
    end
  end
end

PokeAccess::Game.define("infinitefusion_hoenn") do
  furniture = PokeAccess::IF2Furniture
  event_name { |ev| furniture.name_of(ev) }
  event_category(:objects) { |ev| furniture.name_of(ev) ? true : false }
  after("SecretBaseController", :moveSecretBaseItem) { |_c, _r, _a| furniture.held }
  after("SecretBaseController", :rotateFurniture) { |_c, _r, _a| furniture.turned($game_player.direction) }
  after("SecretBaseController", :rotateSecretBaseItem) { |_c, _r, a| furniture.turned(a[0].direction) }
  %w[rotate_held_furniture_right rotate__held_furniture_left].each do |fn|
    kernel(fn, :after) { |_a, _r| furniture.turned($game_player.direction) if furniture.held? }
  end
  around("SecretBaseController", :placeFurnitureAtCurrentPosition) do |_c, nxt, a|
    furniture.ending(a[0], :if_ho_fur_placed) { nxt.call }
  end
  around("SecretBaseController", :resetFurniture) do |_c, nxt, a|
    furniture.ending(a[0], $game_temp.moving_furniture_oldItemPosition ? :if_ho_fur_back : :if_ho_fur_stored) { nxt.call }
  end
  override("PokeAccess::Menus", :read_queued?) { |_mod, original, _a| original.call || furniture.just_turned? }
end
