module PokeAccess
  # Rejuvenation's info box (pbInfoBox): a list of the game's lines over the map until the action or back key, its
  # clues, the moves of a battle fought in real time and its pause among them. Said whole as it opens, interrupting,
  # and kept for the info key until it closes; the editors' own list windows (pbListWindow) are left alone.
  module RejuvInfoBox
    # Runs the block with the list window pbInfoBox opens marked as its own, and forgets its line for the info key
    # once the box closes.
    def self.opening
      @open = true
      yield
    ensure
      @open = false
      PokeAccess::Info.clear_text
    end

    # Says the lines of the list window win pbInfoBox opens, its blank and ruled ("----") ones left out, and marks its
    # first row as said, so the generic menu reader says a row only as the arrows move to it.
    def self.shown(cmds, win)
      return unless @open
      PokeAccess::Menus.mark_read(win) if win
      lines = (cmds || []).map { |c| PokeAccess.clean(c.to_s) }.reject { |c| c.empty? || c =~ /\A-+\z/ }
      return if lines.empty?
      text = PokeAccess.sentences(lines)
      PokeAccess::Info.set_info(:text, text)
      PokeAccess.speak(text, true)
    end
  end
end

PokeAccess::Hooks.wrap_global("pbInfoBox", "rj_info_box", :around) do |_args, nxt|
  PokeAccess::RejuvInfoBox.opening { nxt.call }
end
PokeAccess::Hooks.wrap_global("pbListWindow", "rj_info_box_list", :after) do |args, win|
  PokeAccess::RejuvInfoBox.shown(args[0], win)
end
