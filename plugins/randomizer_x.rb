# The checklist of modes of Luka's Randomizer X and of the Elite Battle: DX it comes from, whose Nuzlocke rules are chosen on
# another: a list the generic reader says, over a message window with what to choose, filled by hand and never shown as a
# message. Said once, queued ahead of the list, though each box ticked opens the list again.
module PokeAccess
  module RandomizerX
    # What the message window over the list asks, as the list opens.
    def self.asked(window)
      text = PokeAccess.clean((window.text rescue nil).to_s)
      PokeAccess.speak(text, false) if !text.empty? && PokeAccess::Cursor.changed?(window, :randomizer_asked, text)
    end
  end
end

PokeAccess::Hooks.wrap_singleton("Randomizer", :commandWindow, "randomizer_x", :before) do |args, _r|
  PokeAccess::RandomizerX.asked(args[2])
end
PokeAccess::Hooks.wrap_singleton("EliteBattle", :commandWindow, "randomizer_x_ebdx", :before) do |args, _r|
  PokeAccess::RandomizerX.asked(args[2])
end
