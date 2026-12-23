module PokeAccess
  # Insurgence's Trainer Detection (its own option, on by default): two dark bars fade in over the map while one step
  # more would put the player in sight of a trainer not yet beaten (picture 22, Game_Player#darkenScreenIfNecessary),
  # and out when it would not. Their coming in is said once; their leaving is silent.
  module InsurgenceTrainerWarning
    PICTURE = 22
    NAME = "trainer_prebattle_warning"
    # The switch the game keeps on while the bars are to show.
    SHOWING = 451

    # Whether the bars are on the screen, or coming in.
    def self.bars?
      return false unless $game_switches && $game_switches[SHOWING]
      picture = $game_screen.pictures[PICTURE]
      picture.name.to_s == NAME && picture.opacity > 0
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # One frame: the bars said as they come in.
    def self.poll
      on = bars?
      PokeAccess.speak(PokeAccess::I18n.t(:trainer_near), false) if on && !@said
      @said = on
    end
  end
end

PokeAccess::Game.define("insurgence") do
  poll_each_frame { PokeAccess::InsurgenceTrainerWarning.poll }
end
