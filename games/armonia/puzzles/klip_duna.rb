# Pueblo Klip (map 99): the old woman of event 73 asks for a Pokémon like her Duna, whom she no longer remembers. With the assist, the
# one she takes is said after she asks, until it has been shown to her.
PokeAccess::Game.define("armonia") do
  mechanic(:state, 99) do
    auto
    on_reach 73, { :text => /vivimos juntas/ }, lambda { [:puzzle_answer, { :a => PokeAccess::Data.species_name(:HELIOPTILE).to_s }] },
             :assist => true
  end
end
