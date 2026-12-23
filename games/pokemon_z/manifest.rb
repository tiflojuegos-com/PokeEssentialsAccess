# Load order for the pokemon_z modules (no .rb), loaded after core and the commons it imports, and the plugin readers
# it takes from plugins/.
{
  :imports => %w[lostie_common],
  :modules => %w[
    constants
    naming
    gogoat_walls
    puzzles/sanctuary
    puzzles/ship
    puzzles/gym3
    puzzles/palace
    puzzles/riddle_island
    puzzles/hidden_spa
    puzzles/kitchen
    puzzles/wandering_forest
    puzzles/refulgent_cave
    puzzles/chateau_lanto
    puzzles/fort_leviathan
    puzzles/dark_tower
    puzzles/romantis
    puzzles/ultimate_weapon
    puzzles/dark_tangle
    puzzles/fractal_bastion
    puzzles/talasia_cave
    puzzles/pokeball_factory
    puzzles/ancient_forge
    puzzles/old_library
    puzzles/gym1
    puzzles/gym2
    puzzles/gym6
    puzzles/le_chonk
    puzzles/desenlace_cave
    puzzles/yantra_library
    puzzles/western_catacombs
    puzzles/circus_nightmare
    puzzles/lighthouse
    puzzles/regi_rooms
    battle_bag
    battle_box
    pokedex
    picture_cues
    picture_titles
    region_map
    title
    ball_key
    damage_numbers
    animated_pokemon
    trainer_sensor
    passability
  ],
  :plugins => %w[incubator item_crafting logros summary_habilidades dp_pausemenu simple_encounter_list
                 bag_search_entry slide_banners luka_title fancy_badges]
}
