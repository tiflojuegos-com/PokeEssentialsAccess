# Pokemon Insurgence 1.2.7 profile: only what differs from core/foundation/config.rb. Insurgence ships for the original
# RPG Maker XP player; this profile assumes it running under mkxp-z, where the mod can load.
PokeAccess::Game.define("insurgence") do
  # Its battle weathers (050_PBWeather.rb): New Moon takes 5, which moves harsh sun, heavy rain and strong winds to
  # 6, 7 and 9; the core's table has them at 5, 6 and 7.
  names(:weather_names, 5 => :ins_w_new_moon, 6 => :w_harsh_sun, 7 => :w_heavy_rain, 9 => :w_strong_winds)

  # Its overworld weathers are RPG Maker's weather types with sandstorm at 4 and sun at 5, as pbPrepareBattle
  # carries them into battle (086_PokemonField.rb); it has no PBFieldWeather, whose 4 and 5 the core reads.
  names(:field_weather_names, 4 => :w_sandstorm, 5 => :w_sun)

  # Its Conditional Branch reads a scripted switch as stored (020_Interpreter.rb command_111); its pages run it.
  raw_branch_switches

  early_minigames

  # Its trainer card counts 40 frames a second (113_PokemonTrainerCard.rb), whatever the speed-up makes of the rate.
  override("PokeAccess::Util", :playtime_seconds) { |_mod, _original, _args| PokeAccess::Util.frame_seconds(40) }

  # M and T are the mod's coordinates and info keys; by default its Input moves Speed-Up (Input::I, 167_Turbo) to M and
  # the fourth registered item (Input::T, 021_Scene_Map) to T.
  remap_extra(:ins_speed, 0x4D, :ins_key_m, :button => :I, :control => "Speed-Up")
  remap_extra(:ins_item4, 0x54, :ins_key_t, :button => :T, :control => "Registered #4")
  key_defaults(:ins_speed => "Alt+M", :ins_item4 => "Alt+T")
  # Its engine also starts by sight the events named "Angry(n)", "Nervous(n)", "Sleepy(n)" and "Romantic(n)"
  # (Game_Player#pbTriggeredTrainerEvents), trainers too.
  sight_names(/^(?:Trainer|Angry|Nervous|Sleepy|Romantic)\((\d+)\)$/)
  trainer_names(/\A(?:Angry|Nervous|Sleepy|Romantic)\(\d+\)\z/)
end
