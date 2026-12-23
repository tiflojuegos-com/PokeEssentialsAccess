module PokeAccess
  # Automatic running in the engine Reborn, Rejuvenation and Desolation share: on the map (Scene_Map#update) letting go
  # of A turns it on and off, R in Desolation, and nothing on screen says so; the new state is said there, and kept in
  # silence elsewhere, as the Options menu reads its own row.
  module AutorunRV
    @state = nil

    # One pulse: says a change of $Settings.autorunning (0 on, 1 off) made on the map.
    def self.tick
      now = ($Settings.autorunning rescue nil)
      was = @state
      @state = now
      return if was.nil? || now.nil? || now == was || !PokeAccess::Turbo.free_map? || ($game_temp.in_menu rescue false)
      PokeAccess.speak(PokeAccess::I18n.t(now == 0 ? :rv_autorun_on : :rv_autorun_off), true)
    end
  end
end

PokeAccess::Frame.each_pulse { PokeAccess::AutorunRV.tick } if PokeAccess::DataRV.engine?
