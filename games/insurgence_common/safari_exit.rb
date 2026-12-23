# The ways out of the Safari Zones of Insurgence, Zeta and Omicron: their events ask to leave and end the visit by a call
# of the pause menu's (endSafariGame), which takes the player back to where they came in.
PokeAccess::Game.define("insurgence_common") do
  transfer_script(/\bendSafariGame\b/) { |_m| (pbSafariState.instance_variable_get(:@start) || [])[0] }
end
