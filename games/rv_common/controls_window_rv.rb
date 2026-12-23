# The Controls row of the engine Reborn, Rejuvenation and Desolation share opens mkxp-z's own window
# (System.show_settings), which no screen reader reads: said as it opens, with where the keys are changed instead.
if PokeAccess::DataRV.engine?
  PokeAccess::Hooks.wrap_singleton("System", :show_settings, "rv_controls", :before) do |_args, _r|
    PokeAccess.speak(PokeAccess::I18n.t(:controls_window), true)
  end
end
