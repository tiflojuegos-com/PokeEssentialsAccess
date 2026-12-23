# Load order for the worldfrontier game modules (no .rb), loaded after core and the common it imports, royal_common, for
# the code it took from Pokemon Royal. :plugins names the third-party
# plugin readers (plugins/manifest.rb) this game loads; its [WF] and [ROYAL] plugins are its own, read here.
{
  :imports => %w[royal_common],
  :modules => %w[
    constants
    trainer_line
    passability
    naming
    pause_menu
    album
    player_cards
    island_map
    starter_team
    shops
    rental
    roulette
    pwt
    temple
    battle_history
    estadisticas
    battle_ui
    battle_intro
    opening_field
    summary
    achievements
    damage_cap
    hall_of_fame
    credits
    visual25d
  ],
  :plugins => %w[bag_screen_party bag_search_entry better_summary bw_key_items dbk_battle dbk_enhanced_ui dynamax
                 encounter_list_ui enhanced_pokemon_ui fl_pokegear_watch following_pokemon hall_of_fame_bw hatcher
                 improved_mementos item_find logros marin_side_stairs modular_title multi_save pokegear_themes
                 rotation_battle sky_bag slide_banners storage_utilities terastal_phenomenon tip_cards sky_base
                 sky_trainer_sensor sky_damage_numbers sky_animated_pokemon speed_up]
}
