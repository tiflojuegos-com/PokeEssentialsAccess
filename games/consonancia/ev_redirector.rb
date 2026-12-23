module PokeAccess
  # Consonancia's EV/IV Redirector (EVReorganizeScene, _PluginScripts/EV/IV Redirector: Clara's redistributor as La
  # Base de Sky's authors extended it), opened from Trini's common event. drawPokeData paints the Pokemon's panel once,
  # as the screen opens; drawScreen repaints, every frame, six stat rows (name, value, EV and IV, with a "recomended"
  # picture beside the two highest base stats; the arrows flank the column @mode edits), then the totals, the cost and
  # Confirm, with @selected_stat lit. The panel is said queued as it opens, and the lit row as painted when it or its
  # figures change, led by the column edited when that changes; the info key holds the row with the totals and the
  # panel.
  module ConsonanciaEvRedirector
    # The picture drawScreen puts beside a recommended stat.
    MARK = /recomended\z/

    # The painted texts as lines, top to bottom: each its height and its cells left to right.
    def self.lines_at(painted)
      rows = (painted || []).select { |r| r[2].is_a?(Numeric) && r[3].is_a?(Numeric) }
      rows.map { |r| r[3] }.uniq.sort.map do |y|
        [y, rows.select { |r| r[3] == y }.sort_by { |r| r[2] }.map { |r| PokeAccess.clean(r[0]) }.reject { |t| t.empty? }]
      end.reject { |_y, cells| cells.empty? }
    end

    # A stat row as painted: its name, its value, its EV and its IV, and the mark of a recommended stat.
    def self.row(cells, marked = false)
      t = PokeAccess::I18n.t(:cons_evr_row, :name => cells[0], :value => cells[1], :ev => cells[2], :iv => cells[3])
      marked ? "#{t}, #{PokeAccess::I18n.t(:cons_evr_recommended)}" : t
    end

    # The panel drawPokeData paints, as said line by line: the title, the name with its sex, the level (painted
    # bare), the item; then its key hint as the player has the key, while hints are said.
    def self.panel(painted)
      words = []
      hints = []
      lines_at(painted).each do |_y, line|
        hints.concat(line.select { |c| c =~ PokeAccess::KeyHints::HINT })
        shown = line.reject { |c| c =~ PokeAccess::KeyHints::HINT }.join(" ")
        words.push(shown =~ /\A\d+\z/ ? PokeAccess::I18n.t(:cons_evr_level, :n => shown) : shown)
      end
      kept = PokeAccess::KeyHints.gate(hints).map { |h| PokeAccess::KeyHints.localize(h) }
      PokeAccess.sentences(words.concat(kept))
    end

    # What the panel's icons show of the Pokemon: its ball, its state, Pokerus got over and the shiny star.
    def self.icons(pk)
      return nil if pk.nil?
      ball = PokeAccess::Summary.ball_name(pk)
      parts = [ball && PokeAccess::I18n.t(:sum_ball, :b => ball), PokeAccess::Party.status_slot(pk, true)]
      parts.push(PokeAccess::I18n.t(:pk_pokerus_cured)) if PokeAccess::Summary.pokerus_cured?(pk)
      parts.push(PokeAccess::Party.shiny_word(pk)) if PokeAccess::Party.shiny?(pk)
      parts.compact.join(", ")
    end

    # Says the panel as the screen opens, with its icons, queued ahead of the first row, and keeps it for the info key.
    def self.read_panel(scene, painted)
      t = panel(painted)
      return if t.empty?
      t = PokeAccess.sentences([t, icons(PokeAccess.ivar(scene, :@pokemon))])
      scene.instance_variable_set(:@access_cons_panel, t)
      PokeAccess.speak(t, false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The lit row as said: a stat's row, or Confirm, the last cell of the bottom line.
    def self.lit(sel, stats, other)
      sel < stats.length ? stats[sel] : (other.last || []).last
    end

    # The lit row as said: a stat with the points left and the cost painted under the rows, or Confirm with the cost;
    # the bottom line holds the cost and Confirm, the one above it the points left.
    def self.focus(sel, stats, other)
      cost = (other.last || []).first
      return PokeAccess.sentences([lit(sel, stats, other), cost]) if sel >= stats.length
      left = other.length >= 2 ? PokeAccess.sentences(other[-2]) : nil
      PokeAccess.sentences([lit(sel, stats, other), left, cost])
    end

    # The info key's line: the lit row, then every total as painted, the cost last.
    def self.info(sel, stats, other)
      totals = other.length >= 2 ? other[0, other.length - 1].map { |c| PokeAccess.sentences(c) } : []
      PokeAccess.sentences([lit(sel, stats, other)].concat(totals).push((other.last || []).first))
    end

    # The stat rows (the lines of four cells) as said, each marked when a recommended picture sits beside it.
    def self.stat_rows(lines, icons)
      marks = (icons || []).select { |i| i[0].to_s =~ MARK }.map { |i| i[2].to_i }
      lines.select { |_y, c| c.length == 4 }.map do |y, c|
        row(c, marks.any? { |m| (m - y.to_i).abs <= 8 })
      end
    end

    # Reads a repaint: the stat rows are the lines of four cells, every other line a total.
    def self.read(scene, painted, icons = [])
      lines = lines_at(painted)
      stats = stat_rows(lines, icons)
      return if stats.empty?
      other = lines.reject { |_y, c| c.length == 4 }.map { |_y, c| c }
      sel = PokeAccess.ivar(scene, :@selected_stat).to_i
      text = focus(sel, stats, other)
      panel = PokeAccess.ivar(scene, :@access_cons_panel)
      PokeAccess::Info.set_info(:text, PokeAccess.sentences([info(sel, stats, other), panel]))
      first = PokeAccess::Cursor.current(scene, :cons_evr_focus).nil?
      mode = PokeAccess.ivar(scene, :@mode)
      head = PokeAccess::Cursor.changed?(scene, :cons_evr_mode, mode) ? column(mode) : nil
      line = PokeAccess::Verbosity.list_entry(text, sel + 1, stats.length + 1)
      return unless PokeAccess::Cursor.changed?(scene, :cons_evr_focus, line) || head
      PokeAccess.speak(PokeAccess.sentences([head, line]), !first)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The column the arrows flank, said as the one being edited.
    def self.column(mode)
      PokeAccess::I18n.t(mode.to_s == "IV" ? :cons_evr_edit_iv : :cons_evr_edit_ev)
    end
  end
end

PokeAccess::Game.define("consonancia") do
  on_paint("EVReorganizeScene", :drawPokeData) do |scene, rows, _a|
    PokeAccess::ConsonanciaEvRedirector.read_panel(scene, rows)
  end
  around("EVReorganizeScene", :drawScreen) do |scene, nxt, _a|
    ret = nil
    rows = []
    icons = PokeAccess::PaintCapture.icon_rows { rows = PokeAccess::PaintCapture.sample { ret = nxt.call } }
    PokeAccess::ConsonanciaEvRedirector.read(scene, rows, icons)
    ret
  end
  clear_info_on("EVReorganizeScene", :pbEndScene)
end
