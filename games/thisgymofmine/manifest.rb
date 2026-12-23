# Load order for the Pokemon This Gym of Mine modules (no .rb), after core: Essentials 18.1.dev (gen-6 era: PB* data,
# $Trainer, PokeBattle_Scene) with its stock scripts and no plugins, on the RPG Maker XP player the launcher converts.
# Running the gym, its challengers, rewards and reputation are map and common events, whose choices core reads.
{
  :modules => %w[
    battle
    naming
    passability
    puzzles/cavern_of_knowledge
    puzzles/lillith_home
    puzzles/miser_marsh
  ],
  :plugins => %w[]
}
