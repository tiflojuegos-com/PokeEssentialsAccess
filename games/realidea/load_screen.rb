# Realidea's load screen leaves the title of its Continue row empty (0144_PScreen_Load), the save's panel being the row,
# so the generic reader finds nothing to say there: the row is named by the mod as the cursor rests on it, queued on
# opening.
module PokeAccess
  module ReaLoad
    # Says the Continue row when the cursor reaches it; any other row is the generic reader's.
    def self.poll(scene)
      win = PokeAccess.sprite(scene, "cmdwindow")
      rows = PokeAccess.ivar(scene, :@commands)
      return unless win && rows.is_a?(Array) && win.active
      if rows[win.index] && rows[win.index].to_s.empty?
        PokeAccess::Cursor.announce(scene, :rea_continue, true, true, false) { PokeAccess::I18n.t(:msv_continue) }
      else
        PokeAccess::Cursor.store(scene, :rea_continue, false)
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("realidea") do
  after("PokemonLoadScene", :pbUpdate, :hook_container => true) { |scene, _r, _a| PokeAccess::ReaLoad.poll(scene) }
end
