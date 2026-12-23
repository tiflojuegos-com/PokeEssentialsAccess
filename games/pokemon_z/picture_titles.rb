# Pokemon Z's pictures that paint text and that no message beside them says: the opening's story, the act and dungeon
# cards, a leader's name and then their title before the battle, the two tutorials, the ending's cards and credits. Each is
# transcribed from that build's own PNG (es 2.18, en 2.13, fr 2.12); an en build with no entry paints the Spanish one. Most
# go by on timed waits, so each is queued after what is being said, and none is a picture_text, whose picture on screen
# would hold the locator as a menu does, but the splash before the title, which the title screen asks for by name. Three
# pictures with no words are told in the player's language: the bar of the Batalla de Kalos, the portraits to pick a look
# from and the map that marks the three legendaries.
module PokeAccess
  module ZPictureTitles
    TEXTS = {
      "presIntro" => { :es => "Eric Lostie" },
      "introTexto0" => { :es => "Kalos", :fr => "Kalos" },
      "introTexto1" => { :es => "Hace 300 años...", :en => "300 years ago...", :fr => "Il y a 3000 ans" },
      "introText1" => {
        :es => "Hace mucho tiempo, el mundo Pokémon estuvo a punto de ser destruido por una guerra atroz.",
        :en => "A long time ago, the Pokémon world was on the brink of destruction due to a fierce war.",
        :fr => "Il y a fort longtemps, le monde frôla la catastrophe. Une horrible guerre menaça d'en effacer toute forme de vie."
      },
      "introText2" => {
        :es => "El rey de aquellos días, Áster Zéphir, construyó un artefacto capaz de devolver la vida",
        :en => "The king back then, Aster Zéphyr, built a machine that was capable of bringing back life",
        :fr => "Le roi de l'époque construisit alors une machine capable de ramener la vie :"
      },
      "introText3" => {
        :es => "de los humanos y Pokémon que perecían en el conflicto.",
        :en => "Many humans and Pokémon perished during this conflict",
        :fr => "Celle des humains et des Pokémon ayant péri dans le conflit."
      },
      "introText4" => {
        :es => "Sin embargo, la Gran Guerra no llegaba a su fin.",
        :en => "However, the Great War did not come to an end",
        :fr => "Cependant, la guerre continua d'emporter de nombreux innocents dans son sillage, et elle ne semblait montrer aucune volonté de s'arrêter."
      },
      "introText5" => {
        :es => "Lleno de cólera, el rey modificó el artefacto y lo convirtió en un arma",
        :en => "Full of anger, the king modified his machine and turned it into a weapon",
        :fr => "Chagriné et en colère contre les hommes, le roi transforma la machine en une arme suprême."
      },
      "introText6" => {
        :es => "capaz de liberar un poder que terminase con todas las batallas.",
        :en => "Able to release a power that ended all the fighting",
        :fr => "Une arme capable de mettre définitivement fin à la guerre, de la manière la plus extrême qui soit..."
      },
      "introText7" => {
        :es => "Pero muchos detalles de la naturaleza de estos eventos se han perdido con el tiempo.",
        :en => "But many of the details about the nature of these events have been lost to time",
        :fr => "Beaucoup de détails de cette histoire furent perdus avec le temps... jusqu'à aujourd'hui."
      },
      "introText8" => {
        :es => "Esta es toda la historia de lo que ocurrió.",
        :en => "This is the story of how it happened",
        :fr => "Voici l'histoire de la plus grande tragédie de Kalos."
      },
      "cartelActo1" => { :es => "Acto 1: Pokétour", :en => "Act 1: Pokétour", :fr => "Acte 1 : Pokélerinage" },
      "cartelActo2" => { :es => "Acto 2: Traición", :en => "Act 2: Betrayal", :fr => "Acte 2 : Trahison" },
      "cartelActo3" => { :es => "Acto 3: Arma Definitiva", :en => "Act 3: Ultimate Weapon", :fr => "Acte 3 : L'Arme Suprême" },
      "cartelFinal1" => { :es => "Un tiempo después...", :en => "A while later...", :fr => "Quelques temps plus tard..." },
      "cartelFinal2" => { :es => "Epílogo. 50 años después", :en => "Epilogue. 50 years later", :fr => "Épilogue. 50 ans plus tard" },
      "sitioArma1" => { :es => "Ciudad Verde, Kanto", :en => "Viridian City, Kanto", :fr => "Jadielle, Kanto" },
      "sitioArma2" => { :es => "Ciudad Gres, Teselia", :en => "Striaton City, Unova", :fr => "Ogoesse, Unys" },
      "sitioArma3" => { :es => "Aldea Lilii, Alola", :en => "Iki Town, Alola", :fr => "Lili'i, Alola" },
      "prisionRot" => { :es => "Prisión del Olvido", :en => "Oblivion Prison", :fr => "Saint-Héchaînes" },
      "rotMazmorra1" => { :es => "La Torre Oscura", :en => "The Dark Tower", :fr => "Asile d'Hache-Âme" },
      "rotMazmorra2" => { :es => "Fábrica de Pokéball", :en => "Poké Ball Factory", :fr => "Usine de Poké Balls" },
      "rotMazmorra3" => { :es => "Gruta Helada", :en => "Frozen Cavern", :fr => "Caverne Gelée" },
      "rotMazmorra4" => { :es => "Antigua Forja Inundada", :en => "Flooded Ancient Forge", :fr => "Forge Millénaire" },
      "rotMazmorra5" => { :es => "Maraña Oscura", :fr => "Toileries" },
      "rotMazmorra6" => { :es => "Pesadilla del Circo", :en => "Nightmare of the Circus", :fr => "Coulisses du Cirnique" },
      "rotMazmorra7" => { :es => "Torre Prisma", :en => "Prism Tower", :fr => "Tour Prismatique" },
      "rotMazmorra8" => { :es => "El Arma Definitiva", :en => "The Ultimate Weapon", :fr => "Arme Suprême" },
      "rot1Canola" => { :es => "Canola", :fr => "Annelotte" },
      "rot1Canola2" => { :es => "Maestra de espadas", :en => "Swords master", :fr => "De capes et d'épées" },
      "rot2Hisopo" => { :es => "Hisopo", :fr => "Cid" },
      "rot2Hisopo2" => { :es => "Sombra de la ópera", :en => "Shadow of the opera", :fr => "Roi de la tragédie" },
      "rot1F3" => { :es => "F3", :fr => "F3" },
      "rot2F3" => { :es => "Maravilla mecánica", :en => "Mechanical wonder", :fr => "Par la loi de la robotique" },
      "rot4Zafra" => { :es => "Zafra", :fr => "Justine" },
      "rot4Zafra2" => { :es => "Chef en ciernes", :en => "Budding chef", :fr => "Chaud devant !" },
      "rot1Loto" => { :es => "Loto", :fr => "Loto" },
      "rot2Loto" => { :es => "Demonio del cielo y del mar", :en => "Demon of the sky and the sea", :fr => "Entre ciel et mer" },
      "rot6Belladona" => { :es => "Belladona", :fr => "Belladonne" },
      "rot6Belladona2" => { :es => "La espina mortal", :en => "The deadly thorn", :fr => "La fleur du mal" },
      "rotAZ" => { :es => "Áster y Angeline", :en => "Aster and Angeline", :fr => "Aster et Angeline" },
      "rotAZ2" => { :es => "Los últimos reyes", :en => "The last kings", :fr => "Les rois éternels" },
      "rot1Lider7" => { :es => "Hibis", :fr => "Arthur" },
      "rot2Lider7" => { :es => "Esclavista de mentes", :en => "Enslaver of minds", :fr => "Tout pour la science" },
      "rot8Anturia" => { :es => "Anturia", :fr => "Jeanne" },
      "rot8Anturia2" => { :es => "Bruja de la llama", :en => "Flame witch", :fr => "Tel le phénix" },
      "rot9Rupico" => { :es => "Rupico", :fr => "Stephaïstos" },
      "rot9Rupico2" => { :es => "Forjador de medallas", :en => "Badge forger", :fr => "Au nom des traditions" },
      "rot10Cendera1" => { :es => "Cendera", :fr => "Elsarotchka" },
      "rot10Cendera2" => { :es => "Condesa de invierno", :en => "Countess of winter", :fr => "Que la neige vous emporte" },
      "rot11Siempreviva1" => { :es => "Siempreviva", :fr => "Esternelle" },
      "rot11Siempreviva2" => { :es => "Maestra de ceremonias", :en => "Mistress of ceremonies", :fr => "Marionnettiste de la Mort" },
      "rot12Arrayan1" => { :es => "Arrayán", :fr => "Myrtin" },
      "rot12Arrayan2" => { :es => "Regente perdido", :en => "The lost Regent", :fr => "Pris dans la toile" },
      "rot13Mirra1" => { :es => "Mirra", :fr => "Mirra" },
      "rot13Mirra2" => { :es => "Heraldo del oro", :en => "Herald of gold", :fr => "Champion du Chaos" },
      "rotAlcafinal" => { :es => "Alca", :fr => "Rosa" },
      "rotAlcaFinal2" => { :es => "El Arma Definitiva", :en => "The Ultimate Weapon", :fr => "L'Arme Suprême" },
      "tutorialRandom" => {
        :es => "¡Has desbloqueado el modo random! A partir de ahora, en las nuevas partidas que empieces en Pokémon Z, se te ofrecerá la opción de randomizar el juego cuando tomes el control del personaje. Te recomiendo combinarlo con la dificultad Heroica o con el Monotype para un reto más interesante.",
        :en => "You've unlocked random mode! From now on, in new games you start in Pokémon Z, you will be offered the option to randomize the game when you take control of your character. I recommend combining it with Heroic difficulty or Monotype for a more interesting challenge.",
        :fr => "Vous avez débloqué le mode Random ! La prochaine fois que vous créerez une partie, vous pourrez jouer au jeu en mode random. Je vous conseille de mêler ce mode aux modes héroïques et/ou au challenge monotype pour diversifier le gameplay."
      },
      "tutorialLegendarios" => {
        :es => "Tendrás que encontrar a los 3 Pokémon legendarios para encaminarte al final del juego: Xerneas, Yveltal y Zygarde. Puedes ir a por los tres Pokémon legendarios en el orden que quieras. Los niveles de las zonas a las que elijas ir escalarán con tu nivel.",
        :en => "You will have to find the 3 Legendary Pokémon to head toward the end of the game: Xerneas, Yveltal and Zygarde. You can go after the three Legendary Pokémon in any order you want. The level of the areas you choose to visit will scale with your level.",
        :fr => "Vous devez trouver les 3 Pokémon légendaires : Xerneas, Yveltal et Zygarde. Vous pouvez aller les chercher dans l'ordre que vous voulez. Le niveau des zones s'adaptera au vôtre."
      },
      "tutorialBat" => {
        :es => "1. Derrota a soldados enemigos para conseguir que el ejército de Crisanto gane ventaja. 2. Cuanto mayor sea el símbolo de dificultad del enemigo, más ventaja otorgará derrotarlo. 3. Hay unos pocos puntos de curación escondidos por la zona.",
        :en => "1. Defeat enemy soldiers to help Crisanto's army gain an advantage. 2. The higher the enemy's difficulty symbol, the more advantage you'll get for defeating them. 3. There are a few healing points hidden around the area.",
        :fr => "Battez des dresseurs ennemis pour donner l'avantage à l'armée de Christian. Plus un dresseur ennemi a d'étoiles au-dessus de sa tête, plus il vous donnera d'avance. Les infirmières vous permettent de soigner votre équipe."
      },
      "cred1" => { :es => "Música: Dan Espinosa", :fr => "Musique : Dan Espinosa" },
      "cred2" => {
        :es => "Aportes gráficos: Rinkuu, Kyusmba, Tobal, Lucifer, BatinBatallas, Elena, Ebaru, scept, Eduar, DomyGames, Kio, Max, elgamid",
        :fr => "Apports graphiques : RinkuuArt, Brumirage, Kyusmba, Tobal, Lucifer, BatinBatallas, Elena, Ebaru, scept, Eduar, DomyGames, Kio, Max, elgamid"
      },
      "cred3" => { :es => "Scripts: Skyflyer, Alberto, Clara, Pira, Dpertierra", :fr => "Scripts : Skyflyer, Alberto, Clara, Pira, Dpertierra" },
      "cred4" => {
        :es => "Testeadores: Virri, DanzanteSinMega, HarveySpecter, MrsLucy, Drake, Pukas, Yoryels",
        :fr => "Beta-testeurs : Virri, DanzanteSinMega, HarveySpecter, MrsLucy, Drake, Pukas, Yoryels"
      },
      "cred5" => {
        :es => "Creado por EricLostie", :en => "Created by EricLostie",
        :fr => "Créé par EricLostie. Traduction : Aki. Remerciements spéciaux : Broke D.Boy, Mamezu"
      },
      "cred6" => { :es => "¡Muchas gracias por jugar!", :en => "Thank you very much for playing!", :fr => "Merci d'avoir joué !" }
    }

    # The bar of the Batalla de Kalos, one picture for each count of its eight parts still red, the enemy's: a win of two
    # or three parts shows them one after another, a few frames apart, and so does a return to the map.
    BAR_RE = /\AbarraBatalla([0-8])\z/
    BAR_PARTS = 8
    # The pulses a bar stays up before it is said.
    BAR_SETTLE = 10
    # The three portraits to pick from after the sex, before the question they answer is written.
    LOOKS_RE = /\Aintro(?:Boy|Girl)Raza\z/
    # The map Olivier hands over, and the town map's points under each Pokemon drawn on it: Zygarde's drawing is over the
    # road, its feet at the outskirts.
    LEGEND_MAP = "mapaLegendarios"
    LEGEND_PLACES = { :east => "Villa Pokemon", :southwest => "Pueblo Sanguino", :north => "Ruta 23",
                      :below => "Expansiones de Luminalia" }
    # The key drawn under a credit once it has been up for a while.
    KEY_RE = /\AflechaCreditos\d\z/

    # What a picture tells, or nil: its own words, the marks of the map, the bar's count, or the key that goes on.
    def self.text(name)
      words = TEXTS[name]
      return PokeAccess::GameLang.pick(words, :es) if words
      return PokeAccess::I18n.t(:z_legend_map, legend_places) if name == LEGEND_MAP
      return PokeAccess::I18n.t(:zn_battle_bar, :n => BAR_PARTS - $1.to_i, :total => BAR_PARTS) if name =~ BAR_RE
      return nil unless name =~ KEY_RE && PokeAccess::Verbosity.hints?
      PokeAccess::I18n.t(:title_press, :key => PokeAccess::KeyHints.key(:c, "C"))
    end

    # The places the map marks, as the running build names them.
    def self.legend_places
      LEGEND_PLACES.inject({}) { |h, (side, raw)| h.update(side => PokeAccess::DexEntry.place_name(raw)) }
    end

    # Says a picture just shown, queued; the portraits, after the question that comes right behind them, and the bar, once
    # it settles (settle_bar), or at once when it is full, as the battle ends there.
    def self.shown(name)
      return PokeAccess.after_next_line(PokeAccess::I18n.t(:zn_looks)) if name =~ LOOKS_RE
      if name =~ BAR_RE
        @bar = $1 == "0" ? nil : [name, PokeAccess::Frame.pulses]
        return if @bar
      end
      t = text(name)
      PokeAccess.speak(t, false) if t
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Says the bar left up once no other has taken its place for a moment.
    def self.settle_bar
      return if @bar.nil? || PokeAccess::Frame.pulses - @bar[1] < BAR_SETTLE
      line = text(@bar[0])
      @bar = nil
      PokeAccess.speak(line, false)
    end
  end
end

PokeAccess::Game.define("pokemon_z") do
  picture_texts_multibuild(:es,
    "intro1" => {
      :es => "Pokémon Z by EricLostie. Pokémon Essentials, 2011-2014 Maruno, 2007-2010 Peter O. Based on work by Flameguru. Title Screen by Luka S.J.",
      :fr => "Pokémon Z par Eric Lostie. Traduction française par Aki. Merci à Mamezu et Broke D.Boy pour leur aide !"
    }
  )
  on_picture { |name, _args| PokeAccess::ZPictureTitles.shown(name.to_s) }
  poll_each_frame { PokeAccess::ZPictureTitles.settle_bar }
end
