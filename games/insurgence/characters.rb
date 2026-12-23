module PokeAccess
  # Insurgence's events whose editor name misleads: Pokemon copied from another ("thunderus" on every legendary), cult
  # grunts and passers-by under shorthand or jokes, the timeless trainers all called Dawn, people named before the game
  # gives their name, and scenery under mapper's notes or by its sheet.
  module InsurgenceCharacters
    # Editor shorthand that names no one, a copy number aside: single letters, rows of a crowd, grunts, abbreviations,
    # jokes and the first words of a line.
    LABELS = /\A(?:[a-mo-z]|pl|\d+(?:ro?w)?|rocketrow|rando|guy(?:one)?|guy[ ]with[ ]a[ ]thing|event|birdy|dickdude|
               bawese|odlman|scien(?:ce)?|gurad|rights|wall|dump|assist|upperright|realone|tr\d*\)|
               trainers[ _]around[ _]stadium|prof_weirdo|suze_char|(?:blocker|abyssal[ _]+)?grunt|calreath[ _]guy|
               infernal|abyssal(?:[ _]cultist)?|gira|suzey?|perse|(?:new[ _])?guard(?:[ _]suntouched)?|
               triad(?:[ _]opponent)?|entrance|door[ _]bottom|black[ _]tile|
               random[ ]event[ ]scientist|elitefour[ _]member|trainer\.romantic\S*)[ _]*\d*\z/ix
    # The one person each sheet shows, by the name the game gives them, said where the editor names someone.
    PEOPLE = {
      "trchar004" => "Damian", "trchar005" => "Damian", "trchar075" => "Orion", "trchar076" => "Xavier",
      "trchar079" => "Anastasia", "trchar080" => "Diana", "trchar081" => "Calreath", "trchar087" => "Reukra",
      "trchar086" => "London", "trchar096" => "Tobias", "trchar097" => "Graham", "trchar153" => "Nora", "trchar154" => "Audrey",
      "trchar164" => "Persephone", "trchar176" => "Taen", "trchar183" => "Zenith", "trchar183_ko" => "Zenith",
      "trchar183_2" => "Zachary", "trchar196" => "Gail"
    }
    # The sheets of PEOPLE said by their name whatever the editor wrote: Damian's first, and the librarian's, whose
    # class would tell who he is.
    ALWAYS_NAMED = %w[trchar004 trchar183_2]
    # The librarian's sheet and the other name a page of his may call him by.
    LIBRARIAN = "trchar183_2"
    UNMASKED = "Zenith"
    # Sheets whose editor name, in lower case, is someone else's: said by the class their wearers fight as.
    STRANGERS = [["trchar169", "giratina"], ["trchar162", "notzenith"], ["trchar029", "augur"], ["trchar191", "alain"],
                 ["trchar016", "augur"], ["trchar026", "augur"], ["trchar031", "augur"], ["trchar067", "thing"]]
    # Trainers the mapper copied one from another, whom only their battle names.
    COPIED = /\A(?:dawn|elitefour[ _]member)\z/i
    # A single trainer battle with the trainer's name written in the call.
    NAMED_BATTLE = /\bpbTrainerBattle\s*\(\s*PBTrainers::[A-Za-z]\w*\s*,\s*"([^"\\]+)"/
    # A statue's sheet, which opens with who it shows: "sb_lucariostatue", "augur_statue_soar", "pidgeotto_left".
    STATUE = /\A(?:sb_)?([a-z]+?)_?(?:statue(?:_soar)?|left|right)\z/
    # The sheets of a wall that shuts a way: a lift's, and the League's behind the player.
    WALL = /\A(?:e4|elevator)wall\z/
    # The Midna Town students' event name: their pages with no sheet are the places they left for the stadium.
    STUDENTS = "trainers_around_stadium"
    # Scenery by its editor name (lower case, a copy number left out): what a sighted player sees there.
    SCENERY = {
      "it's a" => :ins_tree,
      "hidden ability" => :loc_hidden_item,
      "meloettapillar" => :ins_scroll_pillar,
      "book" => :ins_bookshelf,
      "reward" => :ins_bookshelf,
      "medicalbook" => :ins_bookshelf,
      "hear" => :ins_manaphy_statue,
      "boulder before press" => :ins_weak_rock,
      "invisible kecleon" => :ins_unseen
    }
    # A Zygarde Cell's sheets, by the game's word for it.
    CELL = /\A(?:718_3|cell)\z/
    CELL_NAME = "Zygarde Cell"
    # A Pokemon made of snow, by the species in its sheet: "snowmon_eevee", "snowmon_greninja_complete".
    SNOWMON = /\Asnowmon_([a-z]+)/
    # The dragons' stones, named by the line their page says.
    STONE = /\A(?:black|white)_orb\z/
    STONE_LINE = /\AThe (.+?) lies motionless on the ground/
    # The light a street lamp casts at night.
    LAMPLIGHT = /\Astreetlighting/
    # The sheets of things, which the editor keeps among the people's: statues, the clothes lying on a table, the
    # Pokepon machine and its sphere, the DexNav, the crystal, the results boards drawn by the map, laser beams, Zygarde
    # Cells, the dragons' stones, Pokemon made of snow, the Magma Suit, Hoopa's rings and the teleporters.
    THINGS = /statue|\Apidgeotto_(?:left|right)|clothes|_shirt\z|\A(?:New_)?Pokepon_|\Adexnav\z|\Acrystal\z|
              \Ainvisible\z|\Apokemon_snorlax\z|\Alaser_|\A(?:718_3|cell)\z|\A(?:black|white)_orb\z|\Asnowmon_|
              \AZ_Red_|\AMagma_Suit\z|\Ahoopa_ring\z|\Ateleporter\z/x
    # An editor's note after a name on where its event stands.
    POSITION_NOTE = /\A((?:town[ ]map|healing[ ]balls|prize[ ]vendor|elevator[ ]door|door)[\w ]*?)[ _]+
                      (?:left|right|middle|singles|doubles)\z/ix

    # The name for an event that leads nowhere and no puzzle names: the species its sheet shows, the trainer a copied
    # event fights, the class of one named for someone else, who its sheet shows (person), the Pokepon machine, a wall,
    # the scenery it stands for, whose statue it is, or its editor name less a position note; nil leaves it to the rest.
    def self.name(ev)
      locator = PokeAccess::Locator
      own = locator.own_name(ev)
      return nil if locator.transfer_event?(ev) || locator.trainer_named?(own) || PokeAccess::Puzzles.piece_name(ev)
      sheet = ev.character_name.to_s
      thing = shown_thing(ev, sheet)
      return thing if thing
      species = sheet.empty? ? nil : locator.sprite_species(sheet)
      return species if species
      return fought(ev) if own =~ COPIED
      key = own.tr("_", " ").strip.downcase
      return locator.stranger_name(sheet) if STRANGERS.include?([sheet, key])
      who = person(ev, sheet, own)
      return who if who
      return PokeAccess::I18n.t(:ins_pokepon) if sheet =~ /\A(?:New_)?Pokepon_/
      return PokeAccess::I18n.t(:cam_wall) if sheet =~ WALL
      thing = SCENERY[locator.said_name(own).sub(/\d+\z/, "").strip.downcase]
      return PokeAccess::I18n.t(thing) if thing
      statue = PokeAccess::InsurgenceNames.statue?(ev) ? nil : STATUE.match(sheet)
      return PokeAccess::I18n.t(:ins_statue, :name => statue_of(statue[1])) if statue
      note = POSITION_NOTE.match(own)
      note ? locator.said_name(note[1]) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A Zygarde Cell, a Pokemon made of snow or one of the dragons' stones, as what its sheet shows; nil for any other.
    def self.shown_thing(ev, sheet)
      return CELL_NAME if sheet =~ CELL
      snow = SNOWMON.match(sheet)
      return PokeAccess::I18n.t(:ins_snowmon, :name => statue_of(snow[1])) if snow
      sheet =~ STONE ? PokeAccess::Locator.live_text(ev)[STONE_LINE, 1] : nil
    end

    # Who a sheet of PEOPLE shows where the editor names someone or it is ALWAYS_NAMED, the librarian by his other name
    # once the page itself says it; nil for any other.
    def self.person(ev, sheet, own)
      return nil unless PEOPLE.key?(sheet)
      return nil unless ALWAYS_NAMED.include?(sheet) || !PokeAccess::Locator.placeholder_name?(own)
      return UNMASKED if sheet == LIBRARIAN && PokeAccess::Locator.live_text(ev).include?(UNMASKED)
      PEOPLE[sheet]
    end

    # Whom a statue shows, from the word in its sheet: a species as the game spells it, else the word.
    def self.statue_of(word)
      key = PokeAccess::Locator.species_key(word.upcase)
      name = key ? PokeAccess::Data.species_name(key).to_s : ""
      name.strip.empty? ? PokeAccess::Util.capitalized(word) : name
    end

    # The one trainer an event's pages fight, by the name its battle gives, or nil.
    def self.fought(ev)
      locator = PokeAccess::Locator
      names = []
      locator.event_command_lists(ev).each do |list|
        locator.script_calls(list).each { |s| names.concat(s.scan(NAMED_BATTLE).flatten) }
      end
      names.uniq.length == 1 ? names[0] : nil
    end

    # Whether an event is a thing the lists would file among the people by its sheet.
    def self.thing?(ev)
      sheet = ev.character_name.to_s
      sheet =~ THINGS || sheet =~ WALL ? true : false
    end

    # Whether an event is only the light of a street lamp.
    def self.lamplight?(ev)
      ev.character_name.to_s =~ LAMPLIGHT ? true : false
    end

    # Whether an event is the place a student left, where no one is seen.
    def self.left?(ev)
      ev.name.to_s == STUDENTS && !PokeAccess::Locator.has_graphic?(ev)
    end
  end
end

PokeAccess::Game.define("insurgence") do
  name_event(:ins_bookshelf, :map => 432, :event => 97, :editor => "ROCK_BOTTOM")
  override("PokeAccess::Locator", :placeholder_name?) do |_mod, original, args|
    args[0].to_s.strip =~ PokeAccess::InsurgenceCharacters::LABELS ? true : original.call
  end
  event_name { |ev| PokeAccess::InsurgenceCharacters.name(ev) }
  event_category(:objects) { |ev| PokeAccess::InsurgenceCharacters.thing?(ev) }
  event_hidden { |ev| PokeAccess::InsurgenceCharacters.left?(ev) || PokeAccess::InsurgenceCharacters.lamplight?(ev) }
end
