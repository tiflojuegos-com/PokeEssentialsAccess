# The engine Reborn, Rejuvenation and Desolation share cuts a Pokemon's icon out of its species' sheet (pbPokemonIconBitmap),
# which holds the shiny one too: every shiny is told by its icon, whatever pbPokemonIconFile answers.
if PokeAccess::DataRV.engine?
  PokeAccess::Hooks.override("PokeAccess::Party", :shiny_icon?, :tag => "rv_common") { |_mod, _original, _args| true }
end
