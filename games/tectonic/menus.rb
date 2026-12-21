# Tectonic's own menus: the tiling cards (pause menu, a Pokémon's card menu in the party and the PC), the scrolling
# text pages (Tribes, Achievements, Collection Rewards), the Style Points screen, the party healing display, the
# text screens items open (the Ragged Journal, the Timelost Alabaster), the Battle Guide's lists and explanations, the
# scrollable text choice, and the MasterDex list's rows with the star SPECIAL toggles on them.
module PokeAccess
  # The tiling cards menus (TilingCardsMenu_Scene and its subclasses), a grid of labelled cards two to a row run by
  # promptButtons: the focused card by the index the loop keeps, greyed cards said unavailable, and the card said
  # again when what it opened closes. A menu opened from a card's screen nests; the outer one waits while pressed.
  module TecCards
    SLOT = :tec_cards
    @scenes = []
    @pressed = []
    @opening = false

    # The focused card's line: its label, unavailable when greyed out, and its place among the cards.
    def self.line(scene)
      cards = PokeAccess.ivar(scene, :@cardButtons)
      idx = PokeAccess.ivar(scene, :@buttonSelectionIndex)
      return nil unless cards.is_a?(Hash) && idx.is_a?(Integer)
      id = cards.keys[idx]
      return nil unless id && cards[id].is_a?(Hash)
      label = PokeAccess.clean(cards[id][:label].to_s)
      return nil if label.empty?
      active = (scene.buttonActive?(id) rescue true)
      name = active ? label : "#{label}, #{PokeAccess::I18n.t(:opt_unavailable)}"
      PokeAccess::Verbosity.list_entry(name, idx + 1, cards.length)
    end

    # Holds a menu as its loop starts; the pause menu's info key answers with the trainer, as any pause menu's.
    def self.watch(scene)
      @scenes.push(scene)
      @opening = true
      PokeAccess::Cursor.reset(self, SLOT)
      trainer_key(scene)
    end

    # Points the info key back at the trainer when the menu is the pause menu.
    def self.trainer_key(scene)
      PokeAccess::Info.set_info(:trainer, nil) if scene.class.name == "TilingCardsPauseMenu_Scene"
    end

    def self.unwatch
      @scenes.pop
      PokeAccess::Cursor.reset(self, SLOT)
    end

    # Runs a card's press with its menu set aside, then says the card again, the pause menu's info key the trainer.
    def self.pressing(scene)
      @pressed.push(scene)
      yield
    ensure
      @pressed.pop
      PokeAccess::Cursor.reset(self, SLOT)
      trainer_key(scene)
    end

    # One frame: the top menu's focused card when it changes, the opening queued; nothing while it is pressed.
    def self.poll
      s = @scenes.last
      return if s.nil? || @pressed.last.equal?(s)
      key = [s.object_id, PokeAccess.ivar(s, :@buttonSelectionIndex)]
      said = PokeAccess::Cursor.announce(self, SLOT, key, !@opening) { line(s) }
      @opening = false if said
    end
  end

  # Tectonic's scrolling text pages (TribalBonusScene, AchievementsListScene, CollectionRewardsListScene), redrawn by
  # drawPage: the title as painted and the top line on opening or a page turn, then each line the scroll brings to
  # the top, the last screenful whole once it cannot scroll further; an entry's checkbox picture is said done or not,
  # and the party icons a tribe's title shows by the members' names.
  module TecPages
    SLOT = :tec_page

    # The page's lines as drawn, keyed with the checkbox state of each entry's first line where the page has them and
    # the names of the party members whose icons stand on a line.
    def self.lines(scene)
      text = PokeAccess.ivar(scene, :@displayText)
      return [] unless text.is_a?(Array)
      marks = checks(scene)
      icons = members(scene)
      off = randomizer_off(scene)
      out = []
      text.each_index do |i|
        line = PokeAccess.clean(text[i].to_s)
        line = nil if line.empty? || line =~ /\A-+\z/
        line = PokeAccess::I18n.t(:msg_speaker_unknown) if line =~ /\A\?+\z/
        state = marks[i]
        mark = state.nil? ? nil : PokeAccess::I18n.t(state ? :tec_done : :tec_not_done)
        cut = off.include?(i) ? PokeAccess::I18n.t(:tec_randomizer_off) : nil
        line = PokeAccess.sentences([line, mark, cut, icons[i]]) if line
        out.push(line)
      end
      out
    end

    # Line indexes of the entries an achievements page marks with the disabled-in-randomizer icon, drawn at the y of
    # the entry's checkbox (@randomizerIconHeights).
    def self.randomizer_off(scene)
      ys = PokeAccess.ivar(scene, :@randomizerIconHeights)
      boxes = PokeAccess.ivar(scene, :@checkboxesHeights)
      return [] unless ys.is_a?(Array) && boxes.is_a?(Array) && !boxes.empty?
      y0 = boxes[0][1].to_i
      ys.map { |y| (y.to_i - y0) / 32 }
    end

    # Line index => the names of the party members a tribe's title line shows as icons (TribalBonusScene's
    # @memberIconLineIndexes and @tribalMemberIcons).
    def self.members(scene)
      at = PokeAccess.ivar(scene, :@memberIconLineIndexes)
      icons = PokeAccess.ivar(scene, :@tribalMemberIcons)
      return {} unless at.is_a?(Array) && icons.is_a?(Hash)
      out = {}
      at.each do |tribe, line|
        names = (icons[tribe] || []).map { |sp| (sp.pokemon.name rescue nil) }.compact
        out[line] = names.join(", ") unless names.empty?
      end
      out
    end

    # Line index => whether the checkbox drawn beside it is ticked; its y steps 32 per line from the first entry's.
    def self.checks(scene)
      boxes = PokeAccess.ivar(scene, :@checkboxesHeights)
      return {} unless boxes.is_a?(Array) && !boxes.empty?
      y0 = boxes[0][1].to_i
      out = {}
      boxes.each { |b| out[(b[1].to_i - y0) / 32] = b[0].to_s.index("checkbox_active") ? true : false }
      out
    end

    # The page's painted title, the rows drawn above the text.
    def self.title(rows)
      PokeAccess::PaintCapture.text(rows.select { |r| r[3].to_i < 24 }.map { |r| r[0] })
    end

    # One drawPage: says what it brought, as described for the module.
    def self.drawn(scene, rows)
      all = lines(scene)
      off = PokeAccess.ivar_i(scene, :@offset)
      shown = PokeAccess.ivar_i(scene, :@linesToShow, 9)
      head = title(rows)
      last = all.length - shown
      say = off >= last ? PokeAccess.sentences((all[[off, 0].max..-1] || []).compact) : all[off]
      page = PokeAccess::Cursor.changed?(scene, :tec_page_head, head)
      return unless page || PokeAccess::Cursor.changed?(scene, SLOT, off)
      PokeAccess::Cursor.store(scene, SLOT, off)
      PokeAccess::Info.set_info(:text, PokeAccess.sentences([head] + all.compact))
      if page
        PokeAccess.speak(head, false)
        PokeAccess.speak(say, false)
      else
        PokeAccess.speak(say, true)
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end

  # The Style Points screen (StyleValueScene, redrawn by drawNameAndStats): on opening its title, the focused row, the
  # style and the pool; then the focused row with its final stat (and effective HP on the Defense rows), the value,
  # final stat and pool after a change, and the style's name when it changes. The info key holds the title, the row,
  # the style and the pool as last drawn.
  module TecStyle
    # The rows at one height, left to right.
    def self.row_at(rows, y)
      rows.select { |r| r[3].to_i == y }.sort_by { |r| r[2].to_i }.map { |r| PokeAccess.clean(r[0].to_s) }
    end

    # The text painted right under a label, found by the label's position.
    def self.under(rows, label)
      at = rows.find { |r| r[0].to_s == label }
      return nil unless at
      below = rows.find { |r| r[2].to_i == at[2].to_i && r[3].to_i == at[3].to_i + 40 }
      below ? below[0].to_s : nil
    end

    # The focused row: a stat with its points and final value, or Free All and Confirm.
    def self.focus(scene, rows)
      i = (scene.index rescue 0).to_i
      return PokeAccess::Tectonic.intl(i == 6 ? "Free All" : "Confirm") if i >= 6
      cells = row_at(rows, 92 + 32 * i)
      return nil if cells.length < 4
      PokeAccess.sentences(["#{cells[0]} #{cells[1]}"].concat(finals(cells)))
    end

    # A stat row's final value after its column's name, and the effective HP the Defense rows also show.
    def self.finals(cells)
      t = PokeAccess::Tectonic
      out = ["#{t.intl('Final Stats')}: #{cells[3]}"]
      out.push("#{t.intl('EHP')}: #{cells[4]}") if cells[4]
      out
    end

    # The title painted across the top ("Adjust X's Style"), or nil.
    def self.title(rows)
      top = rows.find { |r| r[3] == 0 }
      top ? PokeAccess.clean(top[0].to_s) : nil
    end

    # One redraw: on opening the title, the row, the style and the pool, queued; then the row when the cursor moves,
    # the value and pool when the points change, the style when renamed.
    def self.drawn(scene, rows)
      pk = PokeAccess.ivar(scene, :@pokemon)
      evs = pk ? (pk.ev.values rescue nil) : nil
      idx = (scene.index rescue 0).to_i
      t = PokeAccess::Tectonic
      style = under(rows, t.intl("Style"))
      named = style ? "#{t.intl('Style')}: #{style}" : nil
      left = under(rows, t.intl("Pool"))
      pool = left ? "#{t.intl('Pool')}: #{left}" : nil
      line = focus(scene, rows)
      if PokeAccess::Cursor.changed?(scene, :tec_style_row, idx)
        PokeAccess::Cursor.store(scene, :tec_style_evs, evs)
        first = PokeAccess::Cursor.current(scene, :tec_style_name).nil?
        PokeAccess::Cursor.store(scene, :tec_style_name, style)
        if first
          opened = PokeAccess.sentences([title(rows), line, named, pool])
          PokeAccess.speak(PokeAccess::Verbosity.with_hint(opened, "#{t.intl('ACTION/Z for')} #{t.intl('quick set')}"),
                           false)
        else
          PokeAccess.speak(line, true)
        end
      elsif PokeAccess::Cursor.changed?(scene, :tec_style_evs, evs)
        cells = idx < 6 ? row_at(rows, 92 + 32 * idx) : []
        now = cells.length < 4 ? [] : finals(cells)
        PokeAccess.speak(PokeAccess.sentences([cells[1]].concat(now).push(pool)), true)
        renamed = PokeAccess::Cursor.changed?(scene, :tec_style_name, style)
        PokeAccess.speak(named, false) if renamed && named
      end
      PokeAccess::Info.set_info(:text, PokeAccess.sentences([title(rows), line, named, pool]))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end

  # The text windows a blocking screen paints (the Ragged Journal's pages, the Timelost Alabaster's two parts, the
  # Battle Guide's title): each one said, queued, as it is made, and all of them kept on the info key until the
  # screen closes, which forgets them and what the screen left there (the Guide's explanation).
  module TecTextScreen
    @active = 0
    @lines = []

    def self.during
      @lines = [] if @active == 0
      @active += 1
      yield
    ensure
      @active -= 1
      PokeAccess::Info.clear_text
    end

    def self.active?
      @active > 0
    end

    # A window made while such a screen runs: its text, queued.
    def self.made(text)
      return unless active?
      line = PokeAccess.clean(text.to_s)
      return if line.empty?
      @lines.push(line)
      PokeAccess::Info.set_info(:text, PokeAccess.sentences(@lines))
      PokeAccess.speak(line, false)
    end
  end

  # pbScrollableTextSelection, a message window that pages through texts with the arrows: the text shown and its
  # place, as its navigation window paints it.
  module TecTextChoice
    @options = nil

    def self.during(options)
      was = @options
      @options = options
      PokeAccess::Cursor.reset(self, :tec_text_choice)
      yield
    ensure
      @options = was
    end

    # A text the message window got: said with its place when it is one of the options and changed.
    def self.shown(text)
      opts = @options
      return unless opts.is_a?(Array) && (i = opts.index(text))
      PokeAccess::Cursor.announce(self, :tec_text_choice, i) do
        PokeAccess::Verbosity.list_entry(PokeAccess.clean(text.to_s), i + 1, opts.length)
      end
    end
  end

  # A MasterDex list row (Window_Pokedex#drawItem, rows {:species, :data, :index, :shift}): its number and name as
  # painted, unknown where the game hides the species, and the star a starred species shows.
  module TecDexRow
    def self.line(win, c)
      sp = c[:species]
      num = c[:index].to_i
      num -= 1 if c[:shift]
      seen = seen?(win, sp)
      return PokeAccess::Menus.dex_row(num, sp, c[:data].name, seen) unless seen && starred?(sp)
      state = PokeAccess::I18n.t(PokeAccess::Util.dex_owned?(sp) ? :dex_caught : :dex_seen)
      PokeAccess::Verbosity.info_line(:dex_entry, [[num.to_s, :brief], [c[:data].name.to_s, :brief],
                                                   [PokeAccess::I18n.t(:tec_starred), :brief], [state, :medium]])
    end

    # Whether the row shows the species rather than hiding it.
    def self.seen?(win, sp)
      seen = (win.send(:speciesInfoViewable?, sp) rescue nil)
      seen.nil? ? PokeAccess::Util.dex_seen?(sp) : seen
    end

    # Whether the species is starred, a star its row draws only where it shows the species.
    def self.starred?(sp)
      ($PokemonGlobal.speciesStarred?(sp) rescue false) ? true : false
    end
  end

  # The party healing display (showPartyHealing): each Pokémon whose HP or status it restores, said before the bars
  # fill; the previous statuses come as the status picture's index, 0 for none.
  module TecHealing
    def self.lines(party, prev_hp, prev_status)
      out = []
      party.each_with_index do |pk, i|
        next if pk.nil? || (pk.egg? rescue false)
        was = prev_hp.is_a?(Array) ? prev_hp[i] : nil
        cured = prev_status.is_a?(Array) && prev_status[i].to_i > 0 && pk.status == :NONE
        next unless (was && was.to_i != pk.hp) || cured
        out.push(PokeAccess::I18n.t(:tec_heal_row, :name => pk.name, :from => was.to_i, :to => pk.hp))
      end
      out.join(". ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::SceneWatcher.wire("TilingCardsMenu_Scene", :promptButtons, PokeAccess::TecCards)

PokeAccess::Game.define("tectonic") do
  around("TilingCardsMenu_Scene", :pressButton) do |scene, nxt, _a|
    PokeAccess::TecCards.pressing(scene) { nxt.call }
  end

  %w[TribalBonusScene AchievementsListScene CollectionRewardsListScene].each do |cls|
    on_paint(cls, :drawPage) { |scene, rows, _a| PokeAccess::TecPages.drawn(scene, rows) }
    clear_info_on(cls)
  end

  on_paint("StyleValueScene", :drawNameAndStats) { |scene, rows, _a| PokeAccess::TecStyle.drawn(scene, rows) }
  clear_info_on("StyleValueScene")

  override("PokeAccess::Menus", :list_witness) do |_mod, original, args|
    w = original.call
    sp = w && w[1].is_a?(Hash) ? w[1][:species] : nil
    next w unless sp
    w.push(PokeAccess::TecDexRow.seen?(args[0], sp) && PokeAccess::TecDexRow.starred?(sp))
  end

  override("PokeAccess::Menus", :dex_list_row) do |_mod, original, args|
    c = args[1]
    c.is_a?(Hash) && c.key?(:index) && c.key?(:data) ? PokeAccess::TecDexRow.line(args[0], c) : original.call
  end

  %w[readRaggedJournalPage readTimelostAlabaster pbListScreenGuide].each do |fn|
    kernel(fn, :around) { |_args, nxt| PokeAccess::TecTextScreen.during { nxt.call } }
  end
  %w[Window_UnformattedTextPokemon Window_AdvancedTextPokemon].each do |cls|
    after(cls, :initialize, :hook_container => true) { |_w, _r, args| PokeAccess::TecTextScreen.made(args[0]) }
  end

  after("BattleGuideLister", :refresh) do |lister, _r, _a|
    w = PokeAccess.ivar(lister, :@explanationWindow)
    text = w ? PokeAccess.clean(w.text.to_s) : ""
    unless text.empty?
      PokeAccess::Info.set_info(:text, text)
      PokeAccess.speak(text, false)
    end
  end

  kernel("pbScrollableTextSelection", :around) { |args, nxt| PokeAccess::TecTextChoice.during(args[0]) { nxt.call } }
  after("Window_AdvancedTextPokemon", :text=, :hook_container => true) do |_w, _r, args|
    PokeAccess::TecTextChoice.shown(args[0])
  end

  kernel("showPartyHealing", :before) do |args|
    PokeAccess.speak(PokeAccess::TecHealing.lines(args[0], args[1], args[2]), false)
  end
end
