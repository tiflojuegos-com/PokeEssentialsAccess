# Pokémon Hero Legacy's game-wide settings. Its field moves are the stock handlers but for Headbutt's odds
# (0244_Overworld_FieldMoves.rb). Its region map reads Ctrl, the mod's modifier, to turn its zoom on and off, which stops
# its mode and location keys meanwhile (pbMapScene, 001_RegionMap_Main.rb), so that ships on Tab. The quest page writes
# the month in the game's language (drawOtherInfo, 003_Quest_UI.rb).
PokeAccess::Game.define("herolegacy") do
  remap_extra(:hl_ctrl, 0x11, :hl_key_ctrl, :button => :CTRL)
  key_defaults(:hl_ctrl => "Tab")
  override("PokeAccess::QuestUI", :time_text) do |_mod, _original, args|
    t = args[0].time
    format("%s %02d %04d %02d:%02d", _INTL(t.strftime("%B")), t.day, t.year, t.hour, t.min)
  end
end
