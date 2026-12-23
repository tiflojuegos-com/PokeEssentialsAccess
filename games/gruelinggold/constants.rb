# Grueling Gold's keys, read in its Speed Up's Input.update: its L button (Input::AUX1, Q on mkxp-z) steps the speed in
# any scene; on the map its R button (AUX2, W) opens the QOL menu, its Y (JUMPDOWN, S) searches for the species
# registered in the DexNav and the V key (triggerex?(:V)) asks to save, which in the bag sorts the pocket. Its texts
# name the keys by RPG Maker's letters.
PokeAccess::Game.define("gruelinggold") do
  key_hints PokeAccess::KeyHints::RGSS_LETTERS
  button_labels :l => :ap_btn_l, :r => :ap_btn_r, :y => :gg_btn_dexnav
  remap_extra(:gg_save, :V, :gg_key_v)
  PokeAccess::Turbo.follow_key
end
