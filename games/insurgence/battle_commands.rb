module PokeAccess
  module InsurgenceBattleCommands
    # The graphical command display can accept a direction directly on its text window, or correct that window
    # back to the original button in the same frame. Only the settled selection should reach the reader.
    def self.with_menu(scene)
      display = PokeAccess.sprite(scene, "commandwindow")
      window = PokeAccess::Battle.command_window(display)
      return yield unless window && PokeAccess.ivar(display, :@buttons)

      previous = @menu
      dedicated = PokeAccess.ivar(window, :@access_dedicated)
      begin
        @menu = [display, window]
        PokeAccess.dedicate(window)
        PokeAccess::Cursor.reset(display, :ins_command)
        yield
      ensure
        @menu = previous
        PokeAccess::Menus.mark_read(window) unless dedicated
        window.instance_variable_set(:@access_dedicated, dedicated)
      end
    end

    # Input pulses observe the preceding frame's completed choice, including changes made without index=.
    def self.poll
      return unless @menu
      display, window = @menu
      return unless window.visible && window.active
      index = display.index
      PokeAccess::Battle.read_command(display, index, true) if index.is_a?(Integer) && index >= 0
    end

    # The core index= reader still owns the opening. The pulse and corrective index= can then see the same row.
    def self.read(display, index)
      return yield unless @menu && @menu[0].equal?(display)
      return if PokeAccess::Cursor.current(display, :ins_command) == index
      sequence = PokeAccess.spoken_seq
      result = yield
      PokeAccess::Cursor.store(display, :ins_command, index) if PokeAccess.spoken_seq != sequence
      result
    end
  end
end

PokeAccess::Game.define("insurgence") do
  around("PokeBattle_Scene", :pbCommandMenu, :optional => true) do |scene, original, _args|
    PokeAccess::InsurgenceBattleCommands.with_menu(scene) { original.call }
  end
  override("PokeAccess::Battle", :read_command) do |_reader, original, args|
    PokeAccess::InsurgenceBattleCommands.read(args[0], args[1]) { original.call }
  end
  poll_each_frame { PokeAccess::InsurgenceBattleCommands.poll }
end
