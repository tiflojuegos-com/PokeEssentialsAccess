# Load order for the Pokemon SL & LD - Anime Chronicles modules (no .rb), loaded after core and the common it imports,
# solar_common. Essentials v21.1 on mkxp-z (Ruby 3.1), scripts packed in Game.rgssad. Its screens are stock or public
# plugins read by core and by plugins/; its own are the episode title cards, two lasting battle effects, Dullfern
# Forest's spider webs, who each event is (naming) and eight minigames, read as puzzles.
{
  :imports => %w[solar_common],
  :modules => %w[
    passability
    field
    naming
    episodes
    battle_field
    puzzles/mossy_town
    puzzles/serpentine_garden
    puzzles/serpentine_gym
    puzzles/dullfern_forest
    puzzles/blackleaf_woods
    puzzles/crestlight_police
    puzzles/crestlight_gym
    puzzles/route3_contest
    puzzles/serpentine_city
    puzzles/crestlight_fire
  ],
  :plugins => %w[berry_pots dbk_battle diegowt_starter_selection fancy_badges fl_daycare_checker fl_game_over
                 following_pokemon multi_save multiple_protagonists pwt quest_ui roei_badge_case voltseon_pausemenu
                 speech_bubbles speed_up]
}
