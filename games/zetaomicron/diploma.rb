module PokeAccess
  # Zeta's Pokegear diploma (Scene_Diploma, 0103_PokemonDiploma.rb, listed once switch 337 "all_dex" is on): a heading
  # window (@sprites["header"]) over the picture diploma.png, which neither game ships, left with the confirm or the
  # cancel key (update_command). The heading is said as painted on the scene's first update, queued behind the
  # Pokegear's row, then both keys while key hints are said.
  module ZetaDiploma
    # The heading as its window paints it, then the keys that leave while key hints are said; nil before it is painted.
    def self.line(scene)
      text = PokeAccess.clean((PokeAccess.sprite(scene, "header").text rescue nil).to_s)
      return nil if text.empty?
      return text unless PokeAccess::Verbosity.hints?
      keys = PokeAccess::I18n.t(:list_or, :rest => PokeAccess::KeyHints.key(:c, PokeAccess::I18n.t(:key_enter)),
                                          :last => PokeAccess::KeyHints.key(:b, PokeAccess::I18n.t(:key_escape)))
      PokeAccess.sentences([text, PokeAccess::I18n.t(:title_press, :key => keys)])
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  before("Scene_Diploma", :update, :optional => true) do |scene, _a|
    PokeAccess::Cursor.announce(scene, :zo_diploma, true, false) { PokeAccess::ZetaDiploma.line(scene) }
  end
end
