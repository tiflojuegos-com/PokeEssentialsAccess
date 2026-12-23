# Opalo's event pictures that paint text with no message beside them: the clue notes that give the digits of the
# treasure chest's code in the Ruinas Secretas (pista1-3), the new game's controls (map 156), the intro's titles and news
# (maps 159 and 160), the credits (Map361, and the ending's cred1-8 and fin), and the treasure map Romualdo draws in
# Ciudad Cencellada (map 132), with the place it shows told by the puzzle assist; and the drawing the professor shows of a
# game to come, which no line describes.
module PokeAccess
  module OpaloPictures
    # Clue note => the two digits it paints.
    CLUES = { "pista1" => "2 6", "pista2" => "0 2", "pista3" => "2 1" }

    # Picture => its painted text, transcribed from the game's images (Opalo ships in Spanish only).
    PAINTED = {
      "helpbg" => "Controles: X: Interactuar, Menú. C: Interactuar, Correr. Z: Atrás. Alt: Acelerar el juego.",
      "pres1" => "EricLostie",
      "pres2" => "Presenta...",
      "titulo" => "Pokémon Ópalo",
      "noti1" => "Breaking News",
      "7anos" => "7 años después...",
      "creditos1" => "Creado por EricLostie",
      "creditos2" => "Pokemon Essentials: Maruno, Pira, Flameguru, Poccil. RPGMaker XP: Enterbrain",
      "creditos3" => "Pokemon es una licencia propiedad de The Pokemon Company, GameFreak, Nintendo",
      "cred1" => "Arte: Mr. Almagrís, Rinkuu, Dewy, ChekaArt, Therusan",
      "cred2" => "Sprites: Don Flowers, Gamid, Scept",
      "cred3" => "Música: Asier Orozco, Dan_trvlr",
      "cred4" => "Scripts: Skyflier, Alberto, Clara, Pira",
      "cred5" => "Agradecimientos: HarveySpecter, Mosh, Izquierdinho, JorgeMar, Team Cháchara, antonio_rona88, " \
                 "xdiegoxv2",
      "cred6" => "Creado por EricLostie",
      "cred7" => "¡Muchas gracias por jugar!",
      "cred8" => "Para Mimi",
      "fin" => "Fin"
    }

    # Says a clue note's digits or what the treasure map shows, or queues a painted text, as two credits share the screen
    # and the rest go by on timed waits.
    def self.on_picture(name)
      if CLUES[name]
        PokeAccess.speak(PokeAccess::I18n.t(:op_clue, :digits => CLUES[name]), true)
      elsif name == "mapaRomualdo"
        PokeAccess.speak(treasure_map, true)
      elsif name == "secreto"
        PokeAccess.speak(PokeAccess::I18n.t(:op_pic_secret), false)
      elsif PAINTED[name]
        PokeAccess.speak(PAINTED[name], false)
      end
    end

    # The drawing of Romualdo's treasure map; with the puzzle assist, the place it marks.
    def self.treasure_map
      lines = [PokeAccess::I18n.t(:op_romualdo_map)]
      lines.push(PokeAccess::I18n.t(:op_romualdo_place)) if PokeAccess::Puzzles.assist?
      PokeAccess.sentences(lines)
    end
  end
end

PokeAccess::Game.define("opalo") do
  on_picture { |name, _args| PokeAccess::OpaloPictures.on_picture(name) }
end
