# Pokemon Consonancia profile, on La Base de Sky (Essentials v21.1 with its MUI and Deluxe Battle Kit plugins) and
# the core's v21 readers; its own screens are the other modules of this folder.

# Sky's base and the game's plugins paint RPG Maker XP's default letters in their hints ("[D] Cambiar modo (IV)"), as
# the game's mkxp.json binds them. Its Autosurf (Autosurf.rb) starts surfing on walking into water with the Pokérider
# Surf (POKERIDERSURF) in the bag, with no badge nor Pokemon asked.
PokeAccess::Game.define("consonancia") do
  key_hints PokeAccess::KeyHints::RGSS_LETTERS
  field_move_item(:SURF, :POKERIDERSURF)
end
