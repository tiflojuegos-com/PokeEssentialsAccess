# Wild Bergmite that battle whoever examines them, drawn as one more patch of snow (tile 412) on Route 3 (map 23), String
# Forest's snowy path (map 26) and the Pulsar volcano's cold floor (map 122): a sighted player cannot tell them apart, so
# they are listed with the puzzle assist alone.
PokeAccess::Game.define("xenoverse") do
  [[23, [6, 8]], [26, [8, 9, 10]], [122, [10]]].each do |map, ids|
    mechanic(:state, map, :part => :bergmite) do
      auto
      hide ids, :when => lambda { |_ev| !PokeAccess::Puzzles.assist? }
      name ids, lambda { |_ev| PokeAccess::Data.species_name(:BERGMITE) }, :assist => true
    end
  end
end
