module PokeAccess
  # Who and what Pokemon Z's events are, for the locator. Its mappers name events by codes ("az1", "hu3", "t7"), notes
  # ("crisantoFinal") or Essentials' English labels ("Move Deleter" on the PC's keeper), so a sheet tells more: whoever it
  # draws by the name their own lines paint, anyone else by the speaker their first line names or by a common word, and
  # things by theirs, with the state their frame shows. Who hides their face, or whom the game calls "???", stays unknown.
  module ZNaming
    # The characters, by how their sheets' file names begin (lower case), the first that fits winning.
    CHARACTERS = [
      %w[mosqueterocrisanto Crisanto], %w[mosqueteromirra Mirra], %w[crisanto Crisanto], %w[melia Melia],
      %w[olivier Olivier], ["mirraowcapucha", :zn_hooded], %w[mirra Mirra], %w[alcaow Alca], %w[alcacad Alca],
      %w[alcarev Alca], %w[anturia Anturia], %w[arrayan Arrayán], %w[aureow Aure], ["azts", "AZ"],
      ["angeaz", "AZ"], ["azow", "Áster Zephir"],
      ["azmontado", "Áster Zephir"], %w[angeline Angeline], %w[belladona Belladona],
      %w[briof Briof], ["calendula", "Madame Caléndula"], %w[canola Canola], %w[cendera Cendera], %w[cintia Cintia],
      %w[clavelina Clavelina], %w[clem Clem], %w[critico Eneldo], %w[dracena Drácena],
      ["druidaficus", "Archidruida Ficus"], %w[eric Eric], %w[espinow Espino], %w[f3 F3], %w[ferrofaz Ferrofaz],
      %w[galaow Gala], %w[genosow Genos], %w[ginia Ginia], %w[hibis Hibis], %w[hisopo Hisopo], %w[jara Jara], %w[lanto Lanto],
      %w[loto Loto], %w[luigi Luigi], %w[lysson Lysson], %w[malva Malva], %w[malvo Malvo], %w[mario Mario],
      %w[merlot Merlot], %w[mimi Mimi], %w[monjeacrilico Cerúleo], %w[monjecornelio Cornelio], %w[narciso Narciso],
      %w[nubila Núbila], %w[pinot Pinot], %w[plumanegra Plumanegra], %w[primula Prímula], %w[rosillon Rosillon],
      %w[rosmarino Rosmarino], %w[rupico Rúpico], %w[serena Serena], %w[siempreviva Siempreviva], %w[tileo Tileo],
      %w[tornasola Tornasola], %w[urano Urano], %w[volus Volus], %w[wolfram Wolfram], %w[xana Xana], %w[zafra Zafra],
      %w[acrilico1 Nácar], %w[acrilico2 Azahara], %w[acrilico3 Margarito], %w[acrilico4 Isidora],
      %w[acrilico5 Dendro], %w[acrilico6 Pistia], %w[acrilico8 Dandelio], %w[espiritu1 Menta], %w[espiritu2 Lila],
      %w[espiritu3 Naranja]
    ]

    # The sheets that draw two of them, or another in each row, by file name in lower case; a lambda tells who the live
    # page draws, by the row and the column of its frame.
    SHARED = {
      "malvomontado" => lambda { |row, col, _ev| ZNaming.rider(row, col) },
      "azangeline" => lambda { |row, _col, _ev| row == 2 ? ["Angeline", "Áster Zephir"] : "Áster Zephir" },
      "crisantomirra" => %w[Crisanto Mirra], "mirracrisanto" => %w[Mirra Crisanto],
      "tornasolacrisanto" => %w[Tornasola Crisanto], "crisantoolivier" => %w[Olivier Crisanto],
      "lantocrisanto" => %w[Lanto Crisanto], "alcamerlot" => %w[Alca Merlot], "alcaolivier" => %w[Alca Olivier]
    }

    # The names the French build paints for them, where it changes them (its french.dat).
    FRENCH = {
      "Crisanto" => "Christian", "Melia" => "Mélia", "Alca" => "Rosa", "Anturia" => "Jeanne", "Arrayán" => "Myrtin",
      "Áster Zephir" => "Aster Zéphyr II", "Angeline" => "Angéline", "Belladona" => "Belladonne", "Briof" => "Louisèze",
      "Madame Caléndula" => "Madame Pavauchequaut", "Canola" => "Annelotte", "Cendera" => "Elsarotchka",
      "Cintia" => "Cynthia", "Clavelina" => "Claveline", "Eneldo" => "Égaux", "Drácena" => "Dracéna",
      "Archidruida Ficus" => "Archidruide Divic", "Espino" => "Le Vid", "Ferrofaz" => "Lit-de-Fleurs",
      "Genos" => "Ankoup", "Ginia" => "Brumi", "Hibis" => "Arthur", "Hisopo" => "Cid", "Jara" => "Belle",
      "Lanto" => "Drazat", "Lysson" => "Lysandre", "Cerúleo" => "Azurin", "Cornelio" => "Cornélius",
      "Narciso" => "Narcisse", "Núbila" => "Marie", "Plumanegra" => "Plumenoire", "Prímula" => "Primula",
      "Rosmarino" => "Romarin", "Rúpico" => "Stephaïstos", "Siempreviva" => "Esternelle", "Tileo" => "Thyméo",
      "Tornasola" => "France", "Urano" => "Uranus", "Volus" => "Percupio", "Wolfram" => "Tucker", "Xana" => "Sana",
      "Zafra" => "Justine", "Nácar" => "Quentin", "Azahara" => "Gilberte", "Margarito" => "Lachaise",
      "Isidora" => "Marianne", "Dendro" => "Goude", "Pistia" => "Ariel", "Dandelio" => "Steve", "Menta" => "Menthe",
      "Lila" => "Lilas", "Naranja" => "Orange"
    }

    # The same of the English build (its english.dat), which changes some in part of its lines: here, those it paints
    # most often another way.
    ENGLISH = {
      "Madame Caléndula" => "Madame Marigold", "Clem" => "Clemont", "Drácena" => "Drasna",
      "Archidruida Ficus" => "Archdruid Ficus", "Ferrofaz" => "Iron Face", "Hisopo" => "Hyssop",
      "Lysson" => "Lysandre", "Cornelio" => "Gurkinn", "Narciso" => "Siebold", "Núbila" => "Nubila",
      "Plumanegra" => "Blackfeather", "Siempreviva" => "Everlast", "Tileo" => "Wikstrom", "Volus" => "Volo",
      "Xana" => "Shauna", "Margarito" => "Marigold"
    }

    # Everyone else, by how their sheets' file names begin, longest first where one opens another.
    PEOPLE = [
      ["genossilow", :zn_silhouette], ["soldadomalvo", :zn_soldier], ["azothae", :zn_azoth_elite],
      ["azothoe", :zn_azoth_elite], ["azotha", :zn_azoth], ["azotho", :zn_azoth],
      ["actoreslegendarios", :zn_actor], ["alma", :zn_ghost],
      ["alquimista", :zn_alchemist], ["anciana", :zn_old_woman], ["anciano", :zn_old_man], ["arlequina", :zn_harlequin],
      ["artista", :zn_artist], ["automata", :zn_automaton], ["brujita", :zn_witch], ["burguesa", :zn_bourgeois_f],
      ["burgues", :zn_bourgeois_m], ["camarero", :zn_waiter], ["campesina", :zn_farmer_f], ["campesino", :zn_farmer_m],
      ["cantante", :zn_singer], ["carabinera", :zn_carabineer_f], ["carabiner", :zn_carabineer_m],
      ["cazadorherido", :zn_hunter_hurt], ["cazador", :zn_hunter], ["chicaopalo", :loc_look_girl],
      ["chicoopalo", :loc_look_boy], ["cientifica", :zn_scientist_f],
      ["cientifico", :zn_scientist_m], ["clerigo", :zn_cleric], ["cocinero", :zn_cook], ["criada", :zn_maid],
      ["cripto", :zn_beggar], ["curandera", :zn_herbalist], ["druida", :zn_druid], ["elitefractal", :zn_fractal_elite],
      ["enfermera", :zn_nurse], ["engendro", :zn_creature], ["esclavos", :zn_slave], ["espectro", :zn_spectre],
      ["flaraow", :zn_flare], ["flareow", :zn_flare], ["gitanaanciana", :zn_gypsy_old_f],
      ["gitanoanciano", :zn_gypsy_old_m], ["gitana", :zn_gypsy_f], ["gitano", :zn_gypsy_m], ["guardianforja", :zn_guardian],
      ["guiri", :zn_tourist], ["hombresaco", :zn_bagman], ["hombreprisma", :zn_villager_m], ["hombre", :zn_man],
      ["homunculog", :zn_guardian], ["ilustrado", :zn_scholar], ["jardinero", :zn_gardener], ["kimono", :zn_kimono],
      ["ladrona", :zn_thief], ["lenador", :zn_lumberjack], ["luchadora", :zn_fighter_f], ["luchador", :zn_fighter_m],
      ["lunatica", :zn_lunatic_f], ["lunatico", :zn_lunatic_m], ["madrecrisanto", :zn_woman], ["metre", :zn_maitre],
      ["monjayantraanciana", :zn_monk_old_f], ["monjayantra", :zn_monk_f], ["monjeyantraanciano", :zn_monk_old_m],
      ["monjeyantra", :zn_monk_m], ["mosquetera", :zn_musketeer_f], ["mosquetero", :zn_musketeer_m],
      ["muchedumbre", :zn_crowd], ["mujer", :zn_woman], ["musicos", :zn_musicians], ["nativa", :zn_native_f],
      ["nativo", :zn_native_m], ["ninasonadora", :zn_dreamer], ["nina", :zn_girl], ["nino", :zn_boy],
      ["npcfinalhombre", :zn_man], ["npcfinalmujer", :zn_woman], ["obrero", :zn_worker],
      ["payasoautomata", :zn_clown_automaton], ["payaso", :zn_clown], ["pirata", :zn_pirate], ["pregonero", :zn_crier],
      ["prismaf", :zn_villager_f], ["prismam", :zn_villager_m], ["prisionera", :zn_prisoner_f],
      ["prisionero", :zn_prisoner_m], ["prodigio", :zn_prodigy], ["ranger", :zn_ranger],
      ["revolucionaria", :zn_rebel_f], ["revolucionario", :zn_rebel_m], ["sanadora", :zn_healer],
      ["tropas", :zn_troops], ["vampiro", :zn_vampire]
    ]

    # Things, by their sheet's file name in lower case, whole or less its number; a lambda tells the state its live page
    # draws, by the row (the facing that shows it) and the column of its frame.
    THINGS = {
      "agujero" => :zn_hole, "rocagujero" => :zn_hole_filled, "aspas" => :zn_sails, "cajamateriales" => :zn_crate,
      "cajamateriales2" => :zn_crate_empty, "cartaflotante" => :zn_page, "cartelcirco" => :zn_poster,
      "chapoteo" => :zn_splash, "cristalarbol" => :zn_book, "arboldoradofalso" => :zn_golden_tree, "fuego" => :zn_fire,
      "fuegochimenea" => :zn_fireplace, "hoguera" => :zn_campfire, "espora" => :zn_spore, "florarma" => :zn_giant_flower,
      "flornegra" => :zn_black_flower, "fuente" => :zn_fountain, "granroca" => :zn_huge_rock,
      "gransombra" => :zn_big_shadow, "sombrita" => :zn_shadow, "guijarros" => :zn_pebbles, "hacha" => :zn_axe,
      "huellas" => :zn_footprints, "humo" => :zn_smoke, "nubehumo" => :zn_dust, "jarronsavia" => :zn_vase,
      "libro" => :zn_book, "libroarma" => :zn_book, "lienzo" => :zn_canvas,
      "malvobusto" => :statue_bust, "llamaarma" => :zn_green_flame, "llavedefinitiva" => :zn_key,
      "lenteverdad" => :zn_lens,
      "luciernagitas" => :zn_fireflies, "luz" => :zn_light, "maleta" => :zn_suitcase, "megapiedras" => :zn_mega_stones,
      "nidoincursion" => :zn_nest, "notas" => :zn_notes, "notasmusicales" => :zn_notes, "paredesdinos" => :zn_fossils,
      "portoncerrado" => :zn_gate, "portalhoopa" => :zn_portal, "ultraumbral" => :zn_portal, "ataques" => :zn_energy,
      "pulsovert" => :zn_energy, "rayoslegend" => :zn_lightning, "sangre" => :zn_blood, "ideafurfrou" => :zn_thought,
      "ideasaure" => :zn_thought, "armadefinitiva" => :zn_weapon, "armadefinitivafalsa" => :zn_cart,
      "tyranitarmecanico" => :zn_machine, "palancas" => :loc_lever,
      "baya" => lambda { |row, _col, _ev| row == 8 ? :zn_berries : :zn_berries_picked },
      "pokeenfermos" => lambda { |_row, col, _ev| ZNaming.sick(col == 2 ? "SLOWPOKE" : "PSYDUCK") },
      "velas" => lambda { |_row, col, _ev| col == 1 ? :zn_candle_lit : :zn_candle_out },
      "rotomgym" => lambda { |row, _col, _ev| row == 4 ? :zn_regent_on : :zn_regent_off },
      "flecha" => lambda { |row, _col, ev| row == 4 ? :zn_note : ZNaming.glint(ev) }
    }

    # Pokemon on sheets that no number names, by how the file name begins: the species' constant.
    SPECIES = [
      ["gogoat", "GOGOAT"], ["floette", "FLOETTE"], ["snorlax", "SNORLAX"], ["zygarde", "ZYGARDE"],
      ["xerneas", "XERNEAS"], ["yveltal", "YVELTAL"], ["blastoise", "BLASTOISE"], ["magearna", "MAGEARNA"],
      ["volcanion", "VOLCANION"], ["pyroar", "PYROAR"], ["dino1", "TYRANTRUM"], ["dino2", "AURORUS"],
      ["pisauvas", "TSAREENA"], ["lumitosk", "AURETOSK"], ["sharpedo", "SHARPEDO"]
    ]

    # The editor names of the sparkles over a mission board and over a cooking pot.
    BOARD_GLINT = /\Atablon/i
    POT_GLINT = /\Aolla/i
    # The common event a mission board calls ("Tablon Misiones").
    MISSION_BOARD = 51
    # The call that relearns moves.
    RELEARN_RE = /\bpbRelearnMoveScreen\b/
    # Whoever speaks first on a page, as every line paints them: in bold, the colon in or after it.
    SPEAKER_BOLD_RE = /\A(?:\\[a-z]+\[\d+\])*<b>([^<>:]{2,30})(?::\s*<\/b>|<\/b>\s*:)/i
    # The player's dark double at the Torre Oscura, on a copy of each of their own sheets.
    DOUBLE_RE = /\Atrchar00\d_5\z/i

    # The soldiers of the Batalla de Kalos, drawn beside one, two or three stars by the advantage beating them gives.
    STARRED_RE = /\Acarabinera?est\z/

    @labels = {}

    # The sheet's file name in lower case, less its folder.
    def self.sheet_key(sheet)
      PokeAccess::Util.utf8(sheet.to_s).sub(/\A.*\//, "").downcase
    end

    # What a sheet draws, as [kind, label], kept per sheet: :species, :thing, :character or :person; nil for one of no
    # table here.
    def self.drawn(sheet)
      key = sheet_key(sheet)
      @labels[key] = look_up(key) unless @labels.key?(key)
      @labels[key]
    end

    # The tables' answer for a sheet's key.
    def self.look_up(key)
      return nil if key.empty?
      thing = THINGS[key] || THINGS[key.sub(/\d+\z/, "")]
      return [:thing, thing] if thing
      return [:character, SHARED[key]] if SHARED.key?(key)
      [[:species, SPECIES], [:character, CHARACTERS], [:person, PEOPLE]].each do |kind, table|
        hit = table.find { |head, _l| key.index(head) == 0 }
        return [kind, hit[1]] if hit
      end
      nil
    end

    # A label as said: a text key through i18n, a name as the running build paints it, two names as both.
    def self.said(label)
      return PokeAccess::I18n.t(label) if label.is_a?(Symbol)
      return PokeAccess::Routes::Text.and_list(label.map { |name| said(name) }) if label.is_a?(Array)
      PokeAccess::GameLang.pick({ :es => label, :fr => FRENCH[label] || label, :en => ENGLISH[label] || label }, :es)
    end

    # Who rides the Gogoat of the sheet of the king's court, by its frame: the queen facing down or left, the king right
    # or in the second column of the last row, whose first is the priestess.
    def self.rider(row, col)
      return "Malva" if row == 2 || row == 4
      row == 8 && col != 1 ? "Drácena" : "Malvo"
    end

    # The Pokemon a sheet shows, as the game names it: by its number (one drawn high carries "_altura") or by SPECIES;
    # nil for any other sheet.
    def self.species(sheet)
      number = sheet.to_s.sub(/_altura\z/, "")
      found = PokeAccess::Locator.sprite_species(number)
      return found if found
      kind, const = drawn(sheet)
      kind == :species ? mon(const) : nil
    end

    # A species' name by its constant, or nil when the game has none by it.
    def self.mon(const)
      key = PokeAccess::Locator.species_key(const)
      name = key ? PokeAccess::Data.species_name(key).to_s : ""
      name.empty? ? nil : name
    end

    # A Pokemon drawn ill.
    def self.sick(const)
      PokeAccess::I18n.t(:zn_sick, :name => mon(const))
    end

    # Who or what stands on a sheet, in place of the words of its file name; nil for a sheet of no table here.
    def self.sheet_name(ev, sheet)
      return PokeAccess::Locator.battle_class(ev) || PokeAccess::I18n.t(:zn_double) if sheet.to_s =~ DOUBLE_RE
      mon = species(sheet)
      return mon if mon
      kind, label = drawn(sheet)
      return nil if kind.nil?
      label = framed(ev, label)
      return said(label) if kind == :thing
      talks = speaker(ev)
      return PokeAccess::I18n.t(:msg_speaker_unknown) if talks == :unknown
      who = kind == :character || talks.nil? || character?(talks) ? said(label) : talks
      sheet_key(sheet) =~ STARRED_RE ? PokeAccess::I18n.t(:zn_starred, :who => who, :n => frame(ev)[1] + 1) : who
    end

    # The frame an event's live page draws, as [row, column]: the facing that shows the row, and the pattern.
    def self.frame(ev)
      graphic = (PokeAccess.ivar(ev, :@page).graphic rescue nil)
      [(graphic.direction rescue 2), (graphic.pattern rescue 0)]
    end

    # A label, by the frame of the live page where the sheet draws something else in each.
    def self.framed(ev, label)
      return label unless label.respond_to?(:call)
      row, col = frame(ev)
      label.call(row, col, ev)
    end

    # The speaker the live page's first message paints, :unknown for one the game hides ("???"), nil for a message with
    # none and for the player's own.
    def self.speaker(ev)
      list = PokeAccess.ivar(ev, :@list)
      first = list.is_a?(Array) ? list.find { |c| c.code == 101 } : nil
      return nil unless first && painted_line(first.parameters[0].to_s) =~ SPEAKER_BOLD_RE
      name = $1.strip
      return :unknown if name =~ /\A\?+\z/
      name.empty? || name.include?("\\") ? nil : name
    end

    # A line of the map's text in the language the build runs in, as its message box puts it.
    def self.painted_line(raw)
      PokeAccess::Util.utf8((_MAPINTL($game_map.map_id, raw) rescue raw).to_s)
    end

    # Whether a painted speaker is one of the characters, who may speak first on someone else's page.
    def self.character?(name)
      CHARACTERS.any? { |_head, who| who.is_a?(String) && [who, said(who)].any? { |n| name.include?(n) } }
    end

    # What a sparkle marks, by its editor name: a mission board, a pot, or nothing the sparkle tells.
    def self.glint(ev)
      return :zn_board_glint if ev.name.to_s =~ BOARD_GLINT
      ev.name.to_s =~ POT_GLINT ? :zn_pot : :zn_glint
    end

    # The name of an event: of one with no sheet, what the core would not tell or would give away (unseen_name); of one
    # the core names by what it does (left_to_core?), nil; else what its sheet draws, after the service it gives, whatever
    # the editor called it.
    def self.event_name(ev)
      sheet = ev.character_name.to_s
      return unseen_name(ev) if sheet.empty?
      return nil if left_to_core?(ev)
      who = sheet_name(ev, sheet)
      return who if who.nil? || sheet =~ /\Aenfermera/i
      role = service(ev, sheet)
      return who if role.nil?
      return PokeAccess::I18n.t(role) if role == :loc_shopkeeper && [:person, :thing].include?((drawn(sheet) || [])[0])
      PokeAccess::I18n.t(:zn_service, :role => PokeAccess::I18n.t(role), :who => who)
    end

    # Whether the core tells an event by what it does: a puzzle's piece, a way through or a shut door, what the lens
    # turns but for what it shows now, a hazard, a field obstacle, an item, a lever or a chest, a trainer named for their
    # sight.
    def self.left_to_core?(ev)
      locator = PokeAccess::Locator
      return true if PokeAccess::Puzzles.piece_name(ev) || locator.transfer_event?(ev) || locator.locked_door?(ev)
      return !PokeAccess::World::Lens.shows?(ev) if locator.lens_tile?(ev)
      return true if locator.hazard?(ev) || locator.fieldmove_label(ev)
      return true if locator.item_ball?(ev) || locator.lever?(ev) || locator.container?(ev)
      return true if locator.trainer_named?(locator.own_name(ev))
      locator.gives_item?(PokeAccess.ivar(ev, :@list)) && !locator.live_talks?(ev)
    end

    # The name of an event with no sheet: a mission board, and a thing that asks something before it hands over an item,
    # which is no item to a sighted player; nil for any other.
    def self.unseen_name(ev)
      return PokeAccess::I18n.t(:zn_mission_board) if mission_board?(ev)
      asks_first?(ev) && !PokeAccess::Locator.transfer_event?(ev) ? PokeAccess::I18n.t(:loc_object) : nil
    end

    # Whether the live page offers a choice before the first script that hands over an item.
    def self.asks_first?(ev)
      list = PokeAccess.ivar(ev, :@list)
      return false unless list.is_a?(Array)
      ask = list.index { |c| c.code == 102 }
      gift = list.index { |c| c.code == 355 && c.parameters[0].to_s =~ PokeAccess::Locator::ITEM_GIFT_RE }
      ask && gift && ask < gift ? true : false
    end

    # The service an event gives, as a text key, or nil: the PC, moves taught again, healing, a shop.
    def self.service(ev, sheet)
      locator = PokeAccess::Locator
      return :loc_pc if locator.pc_event?(ev)
      return :ib_move_relearner if locator.script_call_find(ev) { |s| s =~ RELEARN_RE }
      return :loc_healing_attendant if locator.healing_attendant?(ev)
      locator.shop_event?(ev) ? :loc_shopkeeper : nil
    end

    # True for the board of a Pokemon Center whose page lists the pending missions.
    def self.mission_board?(ev)
      list = PokeAccess.ivar(ev, :@list)
      list.is_a?(Array) && list.any? { |c| c.code == 117 && c.parameters[0] == MISSION_BOARD }
    end

    # True for an event that shows a thing.
    def self.thing?(ev)
      kind, = drawn(ev.character_name)
      kind == :thing
    end

    # True for the glow of a window or a lamp, drawn over the map with nothing to do.
    def self.glow?(ev)
      sheet_key(ev.character_name).sub(/\d+\z/, "") == "luz" && !PokeAccess::Locator.has_commands?(ev)
    end
  end
end

PokeAccess::Game.define("pokemon_z") do
  event_name { |ev| PokeAccess::ZNaming.event_name(ev) }
  event_category(:objects) { |ev| PokeAccess::ZNaming.thing?(ev) && !PokeAccess::Locator.transfer_event?(ev) }
  event_hidden { |ev| PokeAccess::ZNaming.glow?(ev) }

  # Single events: the vessels on their own sheet, the beds a sparkle marks, whose sleep lands elsewhere on the map, the
  # sparkle over the clothes of the Laboratorio Flare, the flower that hides an item, the Rey de los Acertijos's effigy,
  # unseen events whose editor name gives away what they hold, and the tiles that stand for the big sprite of a Pokemon
  # beside them.
  name_event(:zn_vase, :sprite => "objetosVarios", :category => :objects)
  [[227, 1], [261, 19], [345, 34]].each { |map, event| name_event(:zn_bed, :map => map, :event => event) }
  name_event(:zn_glint, :map => 5, :event => 18)
  name_event(:zn_flower, :map => 192, :event => [4, 18, 19, 20, 21], :sprite => "")
  name_event(:zn_effigy, :map => 123, :event => [3, 4])
  [[42, 29], [244, 7], [284, 11], [407, 12], [407, 15], [407, 16]].each do |map, event|
    name_event(:loc_object, :map => map, :event => event, :sprite => "")
  end
  name_event(:loc_object, :map => 14, :event => 24)
  name_event(lambda { PokeAccess::ZNaming.mon("MAGEARNA") }, :map => 93, :event => 45)
  name_event(lambda { PokeAccess::ZNaming.mon("BLASTOISE") }, :map => 316, :event => 44)

  # Events drawn by the map's own tiles, whose text core takes for a sign's: people at a counter, on a coach or in a cell,
  # doors that ask for a key until they lead on, statues, paintings, exhibits and single things.
  locator = PokeAccess::Locator
  live = lambda { |ev| locator.has_commands?(ev) && !locator.transfer_event?(ev) }
  [[:zn_coachman, 3, [4], :people], [:zn_coachman, 504, [2], :people], [:zn_boatman, 3, [41], :people],
   [lambda { PokeAccess::ZNaming.said("Dendro") }, 130, [4], :people], [:loc_healing_attendant, 360, [3], :people],
   [:loc_person, 265, [15], :people], [:zn_cell, 226, [22, 32, 43], :objects], [:zn_game_stall, 360, [12], :objects],
   [:loc_sign_locked, 26, [9], :objects], [:loc_sign_locked, 157, [7], :objects], [:loc_sign_locked, 263, [17], :objects],
   [:loc_sign_locked, 266, [35], :objects], [:loc_sign_locked, 374, [25], :objects], [:loc_sign_locked, 375, [14], :objects],
   [:loc_sign_locked, 380, [43], :objects], [:loc_sign_locked, 430, [14], :objects], [:zn_gate, 183, [13, 19], :objects],
   [:zn_statue, 2, [23], :objects], [:zn_statue, 24, [55], :objects], [:zn_statue, 56, [20], :objects],
   [:zn_statue, 110, [29], :objects], [:zn_statue, 157, [9], :objects], [:zn_statue, 261, [22], :objects],
   [:zn_painting, 184, 17..64, :objects], [:zn_painting, 352, 1..20, :objects],
   [:zn_exhibit, 290, 40..44, :objects], [:zn_well, 9, [36], :objects], [:zn_tank, 5, [25], :objects],
   [:zn_box, 156, [45], :objects], [:zn_coffin, 120, [4], :objects], [:zn_coffin, 325, [4], :objects],
   [:zn_campfire, 231, [10], :objects], [:zn_vase, 397, [9], :objects], [:zn_brambles, 298, [12], :objects],
   [:lo_climb_wall, 222, [5], :objects], [:lo_climb_wall, 223, [11], :objects],
   [lambda { PokeAccess::ZNaming.mon("SNORLAX") }, 41, [10, 11, 12, 24], :objects],
   [lambda { PokeAccess::ZNaming.mon("SNORLAX") }, 258, [23], :objects]].each do |label, map, events, kind|
    name_event(label, :map => map, :event => events, :sprite => "", :when => live, :category => kind)
  end
  [[:ship_valve1, 144, 6], [:ship_valve2, 145, 3], [:ship_crank_red, 145, 71..73], [:ship_crank_green, 145, 74..76],
   [:ship_crank_blue, 145, 77]].each { |key, map, events| name_event(key, :map => map, :event => events) }
end
