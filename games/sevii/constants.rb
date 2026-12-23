# Pokémon HGSS: Sevii Islands: the profile's name and its game-wide settings.
PokeAccess::Game.define("sevii") do
  # Its Kernel.pbSurf (0199_Following Pokémon.rb) refuses while anyone walks along as a dependent event, unless the
  # following Pokemon's switch is on.
  surf_company(:dependents) { $game_switches[Following_Activated_Switch] }

  # Its trainer card counts 40 frames a second (0144_PScreen_TrainerCard.rb), whatever the speed-up makes of the rate.
  override("PokeAccess::Util", :playtime_seconds) { |_mod, _original, _args| PokeAccess::Util.frame_seconds(40) }

  # In the maps called Distortion World it asks neither the badge nor a Pokemon that knows Surf.
  override("PokeAccess::FieldMoves", :can?) do |_mod, original, args|
    args[0] == :SURF && $game_map.name == "Distortion World" ? true : original.call
  end

  # The card cyclePics shows before the title, its text only in the picture.
  picture_texts("intro1" => "Pokémon HGSS: Sevii Islands by PurpleZaffre. a Pokémon Fan Game")

  # Its speed-up runs while Shift is held (0194_Speed Up.rb), which is the mod's modifier: it goes on Alt.
  remap_extra(:sv_speed, 0x10, :sv_key_shift)
  key_defaults(:sv_speed => "Alt")
end
