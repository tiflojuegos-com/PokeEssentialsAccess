# Load order for the Pokemon Ancient Platinum modules (no .rb), loaded after core. Ancient Platinum is Essentials v21.1
# with the dev UI redesign backported (UI::BaseScreen, read by core's v22 readers) on mkxp-z with Ruby 3.1, by the
# author of Grueling Gold. Its own screens and its edited copies of New DexNav and the badge case are read here, with its
# stairs within a map and its puzzles; its stock and third-party ones by core and by plugins/ (declared under :plugins).
{
  :modules => %w[
    constants
    field
    stairs
    events
    summary_ivs
    pokedex_moves
    new_dexnav
    badge_case
    puzzles/old_chateau
    puzzles/veilstone_gym
    puzzles/pastoria_gym
    puzzles/pokemon_mansion
    puzzles/galactic_hq
    puzzles/canalave_gym
    puzzles/snowpoint_gym
    puzzles/distortion_world
  ],
  :plugins => %w[dbk_battle dbk_enhanced_ui diegowt_starter_selection encounter_list_ui hm_catalogue speed_up]
}
