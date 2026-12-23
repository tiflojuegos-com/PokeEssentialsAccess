# Infinite Fusion's own marks on a fusion: the summary's first page names its head and body where others write
# the dex number, both halves shiny read as such (a second star), and a shiny the game did not roll naturally or the
# radar brought is told apart (its star drawn black, or blue). The battle boxes draw the same stars, and the player's
# also its types; the summary paints no trainer ID.
module PokeAccess
  module IFFusionMarks
    # The head and body names as the page writes them, or nil for a Pokemon that is not a fusion.
    def self.halves(pk)
      return nil unless (pk.isFusion? rescue false)
      head = (getPokemon(pk.species_data.get_head_species).name rescue nil)
      body = (getPokemon(pk.species_data.get_body_species).name rescue nil)
      return nil unless head && body
      "#{PokeAccess::I18n.t(:if_head, :n => head)} #{PokeAccess::I18n.t(:if_body, :n => body)}"
    end

    # The key of the word for the colour the star is drawn in (addShinyStarsToGraphicsArray): blue for the radar's, black
    # for a shiny not rolled naturally; nil for a plain one.
    def self.star_key(pk)
      return :if_shiny_radar if (pk.radarShiny? rescue false)
      (pk.debugShiny? rescue false) ? :if_shiny_unnatural : nil
    end

    # Whether a battler's box draws its types beside it: the player's own, with the game's option for them on.
    def self.typed_box?(b)
      (b.pbOwnedByPlayer? && $PokemonSystem.type_icons_player rescue false) ? true : false
    end
  end
end

PokeAccess::Game.define("infinitefusion_common") do
  override("PokeAccess::Party", :shiny_word) do |_mod, original, args|
    pk = args[0]
    both = (pk.headShiny? rescue false) && (pk.bodyShiny? rescue false)
    word = both ? PokeAccess::I18n.t(:if_shiny_both) : original.call
    colour = PokeAccess::IFFusionMarks.star_key(pk)
    colour ? PokeAccess::I18n.t(colour, :shiny => word) : word
  end

  override("PokeAccess::Battle", :drawn_marks) do |_mod, original, args|
    plain = PokeAccess::I18n.t(:pk_shiny)
    original.call.map { |word| word == plain ? PokeAccess::Party.shiny_word((args[0].pokemon rescue nil)) : word }
  end

  override("PokeAccess::Battle", :own_types) do |mod, _original, args|
    PokeAccess::IFFusionMarks.typed_box?(args[0]) ? mod.types_phrase(args[0]) : []
  end

  override("PokeAccess::Summary", :ot_id) { |_mod, _original, _args| nil }

  override("PokeAccess::SummaryGameData", :info_text) do |_mod, original, args|
    t = original.call
    h = PokeAccess::IFFusionMarks.halves(args[0])
    (t && h) ? "#{t.strip} #{h}" : t
  end
end
