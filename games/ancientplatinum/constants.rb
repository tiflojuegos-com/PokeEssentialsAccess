# Ancient Platinum's keys, read in Delta Speed Up's Input.update (_Main_Script.rb): its L button (Input::AUX1, Q on
# mkxp-z) steps the speed, its R button (AUX2, W) opens the QOL menu on the map, and the V key (triggerex?(:V)) asks to
# save there. None is a mod key, so they stay where the game has them; the remap screen names them and moves the V.
PokeAccess::Game.define("ancientplatinum") do
  button_labels :l => :ap_btn_l, :r => :ap_btn_r
  remap_extra(:ap_save, :V, :ap_key_v)

  # The HM Catalogue reader declares a Surf that asks nothing of who walks along, as Grueling Gold's pbSurf is; this
  # one refuses while a follower walks along (has_follower?). :dependents puts back the stock check, which v21 makes
  # through can_ride_vehicle_with_follower?, the same test, since the game has no dependent events.
  surf_company(:dependents)
end
