# Lin's Weather System: the region map draws in a corner the weather of the place under the cursor as an icon
# (pbGetWeatherDetails), said with the square's marks by the name the plugin gives the weather of that icon.
module PokeAccess
  module WeatherSystem
    # The words for the icon drawn for a square, or nil where none is.
    def self.words(scene, x, y)
      icon = File.basename(scene.send(:pbGetWeatherDetails, x, y).to_s)
      weather, _file = ::WeatherConfig::WEATHER_IMAGE.find { |_w, file| file == icon }
      name = weather && ::WeatherConfig::WEATHER_NAMES[weather]
      name ? PokeAccess::I18n.t(:lws_map_weather, :name => PokeAccess.clean(name.to_s)) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Hooks.override(PokeAccess::RegionMap, :square_marks, :tag => "weather_system") do |_mod, original, args|
  [PokeAccess::WeatherSystem.words(*args)].compact.concat(original.call)
end
