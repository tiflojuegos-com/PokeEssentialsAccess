# Bladestar's Decompression Lab (map 505). The four security screens (events 1, 3, 4 and 11, and 31 to 36 between them) play six recordings,
# left and right to change and Enter to look closer; with variable 294 at 20, only the fifth or the sixth one, looked
# at, moves Flora's story on (294 to 21). From the first, left once reaches the sixth.
PokeAccess::Game.define("rejuvenation") do
  screens = [1, 3, 4, 11, 31, 32, 33, 34, 35, 36]
  mechanic(:state, 505, :part => :cameras) do
    auto
    name screens, :rjd_bl_screens, :grouped => true
    on_reach screens, { :text => 1 }, lambda { $game_variables[294].to_i == 20 ? :rjd_bl_cameras_hint : nil },
             :assist => true
    hint :rjd_bl_cameras_hint
    active { $game_variables[294].to_i == 20 }
    solved { $game_variables[294].to_i >= 21 }
  end
end
