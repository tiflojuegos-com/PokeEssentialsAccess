# Relict's pictures. Those no message tells: the ending's card, the tower that closes the introduction, the eclipse its
# story opens on and the lake trio's entrance on the first rest floor (ElvesIntro, a scene of images alone). And, while
# descriptions are said, what its illustrations and the scenes drawn around a message show.
module PokeAccess
  module RelictPictures
    # The story's illustrations, by the picture each event shows.
    SCENES = { "AusPan" => :rel_pic_bread, "AusBraid" => :rel_pic_braid, "AusQuemado" => :rel_pic_burnt }

    # The tower's top, where a fall draws no picture (gameoverPic).
    SUMMIT = 100

    # Says what a scene shows, queued ahead of its messages, while descriptions are said.
    def self.describe(key)
      PokeAccess.speak(PokeAccess::I18n.t(key), false) if PokeAccess::Verbosity.descriptions?
    end

    # The picture of a fall, drawn on every floor but the summit.
    def self.fallen
      describe(:rel_pic_fallen) unless $PokemonGlobal.dungeonFloor == SUMMIT
    end
  end
end

PokeAccess::Game.define("relict") do
  picture_texts("Fin" => "FIN", "Tawa" => :rel_pic_tower, "Eclipse" => :rel_pic_eclipse)
  on_picture do |name, _args|
    key = PokeAccess::RelictPictures::SCENES[name]
    PokeAccess::RelictPictures.describe(key) if key
  end
  before("ElvesIntro", :setup) { |_s, _a| PokeAccess.speak(PokeAccess::I18n.t(:rel_pic_trio), false) }
  kernel("gameoverPic", :before) { |_args, _r| PokeAccess::RelictPictures.fallen }
  before("Spriteset_Map", :changeBackgroundArceus) { |_s, _a| PokeAccess::RelictPictures.describe(:rel_pic_seal) }
  before("ArcyBye", :dialogue) { |_s, _a| PokeAccess::RelictPictures.describe(:rel_pic_farewell) }
end
