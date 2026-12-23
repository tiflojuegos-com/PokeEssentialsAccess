# The picture Keishou shows with no words: Darkrai's eye (The_Eye), as a nap turns into The Nightmare and as its last scene
# begins. Said by an observer, so the map is not taken for a picture menu meanwhile.
PokeAccess::PictureCues.register do |name, _args|
  PokeAccess.speak(PokeAccess::I18n.t(:ks_pic_eye), false) if name == "The_Eye"
end
