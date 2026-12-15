# Load order of the Pokemon Platinum Dawn modules (no .rb), after core and the common it imports, fireash_common, for
# what it shares with Fire Ash; Platinum Dawn is Essentials v19.1, so core/v21 covers its vanilla screens. Plugins by
# hand: Multiple save (v.19).
{
  :imports => %w[fireash_common],
  :modules => %w[
    passability
    field_moves
    fishing_speed
    summary_ivs
    badges
    events
  ],
  :plugins => %w[multi_save_v19]
}
