# Iberia's PC panel (0109_PScreen_Storage, pbUpdateOverlay) draws its stats page's IV stars under the sprite, and for an
# egg, besides its name, the shiny star, the types, those stars and the marks too: all said among the full details.
module PokeAccess
  module IberiaStorage
    # An egg's details as its panel draws them, as [text, level] pairs.
    # param variants how many states a mark has in the PC scene's picture
    def self.egg_details(pk, variants)
      party = PokeAccess::Party
      out = []
      out.push([party.shiny_word(pk), :full]) if party.shiny?(pk)
      types = PokeAccess::Data.pokemon_types(pk)
      out.push([PokeAccess::I18n.t(:pc_types, :t => types.join(" ")), :full]) unless types.empty?
      out.push([PokeAccess::IVStars.text(pk), :full])
      marks = PokeAccess::Marking.shown(pk, variants)
      out.push([PokeAccess::I18n.t(:mk_list, :list => marks.join(", ")), :full]) unless marks.empty?
      out
    end

    # A stored Pokemon's line: the core's, with an egg's drawn details after its word.
    def self.line(pk, variants, core_line)
      return core_line unless PokeAccess::Summary.egg?(pk)
      PokeAccess::Verbosity.line(:pc_slot, [[core_line, :brief]].concat(egg_details(pk, variants)))
    end
  end
end

PokeAccess::Game.define("iberia") do
  override("PokeAccess::Party", :pc_details) do |_mod, original, args|
    original.call.push([PokeAccess::IVStars.text(args[0]), :full])
  end
  override("PokeAccess::Party", :pc_line) do |_mod, original, args|
    PokeAccess::IberiaStorage.line(args[0], args[2], original.call)
  end
end
