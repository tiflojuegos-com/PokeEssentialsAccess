# Revival's NameBox (0426_Mostrar nombres NPCs.rb, Bezier's script as La Base de Sky ships it): an event's
# NameBox.load puts the speaker's name in a window of its own (@namebox), shown beside every message until
# NameBox.dispose; that name leads each message said.
PokeAccess::Game.define("revival") do
  message_speaker do
    box = PokeAccess.const_at("NameBox")
    win = box ? PokeAccess.ivar(box, :@namebox) : nil
    win.nil? || (win.disposed? rescue true) ? nil : (win.text rescue nil)
  end
end
