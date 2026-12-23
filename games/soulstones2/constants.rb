# Soulstones 2's game-wide settings.
PokeAccess::Game.define("soulstones2") do
  # Its edited Speed Up 2.0 steps the game's speed inside Input.update on any screen, up with AUX1 and down with AUX2.
  PokeAccess::Turbo.follow_key

  # Its trainer card counts the frames played (Trainer_Card.rb), and not $stats.play_time.
  override("PokeAccess::Util", :playtime_seconds) do |_mod, _original, _args|
    PokeAccess::Util.frame_seconds(Graphics.frame_rate)
  end
end
