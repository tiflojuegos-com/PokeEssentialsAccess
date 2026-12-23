module PokeAccess
  # The slot Rejuvenation's command menu paints while a ball can be thrown (DefaultBallDisplay): the default Poke Ball
  # and the key that picks it. The ball itself is read once picked (own_voice.rb).
  module RejuvDefaultBall
    # Says the slot's key and ball, queued behind the command, the first time a battle paints it.
    def self.hint(display)
      return unless PokeAccess.ivar(display, :@canthrow) && PokeAccess::Verbosity.hints?
      return if PokeAccess.ivar(display, :@access_slot_said)
      display.instance_variable_set(:@access_slot_said, true)
      ball = PokeAccess::Data.item_name($PokemonBag.defaultBall).to_s
      return if ball.empty?
      key = PokeAccess::KeyHints.key(:a, "Z")
      PokeAccess.speak(PokeAccess::I18n.t(:rj_ball_slot, :key => key, :ball => ball), false, :menu)
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  after("DefaultBallDisplay", :pbSet, :optional => true) { |display, _r, _a| PokeAccess::RejuvDefaultBall.hint(display) }
end
