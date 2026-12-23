# Nightmare's game-wide settings. Its Input is RPG Maker XP's own (0007_Input.rb), so a painted hint that names one of
# those letters is said with the key the player has now; that Input steps the game's speed in any scene (AUX1). Its
# events give every quest as one of the story, so the bold of the quest log tells none from the rest.
PokeAccess::Game.define("nightmare") do
  key_hints PokeAccess::KeyHints::RGSS_LETTERS
  PokeAccess::Turbo.follow_key
  override("PokeAccess::QuestUI", :story_mark?) { |_mod, _original, _args| false }
end
