# Pokemon Desolation 6.0.13: only what differs from core/foundation/config.rb.
PokeAccess::Game.define("desolation") do
  # Its overworld weathers keep the numbers events give them (pbPrepareBattle in Field.rb): 4 sandstorm, 5 sun,
  # 6 winds, 7 heavy rain, 8 blizzard, which the core's gen-6 table reads otherwise.
  names(:field_weather_names, 4 => :w_sandstorm, 5 => :w_sun, 6 => :w_wind, 7 => :w_heavy_rain, 8 => :w_blizzard)

  # M is the mod's coordinates key and, beside Alt, one of the game's two speed keys (System.rb): Alt keeps the speed.
  remap_extra(:des_speed_m, :M, :des_key_m)
  key_defaults(:des_speed_m => "None")

  # Its battle boxes paint a battler's own sex under Illusion too (Battle_Scene.rb, refresh).
  override("PokeAccess::BattleShownRV", :sexed) { |_mod, _original, args| args[0] }

  # Its trainer card counts the frames played, 40 a second (TrainerCard.rb), and not the real time the other two games
  # of its engine do.
  override("PokeAccess::Util", :playtime_seconds) { |_mod, _original, _args| PokeAccess::Util.frame_seconds(40) }

  # Ctrl opens the notes of its Voltorb Flip (MinigameVoltorbFlip.rb), as in the core.
  override("PokeAccess::VoltorbFlipRV", :ctrl?) { |_mod, _original, _args| true }
end
