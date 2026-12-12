module PokeAccess
  # The defence of Castle Schwarz in the Oblitus Gym (Map661): a battle by turns on the map, the player's troops placed
  # with the action key and "Place here?", the wolves moved by the enemy handler toward the gate. Its banners are
  # pictures with no text to read; each is said as it paints it, the player's with what the field leaves unsaid: the
  # gate's strength (V610, lost below 40, 20 a wolf at it) and the troops still to move this phase (V860 troops,
  # V518 moved).
  module RejuvOblitus
    # Banner picture => the words it paints.
    BANNERS = { "player_phase_S" => "Player Phase", "enemy_phase_S" => "Enemy Phase",
                "wave_clear_S" => "Wave Cleared!" }
    PLAYER_PHASE = "player_phase_S"
    GATE = 610
    TROOPS = 860
    MOVED = 518

    # A banner's words, the player's with the gate and the troops to move; nil for any other picture.
    def self.text(name)
      words = BANNERS[name.to_s]
      return nil unless words
      return words unless name.to_s == PLAYER_PHASE
      left = [$game_variables[TROOPS].to_i - $game_variables[MOVED].to_i, 0].max
      PokeAccess.sentences([words, PokeAccess::I18n.t(:rj_obl_status, :gate => $game_variables[GATE].to_i,
                                                                      :left => left)])
    end

    # Says a banner as it shows, queued behind what is being said.
    def self.shown(name)
      t = text(name)
      PokeAccess.speak(t, false) if t
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  on_picture { |name, _args| PokeAccess::RejuvOblitus.shown(name) }
end
