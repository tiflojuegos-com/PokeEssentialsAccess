# Load order for what Eric Lostie's games share (no .rb), attributed to him until a dump shows another origin: the IV
# star beside each stat that pokemon_z, opalo and iberia draw in their summary, Iberia at thresholds of its own, the
# speed key their Input.update reads, the Spanish names of opalo's and iberia's types, the walls their gear climbs and the
# names of the gatehouses.
# Imported by the three, loaded before each game's own modules.
{
  :modules => %w[
    iv_stars
    turbo
    type_words
    climbing
    gatehouses
  ]
}
