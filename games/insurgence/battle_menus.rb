# The graphical fight menu's auxiliary list can move independently of the button cursor. The battle reader
# already reads the move the game will use, so claim only the list that belongs to the graphical fight display.
PokeAccess::Hooks.before_hook("PokeBattle_Scene", :pbFightMenu, :optional => true) do |scene, _args|
  display = PokeAccess.sprite(scene, "fightwindow")
  if PokeAccess.ivar(display, :@buttons)
    PokeAccess.dedicate(PokeAccess::Battle.command_window(display))
  end
end
