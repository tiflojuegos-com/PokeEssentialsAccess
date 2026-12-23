# Africanvs profile (gen-6 Essentials / mkxp-z) on the core defaults; its quests and achievements are read by the
# easy_questing and logros plugin readers its manifest declares. Its Input keeps RPG Maker XP's default letters, as in the
# achievements' "Presiona A".
PokeAccess::Game.define("africanus") do
  key_hints PokeAccess::KeyHints::RGSS_LETTERS

  # The Safari Zone's battle button for the rock, a picture, says "Roca" where the menu is given "Piedra".
  names(:command_names, "Piedra" => :bt_cmd_rock)

  # Its Kernel.pbSurf (0191_Hm items.rb) asks nothing of who walks along.
  surf_company(:anyone)
end
