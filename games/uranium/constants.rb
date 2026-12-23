# Uranium's own weather numbers: from 5 on they are not the stock ones in battle (0079_PBWeather), and its Nuclear
# places have a fallout of their own on the map (0102_PField_Weather).
PokeAccess::Game.define("uranium") do
  names(:weather_names, 5 => :w_shadow_sky, 6 => :w_strong_winds, 7 => :w_heavy_rain, 8 => :w_harsh_sun, 9 => :w_storm,
                        10 => :ura_w_fallout)
  names(:field_weather_names, 8 => :ura_w_fallout)
  early_minigames
end
