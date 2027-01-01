# The eggs other files donated (HeroLegacy::Import): the list to pick one from draws the egg under the cursor as the
# Pokemon inside, whose species, sex and colours it shows, so that is said with it.
module PokeAccess
  module HeroLegacyEggs
    # An egg of the list with what its panel shows of the Pokemon inside.
    def self.line(egg)
      species = PokeAccess::Data.species_name(egg.species).to_s
      inside = [species + PokeAccess::Party.sign_phrase(egg, species)]
      inside.push(PokeAccess::Party.shiny_word(egg)) if PokeAccess::Party.shiny?(egg)
      PokeAccess::I18n.t(:hl_egg_of, :name => inside.join(", "))
    end

    # Whether the party screen is that list.
    def self.preview?
      $game_temp.respond_to?(:hero_legacy_egg_preview) && $game_temp.hero_legacy_egg_preview ? true : false
    end
  end
end

PokeAccess::Game.define("herolegacy") do
  override("PokeAccess::UIV21", :party_member) do |_mod, original, args|
    egg = args[0] && (args[0].egg? rescue false)
    egg && PokeAccess::HeroLegacyEggs.preview? ? PokeAccess::HeroLegacyEggs.line(args[0]) : original.call
  end
end
