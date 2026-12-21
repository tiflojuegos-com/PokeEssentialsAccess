# Load order for the Pokemon Zeta and Pokemon Omicron modules (no .rb), after core. Both are gen-6 Essentials on the
# RPG Maker XP player, which the launcher converts to mkxp-z (catalog "convert"); their plugins are FL's Set the
# Controls and the six-page summary.
{
  :modules => %w[
    constants
    field_moves
    pause_menu
    bag
    challenges
    shops
    trade
    diploma
    naming
    autorun
    skadar
    puzzles/superior_gym
    puzzles/onega_gym
    puzzles/agassiz_gym
    puzzles/treader_gym
    puzzles/blackfist_gym
    puzzles/caspian_gym
    puzzles/delta_temple
    puzzles/sephirot
    puzzles/gold_cuff_temple
    puzzles/victory_road
    puzzles/polaris_gym
    puzzles/timelocked_temple
    puzzles/tesseract
  ],
  :plugins => %w[fl_set_controls summary_six_pages]
}
