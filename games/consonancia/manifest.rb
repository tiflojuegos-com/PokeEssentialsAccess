# Load order for the Pokemon Consonancia modules (no .rb), loaded after core. Consonancia is Essentials v21.1 on La
# Base de Sky (mkxp-z, Ruby 3.1), in Spanish: its stock screens are core's, Sky's base's and the third-party plugins
# are read by plugins/ (declared under :plugins), and what the game wrote or edited is read here.
{
  :modules => %w[
    constants
    battle_box
    naming
    field_moves
    passability
    difficulty_mode
    splashes
    ev_redirector
    pc
    puzzles/ways
    puzzles/karulina_tower
    puzzles/power_plant
    puzzles/elektra_gym
    puzzles/rifo_gym
    puzzles/cinaj_gym
    puzzles/praula_fortress
    puzzles/bruna_ruins
    puzzles/religia_cathedral
    puzzles/crysolita_mine
    puzzles/folieca_jungle
    puzzles/rokkenjima
    puzzles/alik_palace
  ],
  :plugins => %w[bag_screen_party bag_search_entry battle_type_icons berry_pots better_summary bloc_unown book_scene
                 buscasalvaje bw_gender_selector challenge_rules dbk_battle dbk_enhanced_ui dynamax encounter_list_ui
                 enhanced_pokemon_ui fancy_badges fl_pokegear_watch fl_roulette_bridge following_pokemon hatcher
                 item_find logros magic_gachapon modular_menu modular_title multi_save pokegear_themes shiny_eggs
                 sky_animated_pokemon sky_bag sky_base sky_trainer_sensor speed_up storage_utilities sv_summary_screen
                 switch_map terastal_phenomenon tip_cards]
}
