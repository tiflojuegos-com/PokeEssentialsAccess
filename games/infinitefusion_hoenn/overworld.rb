# Hoenn's visible wild Pokemon (053 OverworldPokemon): events copied from the "OW_normal" template or named
# "OverworldPokemon", drawn with a follower sprite of the species they show (a Ditto or Zorua disguised as another of
# the route's), and the "Legendary(SPECIES)" events of the roaming legendaries.
module PokeAccess
  module IF2Overworld
    # The follower sprite the event draws: Followers/[Fusions/][Shiny/]<SPECIES>, with a _fly, _notice or _swim
    # pose suffix; a fusion's is its body's silhouette, filled black, or only outlined when shiny.
    SPRITE = /\AFollowers\/(Fusions\/)?(Shiny\/)?(.+?)(?:_(?:fly|notice|swim))?\z/
    LEGENDARY = /\ALegendary\(([^)]+)\)/

    # One of these events as its sprite shows it (sheet_name); nil for any other event.
    def self.wild_name(ev)
      return legendary(ev) unless defined?(::OverworldPokemonEvent) && ev.is_a?(::OverworldPokemonEvent)
      sheet_name(ev.character_name) || undrawn(ev)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A follower sprite in words: "Wild <species>" for the species drawn (a disguise's included), a fusion as its body's
    # silhouette, and the shiny mark its folder shows; nil for another sheet.
    def self.sheet_name(sheet)
      m = SPRITE.match(sheet.to_s)
      return nil unless m
      w = PokeAccess::I18n.t(m[1] ? :if2_ow_fusion : :loc_wild, :name => species_name(m[3]))
      m[2] ? "#{w}, #{PokeAccess::I18n.t(:pk_shiny)}" : w
    end

    # An event whose sprite is not a follower's: its own species, unless it is disguised.
    def self.undrawn(ev)
      return nil if PokeAccess.ivar(ev, :@disguised) || ev.species.nil?
      PokeAccess::I18n.t(:loc_wild, :name => species_name(ev.species))
    end

    # A roaming legendary, "Wild <species>" from its "Legendary(SPECIES)" event name, read as the game reads it.
    def self.legendary(ev)
      m = LEGENDARY.match(ev.name.to_s)
      m ? PokeAccess::I18n.t(:loc_wild, :name => species_name(m[1])) : nil
    end

    def self.species_name(sym)
      (PokeAccess::Data.species_name(sym.to_s.to_sym) rescue nil) || sym.to_s
    end
  end
end

PokeAccess::Game.define("infinitefusion_hoenn") do
  event_name { |ev| PokeAccess::IF2Overworld.wild_name(ev) }
end
