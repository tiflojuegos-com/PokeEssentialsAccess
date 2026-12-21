# Pokemon Beyond DX 4.7, on Essentials v17.2 (gen-6) with the Elite Battle System pasted in: the profile's name and its
# game-wide settings.
PokeAccess::Game.define("beyonddx") do
  # Its Speed Up (0224_Speed Up.rb) steps the game speed with V everywhere. Input::F5 (F, F5 or Tab,
  # 0177_PSystem_Controls.rb) opens the registered items on the map, registers an item in the bag, jumps to the box
  # name in the PC, opens the habitat list from the Pokedex list and skips the scenes an event marks. No mod key shares
  # them, so they stay where the game has them; the remap screen names them.
  remap_extra(:bdx_speed, :V, :bdx_key_v, :button => :V)
  remap_extra(:bdx_habitats, 0x46, :bdx_key_f, :button => :F5)
end
