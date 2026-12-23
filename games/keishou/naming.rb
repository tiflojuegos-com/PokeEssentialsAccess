# Keishou's events, said by the locator as the game shows them rather than by what its editor calls them: a Pokemon by the
# species its sheet draws, a clan's member by the class their battles name them by, the two rivals by the names the player
# gave them, a treasure chest by its state and never by what it holds; and what the game's scripts move the player from that
# is no door (a bed, a shrine, a socket, a scene) kept out of the exits.
module PokeAccess
  module KeishouNaming
    # The sheets of the clans' members and of the Lord's guards, by the trainer class their battles fight as.
    CLASS_SHEETS = { "trchar182" => :KURAI_M, "trchar183" => :KURAI_F, "trchar184" => :NETSU_M, "trchar185" => :NETSU_F,
                     "trchar186" => :MIZU_M, "trchar187" => :MIZU_F, "trchar188" => :KUSA_M, "trchar189" => :KUSA_F,
                     "trchar193" => :KENSHI_M, "trchar194" => :KENSHI_F, "trchar202" => :KENSHI_M, "trchar203" => :KENSHI_F,
                     "trchar204" => :YUKI_M, "trchar205" => :YUKI_F }
    # The editor names on those sheets that say who someone is: the high members' own, and what a trader deals in.
    OWN_NAMES = /\A(?:Ichiro|Jiro|Saburo|Shiro|Goro|Rokuro|Shichiro|Hachiro|Dynite Ore Trader)\z/
    # The sheets of the two rivals and the variables that keep the names the player gave them, and the map each one's
    # mother lives on.
    RIVALS = { "trainer_RIVAL1" => 12, "trainer_RIVAL2" => 27 }
    MOTHERS = { 80 => 12, 375 => 27 }
    # Characters seen before a scene of theirs gives their name, as [map, event]: Nami, Minato, Orochi (twice), Sorano,
    # Chiyoko, Sakushi and Hanako.
    UNKNOWN = [[88, 2], [94, 18], [102, 38], [201, 2], [134, 7], [155, 2], [386, 11], [386, 14]]
    # Those who already speak before that scene, by [map, event], with the event of the map that plays it: Minoru and Masao.
    INTRODUCED_BY = { [122, 17] => 16, [124, 3] => 5 }
    # What the sheets of townsfolk draw that the set "NPC 01" to "NPC 88" (Locator::REDRAWN_CROWD) does not hold, by the
    # word for it.
    LOOKS = {
      :loc_look_guard => ["NPC 01_2"], :loc_look_boy => %w[trchar006], :loc_look_old_man => %w[trchar059_3],
      :loc_look_man => %w[trchar015 trchar017 trchar027 trchar031 trchar034 trchar043 trchar044 trchar045 trchar052
                          trchar132 trchar134 trchar141 trchar151 trchar168],
      :loc_look_woman => %w[trchar037 trchar042 trchar087 trchar133], :loc_look_old_woman => %w[trchar060_4]
    }
    # Editor names that say what an event is for and not what the player sees.
    FILLER = /\A(?:Counter|Sign|Door|Pokeballs|Feather|Hint_FastSpeed|Trade - Advanced|Trade NPC|SmithDoor|MarketDoor)\z/
    DOOR = /\A(?:SmithDoor|MarketDoor)\z/
    # Names the editor tells apart with a number or a full stop.
    TAGGED = /\A(Gem Seller|Mei)(?: \d|\.)\z/
    # The sheets of the Pokemon on the map: a species' constant after a family's mark, or alone.
    POKEMON_SHEET = /\A(?:pkmn|STELLAR)_\w+\z|\A[A-Z]{4,}(?:_\d+|f?E|m?A)?\z/
    STELLAR = /\ASTELLAR_(\w+)\z/
    # What someone calls themselves in their own lines, a trader and a TM master.
    CALLED = /\b(?:[Mm]y\s+name\s+is|I'm|I\s+am)\s+((?:Mr\.\s+)?[A-Z][a-z]+)\b/
    TM_MASTER = /\bI\s+am\s+the\s+([A-Z][a-z]+\s+Type\s+TM\s+Master)\b/
    # What the craftsmen the editor left unnamed say they are ("I am the Relic Copper Smith"), or their name.
    ROLE = /\b(?:I\s+am\s+the|[Mm]y\s+name\s+is)\s+((?:Mr\.\s+)?[A-Z][^\s.,!?]*(?:\s+[A-Z][^\s.,!?]*)*)/
    # The openings of the texts that tell a chest, a bed, a shrine, the springs of Kazan Mountain, the statues of Miraijima
    # that are no statue and a socket with nothing in it.
    CHEST = /\AThe treasure chest\b/
    BED = /\ADo you want to take a nap\?/
    SHRINE = /\A(?:It's the ([A-Z][a-z]+ Shrine)|A secluded shrine)/
    SPRING = /\AYou rest at the cold spring\b/
    STATUE = /\AAn old statue\b/
    SOCKET = /\A(?:A mysterious empty|An ancient|An empty|The) socket\b/
    CHEST_OPEN = "CHEST_opened"
    HOLE = "HyperspaceHole"
    DARK_EYE = "DARKRAI_EYE"
    # What the map's own events are called where their sheet and their editor name say it, whatever their page.
    THINGS = [["Object mushroom_harvest", nil, :ks_mushroom_picked], ["Object mushroom", nil, :ks_mushroom],
              ["Object feather", nil, :ks_feather], ["Object smooth rock", "Dirt", :ks_sandy_rock],
              ["Object rock2Kazan", nil, :ks_gold_rock], ["Object rock2", "SmashRockGold", :ks_gold_rock],
              ["Object tree 2", "HoneyTree", :ks_honey_tree], ["", "Tile puzzles", :ks_tile_puzzle]]
    # A raid den's sheet, and what each of its rows draws over the den: nothing, or the beam of what waits in it.
    DEN = "Object raid den"
    BEAMS = { 2 => :ks_den_empty, 4 => :ks_den_red, 6 => :ks_den_blue, 8 => :ks_den_purple }

    # The words of an event's live page, codes out and on one line.
    def self.words(ev)
      PokeAccess.clean(PokeAccess::Locator.live_text(ev)).gsub(/\s+/, " ").strip
    end

    # An editor name less FILLER and what TAGGED ones add, and less a species that the event's sheet does not draw: what
    # a Pokemon leaves, holds or is disguised as.
    def self.own_name(name, ev)
      return "" if name =~ FILLER || meteor?(name)
      return $1 if name =~ TAGGED
      sheet = ev.character_name.to_s
      return name if sheet == HOLE || sheet =~ POKEMON_SHEET || (ev.tile_id.to_i > 0 && name == "Snorlax")
      return name unless sheet.empty? || sheet =~ PokeAccess::Locator::OBJECT_SPRITE_RE
      PokeAccess::Locator.species_key(name.delete(" ").upcase) ? "" : name
    end

    # Whether an editor name is one of the meteors', which tell the form each gives Deoxys, or Rotom's crystals'.
    def self.meteor?(name)
      name =~ / meteor\z/ ? true : false
    end

    # The name for an event, or nil to leave it to the core.
    def self.name(ev)
      loc = PokeAccess::Locator
      return nil if PokeAccess::Puzzles.piece_name(ev) || loc.transfer_event?(ev)
      thing(ev) || pokemon(ev) || person(ev)
    end

    # The name of a thing of the map, by its sheet, its editor name or its text, or nil.
    def self.thing(ev)
      sheet = ev.character_name.to_s
      own = ev.name.to_s
      hit = THINGS.find { |s, n, _k| s == sheet && (n.nil? || n == own) }
      key = hit ? hit[2] : nil
      key = :ks_hyperspace_hole if sheet == HOLE
      key = words(ev) =~ /\bcrystal\b/ ? :ks_crystal : :ks_meteor if meteor?(own)
      return PokeAccess::I18n.t(key) if key
      return PokeAccess::I18n.t(PokeAccess::Locator.said_label(:loc_headbutt_tree)) if own == "HeadbuttTree"
      return PokeAccess::I18n.t(:loc_exit) if own =~ DOOR && !PokeAccess::Locator.locked_door?(ev)
      return chest(true) if sheet == CHEST_OPEN
      return raid_den(ev) if sheet == DEN
      sheet.empty? ? told_thing(ev) : nil
    end

    # A raid den's name and the beam drawn over it (RaidDenSprite turns its event by what the den holds).
    def self.raid_den(ev)
      beam = BEAMS[ev.direction]
      [PokeAccess::I18n.t(:ks_raid_den), beam && PokeAccess::I18n.t(beam)].compact.join(", ")
    end

    # A treasure chest's name and whether it is open.
    def self.chest(open)
      "#{PokeAccess::I18n.t(:loc_chest)}, #{PokeAccess::I18n.t(open ? :loc_container_open : :loc_container_closed)}"
    end

    # What a thing with no sheet of its own is by the words of its live page, or nil.
    def self.told_thing(ev)
      text = words(ev)
      return chest(text =~ /\bis empty\b/ ? true : false) if text =~ CHEST
      return PokeAccess::I18n.t(:ks_bed) if text =~ BED
      return PokeAccess::I18n.t(:ks_cold_spring) if text =~ SPRING
      return PokeAccess::I18n.t(:ks_old_statue) if text =~ STATUE
      return PokeAccess::I18n.t(:ks_empty_socket) if text =~ SOCKET
      return $1 || PokeAccess::I18n.t(:ks_shrine) if text =~ SHRINE
      ev.name.to_s == "Relic Stone" ? PokeAccess::I18n.t(:ks_shrine) : nil
    end

    # A Pokemon's name by the species its sheet draws, a Stellar one with that type, or nil; an editor name that tells more
    # of it than the species ("AlolanSandslash") stays.
    def self.pokemon(ev)
      sheet = ev.character_name.to_s
      return nil unless sheet =~ POKEMON_SHEET
      stellar = sheet =~ STELLAR ? $1 : nil
      species = PokeAccess::Locator.sprite_species_named(stellar || sheet) || species_named(sheet)
      return nil unless species
      return "#{species}, #{PokeAccess::Data.type_name(:STELLAR)}" if stellar
      ev.name.to_s =~ /\AAlolan/ ? nil : species
    end

    # The species of a sheet named by a constant with small letters in it (NIDORANfE), or nil.
    def self.species_named(sheet)
      key = PokeAccess::Locator.species_key(sheet)
      key && PokeAccess::Data.species_name(key)
    end

    # Someone's name: a rival's, their mothers', a TM master's by the type they say, a trader's by the name they give, a
    # speaker's own, or the class their sheet shows; nil for anyone else, for a trainer named for their sight alone and
    # for an event that shows nobody (what starts a scene).
    def self.person(ev)
      sheet = ev.character_name.to_s
      return nil if sheet.empty? || !PokeAccess::Locator.visible?(ev)
      own = ev.name.to_s
      return named_by_player(RIVALS[sheet]) if RIVALS[sheet]
      return mother(ev) if own =~ /'s Mum\z/
      return called(ev, TM_MASTER) if own.strip == "TMMaster"
      return called(ev, CALLED) || clan(ev, sheet) if own == "Trade - Advanced"
      return PokeAccess::I18n.t(:ks_trader) if own == "Trade NPC"
      clan(ev, sheet) || class_word(own) || (PokeAccess::Locator.placeholder_name?(PokeAccess::Locator.own_name(ev)) ? called(ev, ROLE) : nil)
    end

    # The game's own words for a trainer class the editor named someone by in one word ("Birdkeeper", "PokemonRangerF"),
    # or nil.
    def self.class_word(own)
      return nil if own =~ /\s/
      PokeAccess::Locator.trainer_class_name(own.sub(/([a-z])([MF])\z/, '\\1_\\2').upcase)
    end

    # The name kept in a game variable, or nil before the player gives it.
    def self.named_by_player(var)
      name = PokeAccess.clean($game_variables[var].to_s)
      name.empty? || name == "0" ? nil : name
    end

    # The mother of the rival whose house this is, or nil without their name.
    def self.mother(ev)
      var = MOTHERS[PokeAccess.ivar(ev, :@map_id) || $game_map.map_id]
      name = var && named_by_player(var)
      name && PokeAccess::I18n.t(:ks_mother_of, :name => name)
    end

    # What someone calls themselves on any of their pages, as a pattern takes it, or nil.
    def self.called(ev, pattern)
      PokeAccess::Locator.event_command_lists(ev).each do |list|
        said = PokeAccess::Locator.list_texts(list).join(" ").gsub(PokeAccess::Locator::TEXT_CODE_RE, " ")
        return $1.gsub(/\s+/, " ") if said =~ pattern
      end
      nil
    end

    # The class a clan's or a guard's sheet shows, but for someone named, by the editor or by their own line; nil for any
    # other sheet and for a trainer the core names.
    def self.clan(ev, sheet)
      type = CLASS_SHEETS[sheet]
      loc = PokeAccess::Locator
      own = loc.own_name(ev)
      return nil if type.nil? || own =~ OWN_NAMES || loc.trainer_named?(own)
      loc.text_speaker(ev) || loc.trainer_class_name(type)
    end

    # Whether the scene in which someone of INTRODUCED_BY gives their name is still to play.
    def self.unintroduced?(map, scene)
      !$game_self_switches[[map, scene, "A"]]
    end

    # Whether an event is a thing though its sheet is no object's: an open chest, a hole in space.
    def self.thing_sheet?(ev)
      [CHEST_OPEN, HOLE, DARK_EYE].include?(ev.character_name.to_s)
    end

    # Whether an event that transfers the player is no door: one used with the action key with no doorway drawn, which asks
    # first (a bed, a shrine, a socket), one that sees the player and moves them on this same map (a scene), and the eyes of
    # The Nightmare. A puzzle's unseen piece stays where it was listed.
    def self.no_door?(ev)
      sheet = ev.character_name.to_s
      return true if sheet == DARK_EYE
      return false if sheet.empty? && PokeAccess::Puzzles.piece_name(ev)
      trigger = PokeAccess.ivar_i(ev, :@trigger)
      return sheet.empty? if trigger == 0
      return false unless trigger == 2
      to = PokeAccess::Locator.transfer_command_dest(ev)
      !to.nil? && to == $game_map.map_id
    end

    # Whether nothing shows of an event that the locator would still offer: two leftovers with no sheet, and the trainers who
    # leave after their battle, whose last page keeps a line for the action key.
    def self.unseen?(ev)
      return true if [[15, 23], [376, 26]].include?([$game_map.map_id, ev.id])
      ev.character_name.to_s.empty? && ev.tile_id.to_i == 0 && PokeAccess::Locator.trainer_named?(PokeAccess::Locator.own_name(ev))
    end

    # The map behind a door drawn on the map whose live page, looked at from below, only says that it is locked, or nil.
    def self.locked_to(ev)
      return nil unless PokeAccess::Locator.doorway_sprite?(ev.character_name.to_s) && PokeAccess.ivar_i(ev, :@trigger) == 1
      list = PokeAccess.ivar(ev, :@list)
      return nil unless PokeAccess::Locator.list_texts(list).any? { |s| s =~ /\bdoor is locked\b/ }
      out = PokeAccess::EventPages.outcome(ev, 8)
      out && out.transfer.nil? && !out.maybe_transfer ? PokeAccess::Locator.transfer_command_dest(ev) : nil
    end
  end
end

PokeAccess::Game.define("keishou") do
  PokeAccess::KeishouNaming::LOOKS.each { |word, sheets| sheets.each { |sheet| sheet_names(sheet => word) } }
  stock_crowd(:set => :redrawn)
  name_event("Akane", :sprite => "trchar195")
  name_event("Masao", :sprite => "trchar190")
  name_event("Takeru", :sprite => "trchar207")
  name_event("Yukino", :sprite => "trchar162_2")
  name_event(lambda { PokeAccess::Data.item_id(:WELLSPRINGMASK)[1] }, :map => 145, :event => 10)
  name_event(lambda { PokeAccess::Data.item_id(:CORNERSTONEMASK)[1] }, :map => 165, :event => 34)
  PokeAccess::KeishouNaming::UNKNOWN.each do |map, id|
    name_event(:loc_person, :map => map, :event => id, :when => lambda { |ev| !PokeAccess::Locator.live_talks?(ev) })
  end
  PokeAccess::KeishouNaming::INTRODUCED_BY.each do |(map, id), scene|
    name_event(:loc_person, :map => map, :event => id,
               :when => lambda { |_ev| PokeAccess::KeishouNaming.unintroduced?(map, scene) })
  end
  name_event(:pty_egg, :sprite => "Object egg")
  name_event("Orochi", :map => 240, :event => 4, :sprite => "trchar214")
  name_event(:ks_shrine, :map => 268, :event => 7)
  name_event("Gem Buyer", :map => 380, :event => 29)
  name_event("Mushroom Mama", :map => 15, :event => 36)
  name_event(:ks_incense, :map => 183, :event => 53, :sprite => "")
  name_event(:ks_old_socket, :map => 201, :event => 10)
  name_event(:ks_weird_statue, :map => 122, :event => 14, :sprite => "pkmn_DARMANITAN_Zen")
  name_event(:ks_o_seal, :map => 253, :event => 7)
  event_name do |ev|
    to = PokeAccess::KeishouNaming.locked_to(ev)
    to ? PokeAccess::I18n.t(:loc_locked_exit_to, :map => PokeAccess::Locator.map_name(to)) : PokeAccess::KeishouNaming.name(ev)
  end
  event_category(:objects) { |ev| PokeAccess::KeishouNaming.thing_sheet?(ev) }
  event_hidden { |ev| PokeAccess::KeishouNaming.unseen?(ev) }
  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::KeishouNaming.own_name(original.call, args[0])
  end
  override("PokeAccess::Locator", :transfer_event?) do |_mod, original, args|
    original.call && !PokeAccess::KeishouNaming.no_door?(args[0])
  end
end
