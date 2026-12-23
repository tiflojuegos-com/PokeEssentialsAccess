# Pokemon Consonancia profile, on La Base de Sky (Essentials v21.1 with its MUI and Deluxe Battle Kit plugins) and
# the core's v21 readers; its own screens are the other modules of this folder.

# Sky's base and the game's plugins paint RPG Maker XP's default letters in their hints ("[D] Cambiar modo (IV)"), as
# the game's mkxp.json binds them. Its Autosurf (Autosurf.rb) starts surfing on walking into water with the Pokérider
# Surf (POKERIDERSURF) in the bag, with no badge nor Pokemon asked. The summary's page with the move cursor
# (BetterSummary.rb) draws no types of the Pokemon's own. Its roulette keeps the plugin's own table.
PokeAccess::Game.define("consonancia") do
  # Its battle buttons are a picture (cursor_command.png): the bag's says "Bolsa", and the one that goes back to the first
  # Pokemon's order "Atrás".
  names(:command_names, :bt_cmd_bag => :rem_menu_bag, :pc_cancel => :bb_back)
  key_hints PokeAccess::KeyHints::RGSS_LETTERS
  field_move_item(:SURF, :POKERIDERSURF)
  override("PokeAccess::Summary", :detail_types) { |_mod, _original, _args| [] }
  override("PokeAccess::FLRouletteBridge", :table) { |mod, _original, _args| mod.stock_table }
end
