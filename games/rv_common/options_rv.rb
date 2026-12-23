# The options of the engine Reborn, Rejuvenation and Desolation share write nothing but the focused row's help in their
# text box, so its first text is already help (OptionHelp.read).
if PokeAccess::DataRV.engine?
  PokeAccess::Hooks.before_hook("PokemonOptionScene", :pbStartScene, :optional => true) do |scene, _args|
    scene.instance_variable_set(:@access_help_ok, true)
  end
end
