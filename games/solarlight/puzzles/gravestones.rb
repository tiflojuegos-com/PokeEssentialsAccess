# Goopool Swamp's three gravestones (map 133, events 40 to 42): choosing one brings the Pokemon buried there and shuts the
# other two. Nothing on them says which it is, so only the assist does.
PokeAccess::Game.define("solarlight") do
  buried = { 40 => :SCROW, 41 => :GASLIT, 42 => :DOZAND }
  mechanic(:state, 133) do
    buried.each do |id, species|
      name id, lambda { |_ev|
        key = PokeAccess::Puzzles.assist? ? PokeAccess::Locator.species_key(species) : nil
        stone = PokeAccess::I18n.t(:solar_gravestone)
        key ? "#{stone}, #{PokeAccess::Data.species_name(key)}" : stone
      }
    end
  end
end
