# The PC of Clara Dragon's games turns the box with the page keys (Input::L and Input::R, in the loop over the box and,
# in Perseida, over the party column) without painting the slot's panel again, where core reads the slot: it is said on
# the next frame, once the game has taken the new box as its current one. The arrows on the box's name do paint it.
module PokeAccess
  module ClaraStorage
    @turned = nil

    # Keeps where the cursor is, as the panel is painted for it: the slot is read, and no turn is left to say.
    def self.painted(scene, selection, party)
      scene.instance_variable_set(:@access_pc_at, [selection, party])
      @turned = nil
    end

    # Keeps the scene whose box has just turned.
    def self.turned(scene); @turned = scene; end

    # Says the box a page key turned to and what the cursor is on there.
    def self.poll
      scene = @turned
      return unless scene
      @turned = nil
      selection, party = PokeAccess.ivar(scene, :@access_pc_at)
      PokeAccess::Party.announce_pc(scene, selection, party)
    end
  end
end

PokeAccess::Game.define("clara_common") do
  after("PokemonStorageScene", :pbUpdateOverlay) { |scene, _r, args| PokeAccess::ClaraStorage.painted(scene, args[0], args[1]) }
  # blocks-on-purpose: it holds the slide's animation alone.
  after("PokemonStorageScene", :pbSwitchBoxToLeft, :optional => true) { |scene, _r, _a| PokeAccess::ClaraStorage.turned(scene) }
  # blocks-on-purpose: the same slide, the other way.
  after("PokemonStorageScene", :pbSwitchBoxToRight, :optional => true) { |scene, _r, _a| PokeAccess::ClaraStorage.turned(scene) }
  poll_each_frame { PokeAccess::ClaraStorage.poll }
end
