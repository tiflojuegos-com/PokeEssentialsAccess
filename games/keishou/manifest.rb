# Load order for the Keishou modules (no .rb), loaded after core. Keishou is Essentials v20.1 on mkxp-z with Ruby 3.1; most
# of its screens are stock or public plugins, read by core and by plugins/ (declared under :plugins). Its tournament record,
# its donuts and the timed or chased challenges of its temples and of Sakyu Valley are its own, and its Advanced Items and
# Event Indicators older copies with a Rock Climb, breakable ice and quest marks of their own.
{
  :modules => %w[
    constants
    passability
    terrain
    rock_climb
    ice
    summary
    pause_menu
    naming
    crafting
    donuts
    aki_record
    quest_marks
    pictures
    minigames
    puzzles/suna_beach
    puzzles/monkeys
    puzzles/noyanagi
    puzzles/shimo_mountain
    puzzles/kiri_forest
    puzzles/coastal_cave
    puzzles/push_plan
    puzzles/kazan_mountain
    puzzles/ruin_plans
    puzzles/temple_plans
    puzzles/sakyu_valley
    puzzles/road_of_ascension
    puzzles/yama_passage
    puzzles/haiiro_chamber
    puzzles/cavern_of_creation
    puzzles/hidden_seals
    puzzles/cavern_of_order
    puzzles/keisatsu_castle
    puzzles/nightmare
    puzzles/water_escort
    puzzles/bonding_dreams
    puzzles/temple_challenges
    puzzles/terastal_caves
  ],
  :plugins => %w[bag_screen_party berry_pots charm_case dynamax encounter_list_ui enhanced_ui_v1 essentials_deluxe
                 fl_tilt_labyrinth following_pokemon hacking_minigame item_crafting item_find multi_save
                 multiple_protagonists punch_bag_v12 quest_ui randomizer_x storage_utilities terastal_phenomenon
                 voe_aggressive voltseon_pausemenu weather_system zud_max_lair zud_raid_battle zud_raid_database
                 zud_raid_dens]
}
