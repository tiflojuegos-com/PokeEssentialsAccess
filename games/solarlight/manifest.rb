# Load order for the Pokemon Solar Light & Lunar Dark 1.0.1 modules (no .rb), after core and the common it imports,
# solar_common; it is Essentials v17.2 (gen-6). :plugins names the third-party plugin readers it loads from plugins/ (see
# plugins/manifest.rb).
{
  :imports => %w[solar_common],
  :modules => %w[
    constants
    naming
    pause_menu
    battle
    passability
    currents
    terrain
    jumps
    puzzles/waytide_gym
    puzzles/goldune_gym
    puzzles/highpoint_gym
    puzzles/subhail_gym
    puzzles/subhail_icecaps
    puzzles/temples
    puzzles/sario_gate
    puzzles/rustbolt_dancer
    puzzles/lake_bliss
    puzzles/victory_isle
    puzzles/tropic_flowers
    puzzles/big_nugget
    puzzles/gravestones
  ],
  :plugins => %w[easy_questing fancy_badges starter_selection easy_badge_case speech_bubbles
                 character_customization]
}
