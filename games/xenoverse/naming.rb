module PokeAccess
  # Xenoverse's names for maps, for who and what stands on them, for what its chests hold and for its Pokemon Centers, from
  # the game's own data: its editor names are the makers' notes in Italian (NOTES) and its sheets say what they show
  # (XenoverseSheets). By sheet, Darkhole Island's Lapras (the event of maps 236 and 665 whose whole name is the editor
  # note NoShadow, which the editor name guard reads as none) as injured until its potion heals it.
  module XenoverseNaming
    # A literal fbNewMugshot(name, portrait, ...) call: its name and portrait path. Event Ruby is never evaluated.
    MUGSHOT_GAP = /(?:\s|\\\r?\n)*/
    MUGSHOT = /\A\s*fbNewMugshot#{MUGSHOT_GAP}\(#{MUGSHOT_GAP}(["'])([^"'\\#\r\n]+)\1#{MUGSHOT_GAP},#{MUGSHOT_GAP}(["'])([^"'\\#\r\n]+)\3#{MUGSHOT_GAP},/

    # The name a portrait goes by while the game hides whose it is.
    HIDDEN_NAME = /\A\?+\z/

    # Overworld sheets whose portrait has another file name, by sheet: the portrait path the events pair with it.
    PORTRAIT_ALIASES = {
      "capopalestra1" => "ludopoli/danilo",
      "anziano + naso" => "ludopoli/vecchio",
      "scienziato" => "allenatori/professore",
      "montanarofuga" => "allenatori/esploratorefune"
    }

    # The editor names that are the makers' notes on an event, in lower case: they name no one to the player.
    NOTES = ["mercante", "cassa", "cavaliere", "cavaliere2", "cavaliere2_pedana", "scambio", "papà", "mamma", "padre",
             "figlio", "fiaccola", "pulsante", "tizio palestra", "capitano", "marinaio", "pescivendolo", "pescatore",
             "vecchio", "donna", "bimba", "ragazza", "scienziato", "soldato", "maggiordomo", "giullare", "pigliamosche",
             "infermiera", "infermiera1", "infermieraprincipale", "recluta1", "recluta2", "recluta3", "recluta 2",
             "rivale", "deejay", "boss", "fuga", "ss", "who", "credits", "salto", "crack", "cartello1", "pc di",
             "aggiornamentomappa", "joltikx", "galvantulax", "galvantula1", "galvantula2", "galvantula3", "pidove",
             "ditto1", "ditto2", "gengar", "gengarx", "mew", "magnemite", "magnemite2", "trishout", "scaleon", "sabolt",
             "smeargle", "pelipper", "decidueye", "fossilcosmo", "chirofossile", "kay", "ezio", "aster", "azzurra",
             "arturo", "michela", "crisante", "cristalia", "sezu", "versil", "oleandro", "chua", "ruta", "ruta2",
             "victor", "trey", "hol", "jackson", "rika", "luca", "nadir", "valentina", "maidtorneon", "movetutor1",
             "movetutor2", "movetutor3", "topp"]

    # The sheets of a chest or an item box, which open on their second graphic. "Close" is the box a ninja hides in.
    CHESTS = %w[closeopen closeopen2 closeopen_mt close armaturafausta armaturainfausta]
    # The letters under the bulbs of El Purgatorio's password board, by its Italian and English sheets, facing and column.
    BULBS = { "led" => { 2 => "AMRN", 4 => "TOPL", 6 => "IAAA", 8 => "ZOQ" },
              "ledeng" => { 2 => "ACRC", 4 => "TEKU", 6 => "IETA", 8 => "YOT" } }
    # The sheet of a bin with something in it.
    BIN = "cestini"
    # A script call that hands over a literal item, capturing it.
    GIFT = /\A\s*(?:Kernel\.)?pb(?:ReceiveItem|ItemBall|ReceiveItemPop)\(\s*(?:(?:::)?PBItems::|:)([A-Z][A-Z0-9_]*)\s*(?:,\s*\d+\s*)?\)/
    # Who sells or heals and is better known by what they are than by their name.
    TRADES = %w[mercante mercantealola mamma]
    # A nurse page's first command, pbSetPokemonCenter on its own.
    CENTER_START = /\A\s*(?:Kernel\.)?pbSetPokemonCenter(?:\(\s*\))?\s*\z/

    # The item an event's live page hands over, of those a sighted player takes for a pickup: a closed chest, a glint on
    # the ground or a spot with no sprite, and no one who talks. Read from the one literal the page tests or gives, or nil.
    def self.gift_name(locator, event)
      return nil unless PokeAccess::Config.name_items && locator.placeholder_name?(locator.own_name(event))
      sheet = sprite_key(event.character_name)
      return nil unless sheet.empty? || CHESTS.include?(sheet) || PokeAccess::XenoverseSheets::INDEX[sheet] == [:things, :xv_glint]
      return nil if opened?(event) || (!sheet.empty? && locator.live_talks?(event) && !glint_note?(locator, event))
      ids = gifts(PokeAccess.ivar(event, :@list))
      return nil unless ids.length == 1
      name = PokeAccess::Data.item_id(ids[0])[1]
      name.is_a?(String) && !name.empty? ? name : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether what an event says is only the note under a glint, which no one speaks.
    def self.glint_note?(locator, event)
      PokeAccess::XenoverseSheets::INDEX[sprite_key(event.character_name)] == [:things, :xv_glint] &&
        locator.script_calls(PokeAccess.ivar(event, :@list)).none? { |script| script =~ /\A\s*fbNewMugshot\b/ }
    end

    # The literal items a command list hands over, in its script calls and its script conditions, each once.
    def self.gifts(list)
      ids = []
      (list || []).each do |command|
        script = command.code == 111 && command.parameters[0] == 12 ? command.parameters[1] : nil
        script = command.parameters[0] if command.code == 355
        match = GIFT.match(script.to_s)
        ids.push(match[1]) if match
      end
      ids.uniq
    end

    # True once a chest shows another graphic than its first page's: it stands open.
    def self.opened?(event)
      return false unless CHESTS.include?(sprite_key(event.character_name))
      first = PokeAccess.ivar(event, :@event).pages[0].graphic
      live = PokeAccess.ivar(event, :@page).graphic
      first.pattern != live.pattern || first.direction != live.direction
    end

    # A chest's line: the item it holds while closed, else the word for a chest, and closed or open.
    def self.chest_line(locator, event)
      open = opened?(event)
      item = open ? nil : gift_name(locator, event)
      if item
        return "#{PokeAccess::I18n.t(:loc_object_named, :name => item)}, #{PokeAccess::I18n.t(:loc_object_closed)}"
      end
      "#{PokeAccess::I18n.t(:loc_chest)}, #{PokeAccess::I18n.t(open ? :loc_container_open : :loc_container_closed)}"
    end

    # A sheet or portrait path's file name, lowercase and without extension.
    def self.sprite_key(path)
      path.to_s.tr('\\', '/').split('/').last.to_s.sub(/\.png\z/i, '').downcase
    end

    # True if a portrait is of whoever wears the sheet: by its name, by PORTRAIT_ALIASES, or, for a sheet of townsfolk
    # and for none at all, any portrait but one of a character with a sheet of its own (CAST_PORTRAITS).
    def self.own_portrait?(path, sprite)
      key = sprite_key(sprite)
      portrait = sprite_key(path)
      return true if portrait == key
      normalized = path.to_s.tr('\\', '/').sub(/\.png\z/i, '').downcase
      return true if PORTRAIT_ALIASES[key] == normalized
      kind = PokeAccess::XenoverseSheets.entry(sprite)
      (key.empty? || (kind && [:class, :people].include?(kind[0]))) &&
        !PokeAccess::XenoverseSheets::CAST_PORTRAITS.include?(portrait)
    end

    # True for one of the merchants' chests, a "closeopen" chest whose first page has its merchant fight the player who
    # opens it: told by that page, so it stays one on the second, once the merchant is beaten.
    def self.merchant_chest?(event)
      return false unless sprite_key(event.character_name) == "closeopen"
      first = PokeAccess.ivar(event, :@event).pages[0]
      PokeAccess::Locator.script_calls(first.list).any? { |script| script =~ PokeAccess::EventPages::BATTLE_SCRIPT }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # True if an indoor map holds the game's nurse (center_nurse?): these centers lack HealingSpot metadata.
    def self.pokecenter?(api, map_id)
      return false unless map_id.is_a?(Integer) && map_id > 0
      return false unless api.outdoor?(map_id) == false && api.respond_to?(:pbLoadRxData, true)
      @centers ||= {}
      return @centers[map_id] if @centers.key?(map_id)
      map = api.send(:pbLoadRxData, sprintf("Data/Map%03d", map_id))
      events = map.respond_to?(:events) ? map.events : nil
      return false unless events.is_a?(Hash)
      @centers[map_id] = events.values.any? { |event| center_nurse?(event) }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # True for a one-page, unconditional, action-button "infermiera" event that starts with pbSetPokemonCenter and
    # recovers the whole party.
    def self.center_nurse?(event)
      pages = event.respond_to?(:pages) ? event.pages : nil
      return false unless pages.is_a?(Array) && pages.length == 1
      page = pages[0]
      return false unless page.trigger == 0 && sprite_key(page.graphic.character_name) == "infermiera"
      condition = page.condition
      return false unless [:switch1_valid, :switch2_valid, :variable_valid, :self_switch_valid].all? { |key| condition.send(key) == false }
      return false if [:actor_valid, :item_valid].any? { |key| condition.respond_to?(key) && condition.send(key) }
      list = page.list
      return false unless list.is_a?(Array) && !list.empty?
      first = list[0]
      return false unless first.code == 355 && first.indent == 0 && first.parameters.is_a?(Array)
      return false unless first.parameters.length == 1 && first.parameters[0].is_a?(String) && CENTER_START.match(first.parameters[0])
      return false if list[1] && list[1].code == 655
      list.any? { |command| command.code == 314 && command.parameters == [0] }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # True for whom the player looks for by what they do: a shop's keeper ("Mercante") or who heals and keeps the return
    # point outside a centre ("Mamma").
    def self.service?(event)
      locator = PokeAccess::Locator
      locator.shop_event?(event) || !!locator.script_call_find(event) { |s| s =~ PokeAccess::Locator::CENTER_CALL_RE }
    end

    # Forgets the centers read from the map files, when the world caches reset.
    def self.forget_centers
      @centers = {}
    end

    # What the profile names ahead of core: a chest with a merchant or a ninja in it, never saying what it holds, a bin,
    # who sells or heals and is known by it (TRADES), and with no sprite the townsperson behind a counter whose portrait
    # the page shows. Nil leaves it to core, which asks sheet_name for who it cannot name.
    def self.event_name(event)
      locator = PokeAccess::Locator
      return nil if PokeAccess::Puzzles.piece_name(event) || !locator.placeholder_name?(noted(locator, event))
      sheet = sprite_key(event.character_name)
      return locator.container_name(event, PokeAccess::I18n.t(:loc_chest)) if merchant_chest?(event)
      return "#{PokeAccess::I18n.t(:loc_chest)}, #{PokeAccess::I18n.t(:loc_container_closed)}" if sheet == "close"
      return PokeAccess::I18n.t(:loc_sign_bin) if sheet == BIN
      return PokeAccess::XenoverseSheets.label(sheet) if TRADES.include?(sheet) && service?(event)
      return nil unless sheet.empty? && !locator.transfer_event?(event) && !service?(event)
      braille?(event) ? PokeAccess::I18n.t(:xv_braille) : speaker(event) || lone_speaker(event)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # True for an inscription in braille on a wall, which has no sprite.
    def self.braille?(event)
      PokeAccess::Locator.script_calls(PokeAccess.ivar(event, :@list) || []).any? { |script| script =~ /\bpbDisplayBrailleText\b/ }
    end

    # Who an event with no sprite is when all its page does is speak with one portrait, whoever's: someone drawn by the
    # map's tiles or reached over a counter. A Dimension grunt by the class, as their numbers name no one; nil for one the
    # game hides ("???").
    def self.lone_speaker(event)
      list = PokeAccess.ivar(event, :@list)
      return nil if !list.is_a?(Array) || list.any? { |command| [101, 102].include?(command.code) }
      shown = {}
      PokeAccess::Locator.script_calls(list).each do |script|
        next unless script =~ /\A\s*fbNewMugshot\b/
        match = MUGSHOT.match(script)
        return nil unless match
        shown[match[2]] = sprite_key(match[4])
      end
      return nil unless shown.length == 1
      name, portrait = shown.to_a[0]
      return nil if name =~ HIDDEN_NAME
      portrait =~ /\Adimensionf?\z/ ? PokeAccess::XenoverseSheets.class_name(:TEAMDIMENSION) : translated(name)
    end

    # An event's own name, none for one named for its sight ("Trainer(4)").
    def self.noted(locator, event)
      name = locator.own_name(event)
      locator.trainer_named?(name) ? "" : name
    end

    # Who or what an event with no name of its own is: a chest with its state, the speaker its live page shows, an
    # unknown one where the page opens hiding who its sheet tells (hidden_speaker?), else what its sheet shows; nil leaves it to core.
    def self.sheet_name(event, sheet)
      return chest_line(PokeAccess::Locator, event) if CHESTS.include?(sprite_key(sheet))
      return bulb_line(event, sprite_key(sheet)) if BULBS[sprite_key(sheet)]
      return PokeAccess::I18n.t(:msg_speaker_unknown) if hidden_speaker?(event) && PokeAccess::XenoverseSheets.telling?(sheet, event.direction)
      speaker(event) || PokeAccess::XenoverseSheets.label(sheet, event.direction)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether the first to speak on an event's live page goes by "???", whatever name the page gives them later.
    def self.hidden_speaker?(event)
      opening = PokeAccess::Locator.script_calls(PokeAccess.ivar(event, :@list) || []).find { |s| s =~ /\A\s*fbNewMugshot\b/ }
      match = opening && MUGSHOT.match(opening)
      match ? !!(match[2] =~ HIDDEN_NAME) : false
    end

    # A bulb of El Purgatorio's password board, with the letter painted under it.
    def self.bulb_line(event, sheet)
      graphic = PokeAccess.ivar(event, :@page).graphic
      PokeAccess::I18n.t(:xv_bulb, :letter => BULBS[sheet][graphic.direction].split("")[graphic.pattern])
    end

    # The one speaker an event's live page shows as its own (own_speakers), as the map translates it; nil for none or a
    # name the game hides ("???").
    def self.speaker(event)
      names = own_speakers(event)
      names && names.length == 1 && names[0] !~ HIDDEN_NAME ? translated(names[0]) : nil
    end

    # The names an event's live page gives the portraits that are its own, each once; nil when one is no literal.
    def self.own_speakers(event)
      list = PokeAccess.ivar(event, :@list)
      return nil unless list.is_a?(Array)
      names = []
      PokeAccess::Locator.script_calls(list).each do |script|
        next unless script =~ /\A\s*fbNewMugshot\b/
        match = MUGSHOT.match(script)
        return nil unless match
        names.push(match[2]) if own_portrait?(match[4], event.character_name.to_s)
      end
      names.uniq
    end

    # A speaker's name as the texts of the map shown translate it, or nil.
    def self.translated(name)
      return nil unless defined?(MessageTypes) && MessageTypes.respond_to?(:getFromMapHash) && $game_map
      said = MessageTypes.getFromMapHash($game_map.map_id, name)
      return nil unless said.is_a?(String) && !said.strip.empty?
      text = PokeAccess.clean(said)
      text.empty? ? nil : text
    end
  end
