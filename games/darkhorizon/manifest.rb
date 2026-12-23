# Load order for the Pokemon Dark Horizon modules (no .rb), loaded after core. Dark Horizon is Essentials v21.1 on
# mkxp-z with Ruby 3.1. Its own screens (new game, TV, CP move shop, Trainer Abilities, the Bike and Submarine
# Gallops, Phantom Path), what its pictures alone say (Shadow Pokemon, the world map, the tutorial cards), its events'
# names and the copies it edited of Instant Messages, Sea Gallop, the BW Pokedex, the quest journal and DiegoWT's Starter
# Selection are read here; the third-party plugins it ships unedited, and its edits of the BW Gender Selector and the
# Type Match-up UI, which paint what other games' copies do, are read by plugins/ (under :plugins).
{
  :modules => %w[
    constants
    passability
    naming
    world_map
    shadow
    tip_images
    field_moves
    load
    new_game
    pokedex
    quests
    gallops
    cp_moves
    instant_messages
    trainer_abilities
    starter_selection
    phantom_path
    puzzles/ways
    puzzles/visit
    puzzles/obscura_lab
    puzzles/shadow_lab
    puzzles/shadow_factory
    puzzles/shadow_hq
    puzzles/mirage_mansion
    puzzles/faraway_island
    puzzles/lab_floor
    puzzles/nucleus_laser
    puzzles/gateon_port
  ],
  :plugins => %w[bag_screen_party bw_gender_selector bw_key_items bw_summary ebdx ev_allocator fl_diploma
                 following_pokemon hidden_power_type marin_side_stairs modular_title quest_ui randomizer_x tip_cards
                 type_match voltseon_pausemenu wardrobe speed_up]
}
