# Pokedex Evolution Page, a page more in the Pokedex of a caught species (Modular UI Scenes): its family's icons, a row a
# stage, each with how the one before becomes it written below; said species by species with what is under each.
module PokeAccess
  module PokedexEvolutionPage
    # How far below its icon a species' two lines are written.
    BELOW = 64

    # The page as the family's species in order, or nil when it has no family at hand.
    # param rows what the page painted, as [text, source, x, y]
    def self.text(scene, rows)
      stages = PokeAccess.ivar(scene, :@evolutions)
      return nil unless stages.is_a?(Array)
      index = -1
      lines = []
      stages.each do |stage|
        stage.each do |entry|
          index += 1
          icon = PokeAccess.sprite(scene, "evoicon#{index}")
          lines.push(species_line(entry[0], icon, rows)) if icon
        end
      end
      PokeAccess.sentences(lines)
    end

    # A species with the lines painted under its icon.
    def self.species_line(species, icon, rows)
      how = rows.select { |r| r[2] == icon.x && r[3].to_i > icon.y && r[3].to_i <= icon.y + BELOW }
      name = PokeAccess::Data.species_name(species)
      how.empty? ? name : "#{name}, #{how.map { |r| PokeAccess.clean(r[0]) }.join(' ')}"
    end
  end
end

if defined?(PokeAccess::PokedexInfoV21)
  PokeAccess::Hooks.override(PokeAccess::PokedexInfoV21, :page_text, :tag => "pokedex_evolution_page") do |mod, original, args|
    page = mod.page_id(args[0], args[1])
    page == :page_evolution ? PokeAccess::PokedexEvolutionPage.text(args[0], mod.painted_pairs || []) : original.call
  end
end