end

PokeAccess::Caches.register(:xenoverse_centers) { PokeAccess::XenoverseNaming.forget_centers }

PokeAccess::Game.define("xenoverse") do
  naming = PokeAccess::XenoverseNaming
  sheets = PokeAccess::XenoverseSheets
  darkhole_lapras = lambda { |ev| ev.name.to_s == "NoShadow" }
  name_event(:xenoverse_lapras_injured, :sprite => "LaprasMalato", :when => darkhole_lapras)
  name_event(:xenoverse_lapras_recovered, :sprite => "lapras guarito", :when => darkhole_lapras)
  # The same recovered Lapras waits beside the arrival point at the Old S.S. Meteor.
  name_event(:xenoverse_lapras_recovered, :map => 2, :event => 5, :editor => "EV005", :sprite => "lapras guarito")
  # Milkiway Gym's leader seen from under her throne, the player's computer and television, and the boys frozen into the
  # branches of String Forest, all drawn on the map's tiles.
  name_event(lambda { sheets.cast_name(["Mimosa", 251]) }, :map => 251, :event => 8)
  name_event(:loc_sign_computer, :map => 37, :event => 5)
  name_event(:loc_sign_tv, :map => 37, :event => 8)
  [8, 9, 10, 12].each { |id| name_event(:xv_trapped_boy, :map => 77, :event => id) }
  # Route 5's loose fence post, and Paolo behind the counter of the online lobbies, whom a common event speaks for.
  name_event(:xv_fence, :map => 92, :event => 21)
  (646..659).each do |map|
    name_event(lambda { sheets.cast_name(["Paolo", 14]) }, :map => map, :event => map == 646 ? 14 : 13)
  end

  override("PokeAccess::Locator", :placeholder_name?) do |_locator, original, args|
    original.call || naming::NOTES.include?(PokeAccess::Util.utf8(args[0].to_s).downcase)
  end
  override("PokeAccess::Locator", :sheet_name) do |_locator, original, args|
    naming.sheet_name(args[0], args[1]) || original.call
  end
  override("PokeAccess::Locator", :sprite_species) do |_locator, original, args|
    sheets.species(args[0]) || original.call
  end
  override("PokeAccess::Locator", :trainer_class_name) do |_locator, original, _args|
    sheets.bare_class(original.call)
  end
  override("PokeAccess::Locator", :item_name) do |locator, original, args|
    original.call || naming.gift_name(locator, args[0])
  end
  override("PokeAccess::Locator", :container_name) do |locator, original, args|
    chest = naming::CHESTS.include?(naming.sprite_key(args[0].character_name)) && locator.placeholder_name?(args[1])
    chest ? naming.chest_line(locator, args[0]) : original.call
  end
  override("PokeAccess::MapMeta", :pokecenter?) do |metadata, original, args|
    original.call || naming.pokecenter?(metadata, args[0])
  end
  event_name { |event| naming.event_name(event) }
  event_category(:objects) { |event| sheets.thing?(event.character_name, event.direction) }
end
