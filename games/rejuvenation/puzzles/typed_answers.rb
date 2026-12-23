# The passwords and names the game has typed in whose page takes more than one text, so the core gives no answer: Vitus'
# safe (map 136, event 135, with or without the space), the name Aelita gives in the Den (285, event 54), Eizen's three
# questions at River's End (433, event 10), what Cyrela asks to destroy (581, event 120), the last bow of the theatre (633,
# event 143), what Melia means (622, events 18, 20 and 31) and who deals with Vitus at Deux Finalis (639, event 64), which
# asks again until it gets a name it takes, Crescent's among them for who is close to them (variable 396, switch 1134).
PokeAccess::Game.define("rejuvenation") do
  dealers = lambda do
    names = %w[MARIANETTE MELIA ERIN]
    names.push("CRESCENT") if $game_variables[396].to_i >= 10 && $game_switches[1134]
    names.push("NARCISSA", "GEARA") if $game_switches[1783]
    names.push("ME").join(", ")
  end
  mechanic(:state, 136, :part => :safe) { auto; entry_answer 135, "11011101" }
  mechanic(:state, 285, :part => :name) { auto; entry_answer 54, "NIM" }
  mechanic(:state, 433, :part => :eizen) { auto; entry_answer 10, "AKORA SHORE", "SUMMER", "EAST" }
  mechanic(:state, 581, :part => :cyrela) { auto; entry_answer 120, "VITUS" }
  mechanic(:state, 622, :part => :melia) { auto; entry_answer [18, 20, 31], "M2" }
  mechanic(:state, 633, :part => :stand) { auto; entry_answer 143, "SWAN SONG" }
  mechanic(:state, 639, :part => :vitus) do
    auto
    entry_answer 64, dealers
  end
end
