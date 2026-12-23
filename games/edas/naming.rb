# Edas' events where the editor's own name misleads: people copied under one label ("Carl", "Azul", "Enfermera"), named
# after their job or an abbreviation, whom the name box of their lines names (\tg[Name]); things filed as people, by what
# their sheet draws; Pokemon under a joke; and what the Eye of Truth shows, while it shows it.
module PokeAccess
  module EdasNaming
    # The cast by the sheet that draws them, as their name boxes write them; two of them also have a sheet for each mood.
    CAST = {
      "Acerón" => "Draculano Magno", "Acerón_Expresiones" => "Draculano Magno", "Alien Cap" => "Capitán Rojo",
      "Alien1" => "Azul", "Alien 2" => "Violeta", "Alien 3" => "Verde", "Alter" => "Alter", "Alter Animaciones" => "Alter",
      "Ambar_Bañador" => "Ámbar", "Ambar_Bañador_1" => "Ámbar", "Ambar_Secta" => "Ámbar",
      "Ambar_Secta_Incognito" => "Ámbar", "Artista" => "Miguel Vampgel", "Bruja Roja" => "Espinújula",
      "Cencilia" => "Cencilia", "Choi" => "Choi", "choi_capucha" => "Choi", "Cosette" => "Cosette", "DIOSA" => "Selenia",
      "Draculaura" => "Draculaura", "HGSS_251" => "Daniels", "Primavera" => "Primavera", "Ryan" => "Ryan", "Sara" => "Sara",
      "Selenia Tocha" => "Selenia", "Shean" => "Shean", "Shean Enterrado" => "Shean", "Shean PreIsekai" => "Shean",
      "Ursaring Gafitas" => "Ursaring", "Wallace" => "Wallace", "WallaceSentado" => "Wallace", "Wallace_1" => "Wallace",
      "Yisus" => "Yisus Cristio", "Yisus Afro" => "Yisus Cristio", "Yisus Sombrero" => "Yisus Cristio",
      "129_Bruh" => "El Misterioso Bruhgikarp"
    }
    # Who else speaks in others' scenes: the player's companions, besides the cast.
    COMPANIONS = ["Trinity"]
    # Things, not people, by their sheet: the word each goes by.
    THINGS = {
      "001-Estrellitas" => :cons_sparkle, "estrellitas" => :cons_sparkle, "Antorcha" => :rea_ev_torch,
      "Antorcha2" => :rea_ev_torch, "Antorcha pared" => :rea_ev_torch, "Armario" => :rea_ev_wardrobe,
      "Barca" => :edas_ev_boat, "Capillas Dioses" => :edas_ev_shrine, "CaveMon" => :rea_ev_dust,
      "Centinela 1" => :arm_n_statue, "Cristal" => :rea_ev_crystal, "Cristal Cadenas" => :edas_ev_chained_crystal,
      "Cristal Caos" => :rea_crystal, "Cristal Oscuro" => :edas_ev_dark_crystal,
      "Cristal oscuro grande" => :edas_ev_dark_crystal, "Esfinge" => :edas_ev_sphinx, "Fuego" => :arm_n_fire,
      "Fuente" => :rea_ev_fountain, "Huevo" => :rea_ev_egg, "Objectvarious" => :edas_ev_circle,
      "Paquete" => :rea_ev_box, "Piedra curativa" => :edas_ev_healing_stone, "Pokkebot OW" => :edas_ev_robot,
      "Rotom1" => :edas_ev_mower, "Rotom2" => :rea_ev_fridge, "Rotom3" => :arm_n_fan, "Rotom4" => :edas_ev_washer,
      "Rotom5" => :edas_ev_oven, "Satelite" => :edas_ev_satellite, "UltraUmbral" => :edas_ev_portal,
      "aSello" => :edas_ev_seal, "abola" => :edas_ev_orb, "abola 2" => :edas_ev_orb, "barril" => :edas_ev_locker,
      "monolito" => :arm_n_monolith,
      "portal suelo" => :edas_ev_portal, "remolino" => :edas_ev_whirlpool, "remolino - copia" => :edas_ev_whirlpool,
      "remolinogrande" => :edas_ev_whirlpool
    }
    # Sheets of things the core names already: chests and items, filed as objects, not people.
    OBJECTS = /\A(?:Cofre|Item)/
    # The machine of the scene in the sky, whose editor name stands.
    MACHINES = /\ANave\z/
    # Glows drawn over the lamps, and the wall of darkness's own, which nobody talks to.
    GLOWS = /\Alight\d/
    # Lit torches that do nothing are part of the room.
    TORCHES = /\AAntorcha/
    # Names the editor copied onto people it does not name, or that say the job they do for the mapper.
    LABELS = /\A(?:Carl|Azul|Mart|Enfermera|Alien|Brujita|Capitana|Circulo|Enigma2|
                  Esqueleto|Fantasma|Granjero|Milenial|NPCNaas|Payaso|Polic.{1,2}a|
                  Periodista|Prota\sPerse|Quemado|Recuerda\sMovimientos|Secta|Vendeor\sde\smono|Zesar)\z/x
    # Editor names of people no line of theirs names, and what they stand for.
    ALIASES = {
      "Alicates" => "Ali", "Carl pero carl de verdad" => "Karl", "Carol" => "Jean", "Dark Ignis" => "Ignis",
      "Draculaura dormida" => "Draculaura", "EnterradorPresentador" => "El Enterrador", "Fe" => "Federico",
      "Karl_Estudiante" => "Karl", "KarlxCencilia" => "Karl", "Naas Aftersect" => "Naas", "Paco" => "Jefe Paco",
      "Sectario maese" => "Sectario"
    }
    # The editor's word for what someone is, which their own name box goes before.
    KINDS = /\AHada\z/
    # A row of cultists, numbered for the mapper.
    NUMBERED = /\A(Sectario) \d+\z/
    # The sheet of the ghost that leads Ambar, and of the man she gives a name to, kept in variable 81.
    GHOST = "dp_elite_4_03"
    BIKER = "NPC_Motorista"
    BIKER_NAME = 81
    # Unseen events left out of the lists (silent?), by map and event.
    SILENT = [[20, 15], [52, 15], [46, 23], [85, 2]]
    # A sheet named by a national number, whatever follows it ("550_1", "593 (M)", "003s_1").
    NUMBER = /\A(\d{3})(?!\d)/
    # Things the map's own tiles draw, by how their text opens: the word each goes by.
    UNSEEN = [
      [/\AEl cristal no reacciona/, :rea_ev_crystal], [/\A(?:Hay un libro|.{1,2}El libro|.{1,2}Es la historia de)/, :rea_ev_book],
      [/\ALa (?:extra..?a )?estatua/, :arm_n_statue], [/\AEl caldero/, :edas_ev_cauldron],
      [/\AHay unas notas en la pizarra/, :edas_ev_blackboard], [/\AHay unas notas en el escritorio/, :edas_ev_desk],
      [/investiga la tumba|\A"Aqu..? descansa/, :anil_tomb], [/investiga el cuadro/, :rea_painting],
      [/\AEl Fragmento \w+ se ha colocado/, :awk_orb_pedestal], [/\AEs una nevera/, :rea_ev_fridge],
      [/\AUn ruido de est..?tica se desprende/, :edas_ev_radio], [/\ATodos los papeles/, :rbn_papers],
      [/\ASolo es un caj..?n/, :edas_mansion_drawer], [/\ATe ha parecido ver un par de ojos/, :edas_ev_locker],
      [/Este esqueleto|\AEs solo un esqueleto|\ASi tan solo hubiera/, :edas_ev_skeleton]
    ]
    # What the first line of a name box gives back when it hides who speaks.
    HIDDEN = /\?/

    # The name of an event that leads nowhere and no puzzle names; nil for the core's. What only the Eye of Truth shows is
    # named while it does.
    def self.event_name(ev)
      loc = PokeAccess::Locator
      return nil if loc.transfer_event?(ev) || PokeAccess::Puzzles.piece_name(ev)
      sheet = PokeAccess::Util.utf8(loc.seen_sheet(ev))
      return unseen(ev) if sheet.empty?
      lens = loc.lens_tile?(ev)
      return nil if lens && !PokeAccess::World::Lens.shows?(ev)
      return PokeAccess::I18n.t(THINGS[sheet]) if THINGS[sheet]
      return species(sheet) if sheet =~ NUMBER && !CAST[sheet]
      return item(ev, lens) if sheet =~ OBJECTS
      return nil if loc.doorway_sprite?(sheet)
      person(ev, sheet, lens ? "" : PokeAccess::Util.utf8(loc.own_name(ev))) || (lens ? loc.sheet_name(ev, sheet) : nil)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The name of a thing the map's own tiles draw, by its text (UNSEEN), or nil.
    def self.unseen(ev)
      loc = PokeAccess::Locator
      return nil unless loc.sign_event?(ev)
      text = loc.sign_head(loc.live_text(ev)).to_s.strip
      row = UNSEEN.find { |re, _key| text =~ re }
      row ? PokeAccess::I18n.t(row[1]) : nil
    end

    # An item or a chest: the core's own name, but for one the Eye of Truth shows, said as the core does anywhere else, and
    # for a ball that is no item, whose editor name would tell it from the others.
    def self.item(ev, lens)
      loc = PokeAccess::Locator
      name = loc.item_name(ev)
      return nil if name && !lens
      return PokeAccess::I18n.t(:loc_object_named, :name => name) if name
      return PokeAccess::I18n.t(:loc_object) unless ev.character_name.to_s =~ /\ACofre/
      lens ? PokeAccess::I18n.t(:loc_chest) : nil
    end

    # The species a numbered sheet draws, or nil.
    def self.species(sheet)
      name = PokeAccess::Data.species_name(sheet[NUMBER, 1].to_i).to_s
      name.empty? ? nil : name
    end

    # A person's name: a stranger while the box of their first line hides it, the cast by their sheet, the man Ambar names,
    # the box that writes the editor's own name, the box of someone the editor calls by what they are (KINDS), a shopkeeper,
    # who the boxes of their lines name, what the editor's name stands for, or a stranger under a copied label; nil for the
    # editor's own.
    # param own the editor's name, "" for none
    def self.person(ev, sheet, own)
      said = boxes([live(ev)])
      return PokeAccess::Locator.stranger_name(sheet) if said[0].to_s =~ HIDDEN
      return CAST[sheet] if CAST[sheet]
      return PokeAccess::I18n.t(:edas_mansion_ghost) if sheet == GHOST
      return biker(own, sheet) if sheet == BIKER
      names = said.concat(boxes(PokeAccess::Locator.event_command_lists(ev))).reject { |n| n =~ HIDDEN || companion?(n) }
      same = names.find { |n| bare(n) == bare(own) }
      return same if same
      return names[0] || plain_name(own, sheet) if own =~ KINDS
      return plain_name(own, sheet) unless label?(own)
      PokeAccess::Locator.shop_event?(ev) ? shopkeeper : (names[0] || plain_name(own, sheet))
    end

    # What the editor's name stands for with no box to go by: an alias, a cultist without the number, a stranger under a
    # copied label; nil for a name that stands.
    def self.plain_name(own, sheet)
      return ALIASES[own] if ALIASES[own]
      return $1 if own =~ NUMBERED
      own =~ LABELS ? PokeAccess::Locator.stranger_name(sheet) : nil
    end

    # True for an editor's name that tells no one: none, or a copied label.
    def self.label?(own)
      PokeAccess::Locator.placeholder_name?(own) || own =~ LABELS ? true : false
    end

    # Whether a name is one of the cast's or of a companion's, who speak in others' scenes.
    def self.companion?(name)
      @cast ||= CAST.values.map { |n| bare(n) }
      COMPANIONS.include?(name) || @cast.include?(bare(name))
    end

    # A name less its case and accents, to compare the editor's spelling with the boxes'.
    def self.bare(name)
      text = PokeAccess::Util.utf8(name.to_s)
      [%w[á a], %w[é e], %w[í i], %w[ó o], %w[ú u], %w[Á a], %w[É e], %w[Í i], %w[Ó o], %w[Ú u]].each do |from, to|
        text = text.gsub(from, to)
      end
      text.downcase
    end

    # The names in the boxes of the lines of these command lists, in order, each once.
    def self.boxes(lists)
      out = []
      lists.each do |list|
        (list || []).each do |c|
          next unless PokeAccess::Locator::MESSAGE_CODES.include?((c.code rescue 0))
          text = PokeAccess::Util.utf8((c.parameters[0] rescue "").to_s)
          name = text =~ PokeAccess::NAME_CODES ? $1.split(",")[0].to_s.strip : ""
          out.push(name) unless name.empty? || name.include?("\\") || out.include?(name)
        end
      end
      out
    end

    # The live page's command list, or an empty one.
    def self.live(ev)
      list = PokeAccess.ivar(ev, :@list)
      list.is_a?(Array) ? list : []
    end

    # The biker by the name the player gave him, else the editor's where it is what Ambar calls him, else a stranger.
    def self.biker(own, sheet)
      given = $game_variables[BIKER_NAME]
      return given if given.is_a?(String) && !given.empty?
      own =~ /Desgraciado/ ? nil : PokeAccess::Locator.stranger_name(sheet)
    end

    def self.shopkeeper; PokeAccess::I18n.t(:loc_shopkeeper); end

    # True for a thing the core files as a person.
    def self.thing?(ev)
      sheet = PokeAccess::Util.utf8(ev.character_name.to_s)
      THINGS[sheet] || sheet =~ OBJECTS || sheet =~ MACHINES ? true : false
    end

    # True for the unseen event of Capitopolis that only marks a quest done, for the rug that hides the key of the club, whose
    # name would tell what lies under it (the assist lists the spot itself), and for a copy of the parcel's table left in the
    # dark out of the last room (map 85), out of reach, which would be listed as a way out.
    def self.silent?(ev)
      map = $game_map.map_id
      SILENT.include?([map, ev.id])
    end

    # True for a glow, and for a torch that does nothing and no puzzle names.
    def self.scenery?(ev)
      sheet = ev.character_name.to_s
      return true if sheet =~ GLOWS
      return false unless sheet =~ TORCHES && !PokeAccess::Locator.has_commands?(ev)
      !PokeAccess::Locator.lens_tile?(ev) && !PokeAccess::Puzzles.piece_name(ev)
    end
  end
end

PokeAccess::Game.define("edas") do
  tower = lambda { |ev| !PokeAccess::Locator.transfer_event?(ev) }
  name_event :edas_ev_ruined_tower, :map => 4, :event => 7, :when => tower
  name_event :edas_ev_face_tree, :map => 4, :event => [4, 5]
  name_event :edas_ev_face_tree, :map => 8, :event => (67..71)
  name_event :edas_ev_face_tree, :map => 33, :event => (15..27)
  name_event :cons_sparkle, :map => 128, :event => 146, :category => :objects
  name_event :loc_person, :map => 6, :event => 30
  name_event :loc_pc, :map => 13, :event => 16
  name_event :ss2_pz_altar, :map => 25, :event => 14
  name_event :edas_ev_locker, :map => 42, :event => 9
  name_event :loc_sign, :map => 59, :event => 44
  name_event :cons_sparkle, :map => 127, :event => 21
  name_event "Gran Árbol", :map => 130, :event => [1, 2]
  name_event :edas_ev_skeleton, :map => 128, :event => [183, 185]
  name_event :edas_ev_tree, :map => 148, :event => (9..14)
  name_event :nmr_pz_victoria_rock, :sprite => PokeAccess::EdasFieldMoves::ROCK_SHEET, :category => :objects,
             :when => lambda { |ev| !PokeAccess::EdasFieldMoves.rock?(ev) }
  sheet_names("Camara" => "Cámara", "Enterrador_" => "El Enterrador")
  event_name { |ev| PokeAccess::EdasNaming.event_name(ev) }
  event_category(:objects) { |ev| PokeAccess::EdasNaming.thing?(ev) }
  event_hidden { |ev| PokeAccess::EdasNaming.scenery?(ev) }
  event_hidden { |ev| PokeAccess::EdasNaming.silent?(ev) }
end
