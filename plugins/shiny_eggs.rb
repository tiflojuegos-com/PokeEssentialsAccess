# Shiny Egg Icons (Goose's addon; consonancia): a shiny egg's party and box icons, the PC preview and the summary
# picture are tinted blue, the only place a sighted player tells it apart; said beside the egg wherever core names one,
# while the addon's tint is in (its alias on the icon sprite).
PokeAccess::Hooks.override(PokeAccess::Summary, :egg_marks, :tag => "shiny_eggs") do |_mod, original, args|
  tinted = defined?(::PokemonIconSprite) && ::PokemonIconSprite.method_defined?(:shinyegg_pokemon_eq)
  tinted && (args[0].shiny? rescue false) ? [PokeAccess::I18n.t(:pk_shiny)] : original.call
end
