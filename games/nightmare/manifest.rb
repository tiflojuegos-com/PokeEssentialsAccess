# Load order for the Pokemon Nightmare modules (no .rb), loaded after core. Nightmare is Essentials v20.1 on mkxp-z 2.3.1
# with Ruby 3.1, the engine Keishou runs on; its screens are stock or public plugins, read by core and by plugins/
# (declared under :plugins). Its own are the pictures its events show, the ferry's two crossings and the gyms' puzzles.
{
  :modules => %w[
    constants
    passability
    naming
    pictures
    crossings
    puzzles/vendum_gym
    puzzles/chartus_gym
    puzzles/merco_gym
    puzzles/nivium_gym
    puzzles/volaris_gym
    puzzles/ferrum_gym
    puzzles/victoria_gym
    puzzles/magearna_parts
    puzzles/ice_floors
    puzzles/pineco_trees
    puzzles/evil_base
  ],
  :plugins => %w[advanced_pokedex bag_screen_party cable_car encounter_list_ui enhanced_ui_v1 essentials_deluxe
                 following_pokemon quest_ui voltseon_pausemenu]
}
