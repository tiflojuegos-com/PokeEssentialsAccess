module PokeAccess
  # v22 summary screen (UI::PokemonSummaryVisuals): @page is a symbol (:info, :memo, :skills, :moves, :ribbons,
  # :egg_memo, :detailed_moves), @pokemon the one shown; the text comes from SummaryGameData.
  module SummaryV22
    # The current page's display name from its PAGE_HANDLERS entry.
    def self.page_name(page)
      h = (UI::PokemonSummaryVisuals::PAGE_HANDLERS[page] rescue nil)
      (h && h[:name]) ? (h[:name].call rescue nil) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The body text for the page shown, as its rows were painted where the data alone does not carry them: the
    # Pokedex number and a Shadow Pokemon's heart on the info page, which ends with the HP every header writes, and the
    # whole memo.
    # param rows what the page painted, as PaintCapture.take_pairs gives it
    def self.body_for(pk, page, rows = nil)
      rows ||= []
      case page
      when :info
        info = PokeAccess::SummaryGameData.info_text(pk, PokeAccess::Summary.painted_dex_number(rows),
                                                     PokeAccess::Summary.heart_of(pk, texts(rows, :dtex)))
        info && "#{info} #{PokeAccess::I18n.t(:bt_hp_exact, :hp => pk.hp, :tot => pk.totalhp)}"
      when :memo             then memo_of(rows) || PokeAccess::SummaryGameData.memo_text(pk)
      when :egg_memo
        PokeAccess.sentences([memo_of(rows) || PokeAccess::SummaryGameData.egg_memo_text(pk), PokeAccess::Summary.marks_line(pk)])
      when :skills           then PokeAccess::SummaryGameData.stats_text(pk, texts(rows))
      when :moves, :detailed_moves then PokeAccess::Summary.moves_text(pk, true)
      when :ribbons          then PokeAccess::SummaryGameData.ribbons_text(pk)
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The texts a page painted, those of one source alone when it is given.
    def self.texts(rows, source = nil)
      (source ? rows.select { |r| r[1] == source } : rows).map { |r| r[0] }
    end

    # A memo page's paragraphs, a sentence to each painted line; nil when none was painted. Its heading is the page's
    # own name, said before it.
    def self.memo_of(rows)
      lines = texts(rows, :formatted).join("\n").split(/\r?\n/).map { |l| PokeAccess.clean(l).strip }
      lines = lines.reject { |l| l.empty? }
      lines.empty? ? nil : PokeAccess.sentences(lines)
    end

    # Whose page it is, for a Pokemon switched to, as its header writes it: name, level and HP; an egg's writes no
    # figures; nil on the info page, whose own text has them all.
    def self.whose(pk, page)
      return PokeAccess::Party.egg_word(pk) if PokeAccess::Summary.egg?(pk)
      return nil if page == :info
      PokeAccess::I18n.t(:pk_glance, :name => pk.name, :level => pk.level, :hp => pk.hp, :tot => pk.totalhp)
    end

    # Speaks the current page's name and body, deduped by [page, party_index], led by whose it is when it is the first
    # page said of a Pokemon switched to. While a move is chosen, the move cursor speaks for its page.
    # param rows what the page painted
    def self.speak(vis, rows = nil)
      pk = PokeAccess.ivar(vis, :@pokemon)
      return if pk.nil? || PokeAccess.ivar(vis, :@mode) == :choose_move
      PokeAccess::Info.set_info(:pokemon, pk)
      page = PokeAccess.ivar(vis, :@page)
      index = PokeAccess.ivar(vis, :@party_index)
      was = PokeAccess::Cursor.current(vis, :sum_key)
      return unless PokeAccess::Cursor.changed?(vis, :sum_key, [page, index])
      vis.instance_variable_set(:@access_page_said, true)
      vis.instance_variable_set(:@access_detail_typed, nil)
      parts = []
      parts.push(whose(pk, page)) if was.is_a?(Array) && was[1] != index
      parts.push(page_name(page))
      parts.push(body_for(pk, page, rows))
      PokeAccess.speak(PokeAccess.sentences(parts), true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The id of the move being learned (@new_move, an object in v22), or nil.
    def self.learning(vis)
      nm = PokeAccess.ivar(vis, :@new_move)
      nm.nil? || nm.is_a?(Symbol) ? nm : (nm.id rescue nm)
    end

    # The focused move in full, kept for the info key: the move at @move_index, or in the extra slot the one being
    # learned.
    def self.move_at(vis, mi)
      pk = PokeAccess.ivar(vis, :@pokemon)
      extra = learning(vis) && mi == Pokemon::MAX_MOVES
      move = extra ? PokeAccess.ivar(vis, :@new_move) : (pk.moves[mi] rescue nil)
      PokeAccess::Info.set_info(:move, move) if move && !move.is_a?(Symbol)
      line = extra ? PokeAccess::MoveReminderV22.move_line(learning(vis)) : PokeAccess::SummaryGameData.move_detail(pk, move)
      PokeAccess::Summary.move_detail(vis, pk, line)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The moves' loop starts: the move it starts on is said again as its cursor is placed. A screen built to choose a
    # move said that move as it was built, no page before it, so the move-to-forget prompt follows instead, or the moves
    # alone where none is being learned.
    def self.open_moves(vis)
      return PokeAccess::Cursor.reset(vis, :move_idx) if PokeAccess.ivar(vis, :@access_page_said)
      vis.instance_variable_set(:@access_choosing_move, learning(vis).nil?)
      PokeAccess.speak(PokeAccess::Summary.forget_prompt(vis, learning(vis)), false)
    end

    # The move cursor placed: the focused move in full; while a move is being reordered, the place it would take and
    # the move there; and the move picked up, put down or let go.
    def self.move_cursor(vis)
      idx = PokeAccess.ivar(vis, :@move_index)
      return unless idx
      from = PokeAccess.ivar_i(vis, :@swap_move_index, -1)
      was = PokeAccess::Cursor.current(vis, :move_idx)
      return unless PokeAccess::Cursor.changed?(vis, :move_idx, [idx, from])
      carried = was.is_a?(Array) && was[1] >= 0
      pk = PokeAccess.ivar(vis, :@pokemon)
      if from >= 0 && !carried
        picked = PokeAccess::I18n.t(:sm_reorder, :name => PokeAccess::Summary.move_slot_name(pk, from))
        return PokeAccess.speak(PokeAccess::Verbosity.with_hint(picked, PokeAccess::I18n.t(:sm_reorder_hint)), true)
      elsif from < 0 && carried
        return PokeAccess.speak(dropped? ? PokeAccess::I18n.t(:sm_reorder_cancel) : PokeAccess::I18n.t(:sm_placed, :n => idx + 1), true)
      end
      return PokeAccess.speak(move_at(vis, idx), true) if from < 0
      place = PokeAccess::I18n.t(:sm_position, :n => idx + 1)
      PokeAccess.speak([place, PokeAccess::Summary.move_slot_name(pk, idx)].compact.join(", "), true)
    end

    # The ribbon cursor placed: the cell's ribbon, or that it is empty, with its place in the grid; and the ribbon
    # picked up to be moved, put down or let go.
    def self.ribbon_cursor(vis)
      idx = PokeAccess.ivar(vis, :@ribbon_index)
      pk = PokeAccess.ivar(vis, :@pokemon)
      return unless idx && pk
      from = PokeAccess.ivar_i(vis, :@swap_ribbon_index, -1)
      was = PokeAccess::Cursor.current(vis, :ribbon_idx)
      return unless PokeAccess::Cursor.changed?(vis, :ribbon_idx, [idx, from])
      carried = was.is_a?(Array) && was[1] >= 0
      if from >= 0 && !carried
        hint = PokeAccess::I18n.t(:rb_picked_hint)
        return PokeAccess.speak(PokeAccess::Verbosity.with_hint(PokeAccess::I18n.t(:rb_picked), hint), true)
      elsif from < 0 && carried
        return PokeAccess.speak(PokeAccess::I18n.t(dropped? ? :rb_cancel : :rb_placed), true)
      end
      cols = (vis.class::RIBBON_COLUMNS rescue 4)
      PokeAccess.speak_clean(PokeAccess::Summary.ribbon_line((pk.ribbons[idx] rescue nil), idx / cols, idx % cols), true)
    end

    # Whether the reorder that just ended did so on the back button, which lets go of what was picked up.
    def self.dropped?
      Input.trigger?(Input::B) ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end
  end
end

if PokeAccess::Engine.has?("UI::PokemonSummaryVisuals")
  # Every page is painted by refresh, on opening, turning a page or switching Pokemon; a redraw of the one said says
  # nothing.
  PokeAccess::Hooks.clear_info_on("UI::PokemonSummaryVisuals", :dispose)
  PokeAccess::Hooks.on_paint("UI::PokemonSummaryVisuals", :refresh) do |vis, rows, _args|
    PokeAccess::SummaryV22.speak(vis, rows)
  end
  # The move and ribbon cursors, and the start of their loops.
  PokeAccess::Hooks.before_hook("UI::PokemonSummaryVisuals", :navigate_moves, :optional => true) do |vis, _args|
    PokeAccess::SummaryV22.open_moves(vis)
  end
  PokeAccess::Hooks.after_hook("UI::PokemonSummaryVisuals", :refresh_move_cursor) do |vis, _ret, _args|
    PokeAccess::SummaryV22.move_cursor(vis)
  end
  PokeAccess::Hooks.before_hook("UI::PokemonSummaryVisuals", :navigate_ribbons, :optional => true) do |vis, _args|
    PokeAccess::Cursor.reset(vis, :ribbon_idx)
  end
  PokeAccess::Hooks.after_hook("UI::PokemonSummaryVisuals", :refresh_ribbon_cursor) do |vis, _ret, _args|
    PokeAccess::SummaryV22.ribbon_cursor(vis)
  end
  # Leaving the moves or the ribbons forgets the page, so the redraw that follows says it again.
  PokeAccess::Hooks.after_hook("UI::PokemonSummaryVisuals", :navigate_moves, :hook_container => true) do |vis, _r, _a|
    PokeAccess::Cursor.reset(vis, :sum_key)
  end
  PokeAccess::Hooks.after_hook("UI::PokemonSummaryVisuals", :navigate_ribbons, :hook_container => true) do |vis, _r, _a|
    PokeAccess::Cursor.reset(vis, :sum_key)
  end
end
