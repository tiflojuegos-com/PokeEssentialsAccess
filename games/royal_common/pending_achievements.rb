# Royal's and World Frontier's achievements all begin at LOGRO_OCULTO, whose name, text and grey icon both paint as any
# pending one's (LogroIcon): said as pending.
PokeAccess::Game.define("royal_common") do
  override("PokeAccess::LogrosIndexed", :locked_shown?) { |_mod, _original, _args| false }
end
