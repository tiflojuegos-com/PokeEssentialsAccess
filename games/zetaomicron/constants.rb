# Pokemon Zeta and Pokemon Omicron 1.5.5.2 profile: only what differs from core/foundation/config.rb. Both ship for the
# original RPG Maker XP player; this profile assumes them running under mkxp-z, where the mod can load.
PokeAccess::Game.define("zetaomicron") do
  # Its overworld weathers are RPG Maker's weather types with sandstorm at 4 and sun at 5, as pbPrepareBattle carries
  # them into battle (0084_PokemonField.rb); it has no PBFieldWeather, whose 4 and 5 the core reads.
  names(:field_weather_names, 4 => :w_sandstorm, 5 => :w_sun)

  # Its Conditional Branch reads a scripted switch as stored (0020_Interpreter.rb command_111); its pages run it
  # (Game_Event#switchIsOn?).
  raw_branch_switches

  early_minigames

  # O is the mod's configuration key; the map asks whether to remove the player's followers on the game's Input::O
  # (0021_Scene_Map.rb), which reads the key its Controls screen binds to "Remove Follower", O by default
  # (0138_RebindControls.rb). Whatever the game reads on the raw O moves to Alt+O; a binding moved off O stays the game's.
  remap_extra(:zo_follower, 0x4F, :zo_key_o, :control => "Remove Follower")
  key_defaults(:zo_follower => "Alt+O")
end
