# The notice that slides in as an achievement moves on (Achievement_UI.onChangeProgress, 0195_Achivements), in the middle of
# play: its title over how far it has come, that it is new or that it is complete. Said queued as it is painted; one the game
# keeps back, hidden or waiting for the notice in sight to leave, paints nothing and is said once it shows.
PokeAccess::Hooks.wrap_singleton("Achievement_UI", :onChangeProgress, "xenoverse_achievement_notice", :around) do |_args, call_next|
  ret = nil
  rows = PokeAccess::PaintCapture.shadow_sample { ret = call_next.call }
  PokeAccess.speak(PokeAccess.sentences(rows.map { |row| PokeAccess.clean(row) }), false)
  ret
end
