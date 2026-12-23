# Cubi Maximus (map 135), once Regirock is called (variable 750 at 12): seven carved slabs, one where the crystal stood,
# light up as they are stepped on and go out at the next step; with the seven lit (variable 216), Regirock's hall opens
# (750 to 13). Until then event 30 is the crystal.
PokeAccess::Game.define("rejuvenation") do
  slabs = [30, 31, 32, 33, 34, 35, 36]
  face = lambda do |ev|
    next nil if ev.id == slabs[0] && $game_variables[750].to_i < 12
    $game_self_switches[[135, ev.id, "A"]] ? :rjv_slab_lit : :rjv_slab
  end
  mechanic(:state, 135) do
    auto
    active { $game_variables[750].to_i == 12 }
    name slabs, face
    count :rjv_slabs_lit, :value => lambda { $game_variables[216].to_i }, :of => slabs.length, :reset => ""
    hint :rjv_slabs_hint
  end
end
