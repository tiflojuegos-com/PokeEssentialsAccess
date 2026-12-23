# Anil's copy of the Cable Club (plugins/cable_club.rb reads it) adds the key that leaves at once to the preview's
# countdown: said only while hints are, any other bracketed note kept. Its list of the Pokemon a lent team may bring opens
# again on its first row with each box ticked, so the row that changed is said ahead of the question.
module PokeAccess
  module AnilCableClub
    # A row with its box, ticked or not.
    BOX = /\A\[ *X? *\]/

    # The row of the list asked before that this one shows with its box changed, or nil; the first one is left out, as the
    # list opening reads it.
    def self.ticked(scene, rows)
      old = PokeAccess.ivar(scene, :@access_anil_rows)
      scene.instance_variable_set(:@access_anil_rows, rows)
      return nil unless old.is_a?(Array) && rows.is_a?(Array) && old.length == rows.length
      i = (1...rows.length).find { |n| rows[n].to_s =~ BOX && old[n].to_s =~ BOX && rows[n] != old[n] }
      i ? rows[i] : nil
    end
  end
end

PokeAccess::Game.define("anil") do
  override("PokeAccess::CableClub", :timer_text) do |_mod, _original, args|
    t = args[0].to_s
    PokeAccess::Verbosity.hints? ? t : t.sub(/\s*\(([^)]*)\)\s*\z/) { |m| $1 =~ PokeAccess::KeyHints::HINT ? "" : m }
  end
  override("PokeAccess::CableClub", :asked) do |_mod, original, args|
    row = PokeAccess::AnilCableClub.ticked(args[0], args[2])
    PokeAccess.speak_clean(PokeAccess::Menus.checkbox_row(row), true) if row
    original.call
  end
end
