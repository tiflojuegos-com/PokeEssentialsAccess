# Del in a name or a free text goes through a method of its own (revDelete, 0045_TextEntry), which takes the character under
# the cursor: said as any other deletion.
PokeAccess::Game.define("xenoverse") do
  around("Window_TextEntry_Keyboard", :revDelete) { |w, nxt, _a| PokeAccess::TextEntry.deleting(w) { nxt.call } }
end
