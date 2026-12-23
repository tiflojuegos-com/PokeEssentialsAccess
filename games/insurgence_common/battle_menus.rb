# The graphical battle menus of Insurgence, Zeta and Omicron leave their text list taking the arrows (no ignore_input,
# unlike any other game of that era), and the fight menu's strays from the move the game would use. So each list goes to
# the battle reader: the move as the fight display sets it, the command once each frame settles, its opening once and
# queued, as the menu may set its cursor twice or, after the Bag, not at all.
module PokeAccess
  module InsurgenceBattleMenus
    # Runs the command menu with its graphical display's list left to the battle reader, which hears the settled choice
    # each frame (poll); a text-only display is left as it is.
    def self.with_menu(scene)
      display = PokeAccess.sprite(scene, "commandwindow")
      window = PokeAccess::Battle.command_window(display)
      return yield unless window && PokeAccess.ivar(display, :@buttons)
      previous = @menu
      begin
        @menu = display
        @opening = true
        PokeAccess.dedicate(window)
        PokeAccess::Cursor.reset(display, :ins_command)
        yield
      ensure
        @menu = previous
        @opening = false
      end
    end

    # Reads the command the open menu has settled on this frame, the moves its list took without index= included: on
    # its first frame queued, with core's opening mark spent, and interrupting after.
    def self.poll
      display = @menu
      return unless display
      window = PokeAccess::Battle.command_window(display)
      return unless window && window.visible && window.active
      index = display.index
      return unless index.is_a?(Integer) && index >= 0
      opening = @opening
      if opening
        @opening = false
        PokeAccess::Battle.cmd_opening_consume
        PokeAccess::Info.set_info(:battle_foe, nil)
      end
      PokeAccess::Battle.read_command(display, index, !opening)
    end

    # Reads a command of the open menu once per change and never before its first frame settles: a row the poll and a
    # corrective index= both reach is said only once.
    def self.read(display, index)
      return yield unless @menu && @menu.equal?(display)
      return if @opening || PokeAccess::Cursor.current(display, :ins_command) == index
      sequence = PokeAccess.spoken_seq
      result = yield
      PokeAccess::Cursor.store(display, :ins_command, index) if PokeAccess.spoken_seq != sequence
      result
    end
  end
end

PokeAccess::Game.define("insurgence_common") do
  before("PokeBattle_Scene", :pbFightMenu, :optional => true) do |scene, _args|
    display = PokeAccess.sprite(scene, "fightwindow")
    PokeAccess.dedicate(PokeAccess::Battle.command_window(display)) if PokeAccess.ivar(display, :@buttons)
  end
  around("PokeBattle_Scene", :pbCommandMenuEx, :optional => true) do |scene, original, _args|
    PokeAccess::InsurgenceBattleMenus.with_menu(scene) { original.call }
  end
  override("PokeAccess::Battle", :read_command) do |_reader, original, args|
    PokeAccess::InsurgenceBattleMenus.read(args[0], args[1]) { original.call }
  end
  poll_each_frame { PokeAccess::InsurgenceBattleMenus.poll }
end
