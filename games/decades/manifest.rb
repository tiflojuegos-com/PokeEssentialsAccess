# Load order for the Pokémon Decades modules (no .rb), loaded after core. Decades is Essentials v21.1 on mkxp-z with Ruby
# 3.1; its screens are stock or public plugins, read by core and by plugins/ (declared under :plugins).
{
  :modules => %w[
    constants
    words
    splashes
    passability
    naming
    summary
    battle_box
    battle_unsaid
    trade
    items
    encounters
  ],
  :plugins => %w[arcky_region_map bag_screen_party battle_type_icons dbk_battle dbk_enhanced_ui dynamax
                 encounter_list_ui enhanced_pokemon_ui eot_skipper ev_allocator event_indicators field_skills
                 fl_character_selection_v1 fl_set_controls_v2 following_pokemon hidden_power_type improved_mementos
                 modular_pokemon_selection modular_title multi_save pokedex_evolution_page quest_ui slide_banners
                 storage_utilities tamas_dexnav terastal_phenomenon tip_cards type_match voltseon_pausemenu speed_up]
}
