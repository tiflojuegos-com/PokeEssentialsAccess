# Load order for the Pokemon Zeta and Pokemon Omicron modules (no .rb), after core and the common they import,
# insurgence_common, for what they share with Insurgence. Both are gen-6 Essentials on the RPG Maker XP player, which the
# launcher converts to mkxp-z (catalog "convert"); their plugins are FL's Set the Controls, the six-page summary,
# Carmaniac's speech bubbles and Alexandre's online trade.
{
  :imports => %w[insurgence_common],
  :modules => %w[
    constants
    field_moves
    passability
    bag
    shops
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
  :plugins => %w[fl_set_controls summary_six_pages speech_bubbles online_trade]
}
