# Load order of the Pokemon Perseida modules (no .rb), after core and the common it imports; Perseida is gen-6, on
# Essentials BES. :plugins names the third-party plugin readers it loads from plugins/ (see plugins/manifest.rb); its
# autosave paints a banner, which slide_banners reads, so kyu_autosave would say it twice, and its books, gifts and
# encounter list are other versions of those plugins, read here or by encounter_pages.
{
  :imports => %w[clara_common],
  :modules => %w[
    constants
    words
    speakers
    passability
    field_moves
    lens
    pause
    summary
    storage
    party
    pokedex_entry
    bag
    books
    mystery_gift
    quests
    crafting
    quest_markers
    battle_box
    battle_scene
    battle_info
    raid
    tutorials
    pokegear
    type_choice
    starter
    gacha
    notices
    pictures
    claw
    slot_machine
    ghost_gym
    naming
    map_names
    crossings
    title
    puzzles/libra_gym
    puzzles/cetus_gym
    puzzles/bard_temple
    puzzles/mensa_gym
    puzzles/furnex_gym
    puzzles/elemental_altar
    puzzles/mirror_ruins
    puzzles/desidia_castle
    puzzles/tower_ruins
    puzzles/regi_chambers
  ],
  :plugins => %w[advanced_pokedex_v16 battle_lives bes_region_map bezier_follower boon_side_stairs encounter_pages
                 fancy_badges fl_roulette incubator item_crafting kyu_backups logros magic_gachapon menu2_pausemenu
                 quest_marker quest_ui slide_banners speech_bubbles spin_tiles starter_selection text_log]
}
