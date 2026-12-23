# Soulstones 1's game-wide settings.
PokeAccess::Game.define("soulstones1") do
  # Its trainer card counts 40 frames a second (0158_PScreen_TrainerCard.rb), whatever the speed-up makes of the rate.
  override("PokeAccess::Util", :playtime_seconds) { |_mod, _original, _args| PokeAccess::Util.frame_seconds(40) }
end
