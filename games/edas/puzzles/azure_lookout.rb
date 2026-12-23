# Edas' Cima Azur (map 41): the four touch tiles of the cliff edge (events 1, 2, 3 and 6) show a picture of the fields of
# Pueblo Dominus and turn switch 82 on, which the policeman of the fields in map 22 takes as the report he asked for. They have
# no graphic, so they are named for the lists, as one. Later in the story a page of two of them draws someone standing there,
# who goes by a name of their own.
PokeAccess::Game.define("edas") do
  bare = lambda { |ev| ev.character_name.to_s.empty? && PokeAccess::Locator.has_commands?(ev) }
  mechanic(:state, 41) do
    auto
    name [1, 2, 3, 6], lambda { |ev| bare.call(ev) ? :edas_lookout : nil }, :grouped => true, :when => bare
  end
end
