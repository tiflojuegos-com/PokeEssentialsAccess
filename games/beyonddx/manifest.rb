# Load order for the Pokemon Beyond DX 4.7 modules (no .rb), after core and the common it imports, rocks_common, for its
# rooms of boulders. It is Essentials v17.2 (gen-6) with the Elite Battle System in its Next Generation style, on the RPG
# Maker XP player that the launcher converts to mkxp-z (catalog "convert"); compat.rb is not a module: mkxp.json's
# preloadScript runs it before the game's scripts. :plugins names the third-party plugin readers it loads from plugins/
# (see plugins/manifest.rb); its BW Phenomena is an older release than plugins/boons_phenomena.rb reads, and phenomena.rb
# reads it.
{
  :imports => %w[rocks_common],
  :modules => %w[
    constants
    passability
    pause_menu
    battle_menus
    battle_bag
    ghost_battle
    phenomena
    habitats
    screens
    pictures
    naming
    puzzles/rocks
    puzzles/alpha_centre_gym
    puzzles/naban_gym
    puzzles/starburg_gym
    puzzles/jiwe_gym
    puzzles/motobonde_gym
    puzzles/lei_gym
    puzzles/al_aqrab_gym
    puzzles/first_of_may_gym
    puzzles/victory_road
    puzzles/as_saah_ruins
    puzzles/dian_rocket_base
    puzzles/sealed_chamber
    puzzles/primordial_ruins
    puzzles/eternal_tombs
    puzzles/mkubwa_mountain
    puzzles/impact_site
    puzzles/frostbound_cave
    puzzles/lak_tunnels
    puzzles/lamdalt_rocket_base
    puzzles/resort_saturni
  ],
  :plugins => %w[ebs_scene ebs_ui mm3_achievements pwt]
}
