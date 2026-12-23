# World Frontier's achievements (002_Logros_WF) paint, at the right of the name, how far the focused one has come.
PokeAccess::Game.define("worldfrontier") do
  override("PokeAccess::LogrosIndexed", :note) do |_mod, _original, args|
    row = (::Logros.logros[args[0].index] rescue nil)
    shown = row && (::WF_Logros::DEBUG_MOSTRAR_PROGRESO rescue false)
    text = shown ? (::WF_Logros.progreso_texto(row[0]) rescue nil).to_s : ""
    text.empty? ? nil : text
  end
end
