# The people and things Ancient Platinum's map editor names wrongly, where the locator would say that name: two gym
# leaders copied from Maylene's event, Volkner as "Not volo", the Psst man and the punching tutor both "Ghost Item", the
# Veilstone store's elevator controls and walls, and the grunts and workers named for blocking the way. The two
# scientists left as "Test" (map 42, event 2; map 144, event 8) are not here: a second page with no condition, graphic
# or command always wins over theirs, so the player never meets them.
PokeAccess::Game.define("ancientplatinum") do
  name_event(:ap_ev_volkner, :map => 250, :event => 2, :sprite => "dp_gym_08", :editor => "Maylene")
  name_event(:ap_ev_byron, :map => 248, :event => 27, :sprite => "dp_gym_06", :editor => "Maylene")
  name_event(:ap_ev_volkner, :map => 285, :event => 2, :sprite => "dp_gym_08", :editor => "Not volo")
  name_event(:ap_ev_man, :map => 150, :event => 10, :sprite => "dp_man_08", :editor => "Ghost Item")
  name_event(:ap_ev_move_tutor, :map => 162, :event => 2, :sprite => "dp_man_08", :editor => "Ghost Item")
  name_event(:ap_ev_elevator_panel, :map => 244, :event => 2, :editor => "Controls")
  name_event(:ap_ev_elevator_wall, :map => 244, :event => 3..5, :sprite => "elevatorwall")
  name_event(:ap_ev_galactic_grunt, :map => 122, :event => 18, :sprite => "dp_galactic_grunt_m", :editor => "Block")
  name_event(:ap_ev_galactic_grunt, :map => 203, :event => 8, :sprite => "dp_galactic_grunt_m", :editor => "Block")
  name_event(:ap_ev_worker, :map => 170, :event => 12..15, :sprite => "dp_man_10", :editor => "Block")
  name_event(:ap_ev_worker, :map => 173, :event => 13..20, :sprite => "dp_man_10", :editor => "My dude")
end
