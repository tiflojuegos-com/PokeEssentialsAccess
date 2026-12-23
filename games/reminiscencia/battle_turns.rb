# Reminiscencia's battles that ask to hold out for some turns paint how many are left beside the command menu
# (pbCommandMenuEx, variable 47); said as the menu slides in, each time their number changes.
module PokeAccess
  module ReminTurns
    # Runs the menu with its paint watched until the line lands.
    def self.watch(scene)
      return yield unless ($game_variables[47].to_i > 0 rescue false)
      PokeAccess::PaintCapture.arm(:rem_turns)
      @scene = scene
      yield
    ensure
      @scene = nil
      PokeAccess::PaintCapture.take(:rem_turns)
    end

    def self.poll
      return unless @scene && PokeAccess::PaintCapture.pending?(:rem_turns)
      t = PokeAccess::PaintCapture.text(PokeAccess::PaintCapture.take(:rem_turns)[0, 1])
      PokeAccess.speak(t, false) if !t.empty? && PokeAccess::Cursor.changed?(@scene, :rem_turns, t)
    end
  end
end

PokeAccess::Game.define("reminiscencia") do
  around("PokeBattle_Scene", :pbCommandMenuEx, :optional => true) do |scene, nxt, _a|
    PokeAccess::ReminTurns.watch(scene) { nxt.call }
  end
  poll_each_frame { PokeAccess::ReminTurns.poll }
end
