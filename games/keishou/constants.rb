# Keishou's game-wide settings. Its Input is RPG Maker XP's own (0007_Input.rb), and its signs name those letters ("the D
# key", "press Q"). Its Better Speed Up steps the game's speed with Q on any screen.
PokeAccess::Game.define("keishou") do
  key_hints PokeAccess::KeyHints::RGSS_LETTERS
  PokeAccess::Turbo.follow_key
end
