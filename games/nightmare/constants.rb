# Nightmare's game-wide settings. Its Input is RPG Maker XP's own (0007_Input.rb), so a painted hint that names one of
# those letters is said with the key the player has now.
PokeAccess::Game.define("nightmare") do
  key_hints PokeAccess::KeyHints::RGSS_LETTERS
end
