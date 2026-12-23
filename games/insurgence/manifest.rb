# Load order for the Pokemon Insurgence modules (no .rb), after core and the commons it imports: insurgence_common, for
# what it shares with Zeta and Omicron, and rocks_common, for its rooms of boulders. Insurgence is gen-6 Essentials on
# the RPG Maker XP player, which the launcher converts to mkxp-z (catalog "convert"); its plugins are FL's Set the
# Controls, the six-page summary it shares with Sevii, Carmaniac's speech bubbles and Alexandre's online trade.
{
  :imports => %w[insurgence_common rocks_common],
  :modules => %w[
    constants
    hm7
    soaring
    races
    battle_marks
    synergy
    water
    field_moves
    routes
    naming
    characters
    leftovers
    secret_base
    puzzles/steps
    puzzles/lasers
    puzzles/vipik_gym
    puzzles/sonata_gym
    puzzles/abyssal_base
    puzzles/deep_cavern
    puzzles/infernal_base
    puzzles/hekate_town
    puzzles/meloetta
    puzzles/satellite_corps
    puzzles/perfection_base
    puzzles/perfection_lab
    puzzles/holon_pyramid
    puzzles/selene_gym
    puzzles/infernal_dungeon
    puzzles/deep_mantle
    puzzles/alpha_temple
    puzzles/hieroglyph_wall
    puzzles/mysterious_spire
    puzzles/holon_mountain
    puzzles/ancient_tower
    puzzles/holon_lake
    puzzles/murk_forest
    puzzles/broadcast_tower
    puzzles/helios_sewers
    puzzles/holon_jungle
    puzzles/fiery_caverns
    puzzles/void_gauntlet
    puzzles/crystal_caves
    puzzles/slither_forest
    puzzles/league_pathway
    puzzles/relic_song
    puzzles/samsara_cave
    puzzles/safari_zone
    puzzles/turtwig
    puzzles/no_mans_land
    intro
    picture_cues
    legend_entrance
    trainer_warning
    certificate
    turbo
    bag
    mouse
    dexnav
    leaf_booklet
    sponsor
    tournament
    base_upgrades
    egg_generator
  ],
  :plugins => %w[fl_set_controls summary_six_pages speech_bubbles online_trade]
}
