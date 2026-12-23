module PokeAccess
  # Insurgence's pictures with no words: the quick save's (V, Scene_Map#update), a floppy disk with a green tick shown
  # for 30 frames on a success; the intro's three looks to choose among as "Left", "Middle" and "Right", told apart by
  # hair and skin; and the Gengar that comes for the player there, first its eyes and grin alone. Said by an observer, so
  # the map is not taken for a picture menu meanwhile.
  module InsurgencePictures
    # Picture => [i18n key, whether it interrupts]; the looks are said with the last of the three.
    TEXTS = { "save" => [:ins_quick_saved, true], "Picture_BoyDarker" => [:ins_looks, false],
              "Picture_GirlDarker" => [:ins_looks, false], "z_0" => [:ins_gengar_eyes, false],
              "z_1" => [:ins_gengar, false] }

    def self.shown(name)
      key, interrupt = TEXTS[name]
      PokeAccess.speak(PokeAccess::I18n.t(key), interrupt) if key
    end
  end
end

# The looks come after the player has answered boy or girl, so the core's portrait reader has nothing to add.
PokeAccess::Game.define("insurgence") do
  on_picture { |name, _args| PokeAccess::InsurgencePictures.shown(name) }
  override("PokeAccess::Appearance", :on_picture) { |_m, _original, _a| nil }
end
