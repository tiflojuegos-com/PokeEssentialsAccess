# Pokemon Royal profile, on La Base de Sky (modern Essentials with the DBK, LBDS and MUI plugins) and the core's v21
# readers; its Deluxe Battle Kit is read by the dbk plugin readers its manifest declares, and the code World Frontier
# took from it by royal_common.
PokeAccess::Game.define("royal") do
  # Its battle button that goes back to the first Pokemon's order, a picture (cursor_command.png), says "Atrás".
  names(:command_names, :pc_cancel => :bb_back)
end

# Arcky's Region Map ships Quick Fly (a list of the visited places by name), so the mod's own fly jump is off here.
PokeAccess::TownMap.jump_enabled = false

# Royal's controls picture (bg_controles), as royal_controls transcribes it.
PokeAccess::RoyalControls.key = :royal_controls
