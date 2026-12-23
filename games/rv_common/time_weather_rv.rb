module PokeAccess
  # The Time & Weather app of the engine Reborn, Rejuvenation and Desolation share (Scene_TimeWeather): the time, the
  # date, the place and when the weather changes are painted, the weather now and next only as pictures. It opens
  # saying all of it, says it again when a rest or a chosen weather paints it anew (Rejuvenation; the other two build the
  # app again), and the frame the arrows move says the part it lands on.
  module TimeWeatherRV
    # What pbTimeText last painted on the scene, in reading order: time, date, place, then the weather row (the
    # change time, which Rejuvenation paints after a "current weather" label).
    def self.rows(scene)
      PokeAccess.ivar(scene, :@access_tw_rows) || []
    end

    # Keeps what pbTimeText painted; the first paint of a scene says the screen behind its title, and one that changes
    # it says it again, queued.
    def self.painted(scene, pairs)
      rows = PokeAccess::PaintCapture.laid_out(pairs).map { |t| PokeAccess.clean(t) }.reject { |t| t.empty? }
      scene.instance_variable_set(:@access_tw_rows, rows)
      was = PokeAccess.ivar(scene, :@access_tw_said)
      now = summary(scene)
      return if now == was
      scene.instance_variable_set(:@access_tw_said, now)
      return PokeAccess.speak(now, false) if was
      PokeAccess.speak(PokeAccess.sentences([(PokeAccess.sprite(scene, "header").text rescue nil), now]), true)
    end

    # The screen under its title: the time, the date, the place and both weathers.
    def self.summary(scene)
      PokeAccess.sentences(rows(scene)[0, 3].push(part(scene, 2), part(scene, 3)))
    end

    # The app's names for its weather pictures, which no text gives, as the mod's words for the same weathers on the map.
    WEATHERS = { "Clear" => :ow_clear, "Rain" => :w_rain, "Thunderstorm" => :w_storm, "Storm" => :w_storm,
                 "Snow" => :w_snow, "Sandstorm" => :w_sandstorm, "HarshSun" => :w_sun, "Sunny" => :w_sun,
                 "Windy" => :w_wind, "HeavyRain" => :w_heavy_rain, "Blizzard" => :w_blizzard, "Unknown" => :dex_unknown }

    # The weather a picture shows, in words; the app's own name where the mod has none.
    def self.weather(name)
      key = WEATHERS[name.to_s]
      key ? PokeAccess::I18n.t(key) : name.to_s
    end

    # The part the selection frame is on: 1 the time, 2 the weather now, 3 the next one and when it comes.
    def self.part(scene, sel)
      case sel
      when 1 then rows(scene)[0]
      when 2 then PokeAccess::I18n.t(:rv_tw_now, :w => weather(PokeAccess.ivar(scene, :@weatherType)))
      when 3
        at = (rows(scene)[3..-1] || []).map { |r| r[/\d{1,2}:\d{2}/] }.compact.last
        PokeAccess::I18n.t(:rv_tw_next, :at => at.to_s, :w => weather(PokeAccess.ivar(scene, :@nextWeatherType)))
      end
    end

    WEEKDAYS = [:wday_0, :wday_1, :wday_2, :wday_3, :wday_4, :wday_5, :wday_6]

    # The game's clock as the app shows it, the time and the day of the week, from pbGetTimeNow (Unreal Time when it
    # runs, which is not the computer's clock); nil without one.
    def self.clock
      t = (pbGetTimeNow rescue nil)
      return nil unless t.respond_to?(:hour) && t.respond_to?(:wday)
      [format("%02d:%02d", t.hour, t.min), PokeAccess::I18n.t(WEEKDAYS[t.wday])].join(", ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Hooks the paint of the app and its frame.
    def self.bind
      PokeAccess::Hooks.on_paint("Scene_TimeWeather", :pbTimeText, :optional => true) do |scene, pairs, _a|
        PokeAccess::TimeWeatherRV.painted(scene, pairs)
      end
      PokeAccess::Hooks.after_hook("Scene_TimeWeather", :update, :hook_container => true, :optional => true) do |scene, _r, _a|
        sel = PokeAccess.ivar(scene, :@selection)
        if sel.is_a?(Integer) && sel > 0
          PokeAccess::Cursor.announce(scene, :rv_tw_frame, sel) { PokeAccess::TimeWeatherRV.part(scene, sel) }
        end
      end
    end
  end
end

PokeAccess::TimeWeatherRV.bind if PokeAccess::DataRV.engine?

# The field key says the game's own clock, which the engine runs apart from the computer's.
PokeAccess::Hooks.override(PokeAccess::Battle, :clock_text, :tag => "rv_common") do |_mod, original, _args|
  PokeAccess::DataRV.engine? ? PokeAccess::TimeWeatherRV.clock : original.call
end
