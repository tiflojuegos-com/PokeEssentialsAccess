# Volaris Town Gym (map 107): four yes or no questions on machines with no graphic, two events each, that answer only
# faced from below, each with a gate drawn by the map's tiles. The wrong answer turns a switch on (183, 184, 185, 186)
# and brings a trainer, and the gate opens after that battle too; with the assist, the answer is the option that turns
# none on.
PokeAccess::Game.define("nightmare") do
  mechanic(:state, 107) do
    auto
    obstacle({ :named => /\AGate\z/ }, :label => :nmr_pz_volaris_gate)
    right_choice [3, 4], :avoids => { :switch => 183 }
    right_choice [16, 23], :avoids => { :switch => 184 }
    right_choice [12, 20], :avoids => { :switch => 185 }
    right_choice [15, 21], :avoids => { :switch => 186 }
  end
end
