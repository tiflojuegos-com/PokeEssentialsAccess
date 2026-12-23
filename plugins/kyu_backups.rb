# Kyu's autosave system, the load menu its list of backups (selectAutosave) opens over; core reads the list, an empty
# slot included. Three of the four copies then hand the menu the list's rows, over panels that still paint its own: once
# the list is cancelled the menu takes back the rows of its panels, whose row core says again (LoadPanel.menu_runs).
module PokeAccess
  module KyuBackups
    # Gives the menu's window the rows of its panels.
    def self.back_to_menu(scene, args)
      rows = PokeAccess.ivar(scene, :@commands)
      args[0] = rows if rows.is_a?(Array) && !rows.empty?
    end
  end
end

PokeAccess::Hooks.before_hook("PokemonLoadScene", :pbChoose, :optional => true) do |scene, args|
  PokeAccess::KyuBackups.back_to_menu(scene, args)
end
# The newer spelling, which Awakening opens; its other one is a subclass, for which running twice changes nothing.
PokeAccess::Hooks.before_hook("PokemonLoad_Scene", :pbChoose, :optional => true) do |scene, args|
  PokeAccess::KyuBackups.back_to_menu(scene, args)
end
