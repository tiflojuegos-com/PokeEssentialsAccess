# Xenoverse's credits (Credits, 0236_Credits2.0, which its constructor plays whole): a roll that is one picture, drawn from the
# lines of PBS/credits.txt the scene keeps in @credits, and a farewell painted as it opens that fades in after it. The roll is
# read queued, as core reads the stock one, and what is left of it stops for the farewell.
module PokeAccess
  module XenoverseCredits
    # The roll's lines; one that is no UTF-8 is in the Latin-1 the file is written in.
    def self.lines(scene)
      (PokeAccess.ivar(scene, :@credits) || []).map do |line|
        (line.unpack("U*") rescue line.unpack("C*")).pack("U*")
      end
    end

    # The scene starts to build itself.
    def self.build
      @building = true
    end

    # Keeps the farewell, the one outline text the scene paints as it builds itself.
    def self.painted(text)
      @farewell = text if @building
    end

    # Reads the roll as it starts.
    def self.watch(scene)
      @building = false
      @scene = scene
      PokeAccess::Credits.arm
      PokeAccess::Credits.roll(scene)
    end

    # Says the farewell once it is in sight, over what is left of the roll.
    def self.poll
      return unless @scene && (PokeAccess.sprite(@scene, "tfp").opacity rescue 0) > 0
      @scene = nil
      PokeAccess::Credits.finish
      PokeAccess.speak(PokeAccess.clean(@farewell), false)
    end

    # Stops what is left of the roll as the scene ends without a farewell.
    def self.unwatch
      @scene = nil
      PokeAccess::Credits.finish
    end
  end
end

PokeAccess::SceneWatcher.wire("Credits", :showCredits, PokeAccess::XenoverseCredits)
PokeAccess::Game.define("xenoverse") do
  before("Credits", :initialize) { |_scene, _a| PokeAccess::XenoverseCredits.build }
  kernel("pbDrawOutlineText", :before) { |args, _r| PokeAccess::XenoverseCredits.painted(args[5]) }
  override("PokeAccess::Credits", :raw_lines) do |_mod, original, args|
    args[0].is_a?(::Credits) ? PokeAccess::XenoverseCredits.lines(args[0]) : original.call
  end
end
