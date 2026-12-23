# Pokemon Anil's constants, on a modern Essentials base (GameData, Battle::Scene, Ruby 3.1) with core's key defaults.
# Anil's hints name RPG Maker XP's default letter keys ("[S] Volar", "Pulsa [D]"), and Alt, the remappable turbo.
PokeAccess::Game.define("anil") do
  key_hints PokeAccess::KeyHints::RGSS_LETTERS.dup.merge!("Alt" => :alt)

  # Its battle button that goes back to the first Pokemon's order, a picture (cursor_command.png), says "Atrás".
  names(:command_names, :pc_cancel => :bb_back)

  # Its pbSurf is its copy of Advanced Items - Field Moves', which asks nothing of who walks along: the stock
  # can_ride_vehicle_with_follower? check it replaces is gone.
  surf_company(:anyone)

  # Its summary and its relearner paint a move's power by display_power, the modified figure; its display_damage is
  # the plain one.
  painted_move_power(:display_power)
end
