# Drimer's Trainer Sensor as La Base de Sky ships it ("Barras entrenadores": Anil, Royal, Revival), and as World Frontier
# edits it, its bars fading in by closeness: two dark bars, or from Sky 1.3 a frame round the screen (:SQUARE), come in
# while a trainer not yet beaten is in range and go out when none is, with no text. Their coming in is said once, as
# soon as they can be seen; their leaving is silent.
module PokeAccess
  module SkyTrainerBars
    @said = false

    # The sprites the sensor may paint on, in order: the top bar, else Sky 1.3's frame, which leaves the bars bare.
    CANVASES = [:@top, :@frame]

    # Whether the bars can be seen: the first row of what they are painted on holds some colour (World Frontier's
    # fade in starts clear).
    def self.opaque?(sensor)
      sprite = CANVASES.map { |iv| PokeAccess.ivar(sensor, iv) }.detect { |s| painted_on?(s) }
      (sprite.bitmap.get_pixel(0, 0).alpha > 0 rescue true)
    end

    # Whether a sprite holds a bitmap to paint on.
    def self.painted_on?(sprite)
      bitmap = (sprite.bitmap rescue nil)
      bitmap && !(bitmap.disposed? rescue false) ? true : false
    end

    # One frame of the bars: says their coming in once while they are in, the first frame they can be seen.
    def self.tick(sensor)
      on = (sensor.triggered? rescue false) ? true : false
      if on && !@said && opaque?(sensor)
        PokeAccess.speak(PokeAccess::I18n.t(:trainer_near), false)
        @said = true
      end
      @said = false unless on
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Hooks.wrap_singleton("TrainerSensor", :update, "sky_trainer_sensor", :after) do |_args, _r|
  PokeAccess::SkyTrainerBars.tick(PokeAccess.const_at("TrainerSensor"))
end
