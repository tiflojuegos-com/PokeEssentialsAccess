# Load order for the Grueling Gold modules (no .rb), loaded after core. Grueling Gold is Essentials v20.1 on mkxp-z with
# Ruby 3.1; most of its screens are stock or third-party plugins, read by core and by plugins/ (declared under
# :plugins). Its egg move tutor, a renamed copy of the stock relearner, its mission reminder, the pages it changes in the
# summary and the Pokedex, the windows beside its menus and the messages it cuts are its own, and its New DexNav a copy
# edited to the game, so their readers are here, with its Rock Climb and the names of its events.
{
  :modules => %w[
    constants
    passability
    rock_climb
    naming
    summary
    pokedex_moves
    menu_panels
    item_results
    egg_relearner
    new_dexnav
    mission_log
    puzzles/violet_gym
    puzzles/ruins_of_alph
    puzzles/cianwood_gym
    puzzles/ice_floors
    puzzles/rocket_hideout
  ],
  :plugins => %w[berry_pots dbk_battle dbk_enhanced_ui encounter_list_ui enhanced_pokemon_ui essentials_deluxe
                 following_pokemon hm_catalogue item_find marin_side_stairs modular_title quest_ui randomizer_x]
}
