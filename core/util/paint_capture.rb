# Collector for capture-the-paint readers: arm a tag before the game paints, the global wraps collect every
# painted string, take() returns them in paint order. One tag at a time: arming replaces a stale one.
module PokeAccess
  module PaintCapture
    RECENT_MAX = 40

    def self.arm(tag)
      @tag = tag
      @rows = []
      @shades = []
    end

    # Records one painted string with the call that painted it (the source) and, when given, where (x, y).
    def self.note(text, source = :dtex, x = nil, y = nil)
      t = text.to_s
      return if @unseen || t.strip.empty?
      remember(t, source)
      @rows.push([t, source, x, y]) if @tag
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    def self.note_positions(rows)
      return unless rows.is_a?(Array)
      rows.each do |r|
        next unless r.is_a?(Array)
        note(r[0], :positions, r[1], r[2])
        @shades.push([r[0].to_s, r[1], [r[4], r[5]].map { |c| [c.red, c.green, c.blue] rescue nil }]) if @tag && !@unseen
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Runs the block with no string it paints kept, captured or recent: a password box paints its text once before it
    # masks it.
    def self.unseen
      was = @unseen
      @unseen = true
      yield
    ensure
      @unseen = was
    end

    # Whether the capture just taken painted a column of five words or more, as the labels of a stats page, in more than
    # one colour; nil when it painted no such column, or its colours cannot be read.
    def self.tinted_column?
      words = (@shades || []).select { |s| s[1].is_a?(Numeric) && s[0] =~ /[^\d\s\/%.,-]/ && s[2].compact.length == 2 }
      column = words.group_by { |s| s[1] }.values.max { |a, b| a.length <=> b.length }
      return nil if column.nil? || column.length < 5
      column.map { |s| s[2] }.uniq.length > 1
    end

    # Keeps the last RECENT_MAX distinct strings painted, captured or not, a repainted one moving to the end.
    def self.remember(text, source)
      @recent ||= []
      entry = "#{source}:#{text}"
      @recent.delete(entry)
      @recent.push(entry)
      @recent.shift if @recent.length > RECENT_MAX
    end

    # The strings painted lately as "source:text", the latest last: what a silent screen shows, for the diagnostic.
    def self.recent
      @recent || []
    end

    # The texts of take_pairs rows in reading order (by y, then x), one painted again on its own place once; rows without a
    # position follow in paint order.
    def self.laid_out(pairs)
      placed = []
      loose = []
      (pairs || []).uniq.each_with_index do |r, i|
        if r[2].is_a?(Numeric) && r[3].is_a?(Numeric)
          placed.push([r, i])
        else
          loose.push(r)
        end
      end
      placed.sort_by { |r, i| [r[3], r[2], i] }.map { |r, _i| r[0] } + loose.map { |r| r[0] }
    end

    # take_pairs rows as the lines a page lays out, top to bottom, each height's rows joined left to right; one painted
    # again on its own place counts once, rows without a position are left out, and an optional block filters the rows.
    def self.lines(pairs, &filter)
      cells(pairs, &filter).map { |c| c.join(" ") }
    end

    # As lines, but each line's texts kept apart, left to right.
    def self.cells(pairs)
      rows = (pairs || []).uniq.select { |r| r[2].is_a?(Numeric) && r[3].is_a?(Numeric) }
      rows = rows.select { |r| yield(r) } if block_given?
      rows.map { |r| r[3] }.uniq.sort.map do |y|
        rows.select { |r| r[3] == y }.sort_by { |r| r[2] }.map { |r| PokeAccess.clean(r[0]) }.reject { |t| t.empty? }
      end.reject { |c| c.empty? }
    end

    # Rows trimmed, blanks dropped, and each one ending in a colon joined to the next ("Registered: 12").
    def self.pair_labels(rows)
      out = []
      (rows || []).each do |r|
        t = r.to_s.strip
        next if t.empty?
        if !out.empty? && out.last =~ /:\z/
          out[-1] = "#{out.last} #{t}"
        else
          out.push(t)
        end
      end
      out
    end

    # Rows with a table's figures each after its column's word: a row of words ("HP ATK DEF") over rows of a label and
    # figures ("BASE STATS: 045 049 049") goes into them ("BASE STATS: HP 45, ATK 49, DEF 49"), a figure past the last
    # word (an unnamed total) said alone; the rest stay as they are.
    def self.pair_figures(rows)
      words = nil
      out = []
      rows.each_with_index do |row, i|
        label, figures = figure_row(row)
        if figures && words
          out.push("#{label} #{figures.zip(words).map { |n, w| w ? "#{w} #{n}" : n.to_s }.join(', ')}")
          next
        end
        words = column_words(row, rows[i + 1])
        out.push(row) unless words
      end
      out
    end

    # The words of a row that heads the figures of the one below, one for each but at most the last, else nil.
    def self.column_words(row, below)
      figures = figure_row(below)
      words = row.to_s.split
      figures && row !~ /[\d:]/ && words.length >= figures[1].length - 1 ? words : nil
    end

    # A row's label and its figures when it holds three or more after a colon, else nil.
    def self.figure_row(row)
      m = row.to_s.match(/\A([^\d:]+:)((?:\s+\d+){3,})\s*\z/)
      m && [m[1], m[2].split.map { |n| n.to_i }]
    end

    # True while tag is armed, rows or not.
    def self.armed?(tag)
      @tag == tag
    end

    # True while tag is armed and at least one row has landed (the burst a frame poll waits for).
    def self.pending?(tag)
      @tag == tag && !@rows.empty?
    end

    # The collected texts if tag is armed, else nil; disarms, so a second call answers nil (take_by_source gives
    # several sources). A source keeps one call's rows: :dtex (drawTextEx), :positions, :formatted.
    def self.take(tag, source = nil)
      return nil unless @tag == tag
      rows = @rows
      @tag = nil
      @rows = []
      rows = rows.select { |r| r[1] == source } if source
      rows.map { |r| r[0] }
    end

    # The collected rows as [text, source, x, y] in paint order (x, y nil when not given), disarming.
    def self.take_pairs(tag)
      return [] unless @tag == tag
      rows = @rows
      @tag = nil
      @rows = []
      rows
    end

    # Every collected row as {source => [text, ...]}, disarming.
    def self.take_by_source(tag)
      return {} unless @tag == tag
      rows = @rows
      @tag = nil
      @rows = []
      out = {}
      rows.each { |r| (out[r[1]] ||= []).push(r[0]) }
      out
    end

    # The texts one source painted under tag as the page reads, top to bottom and left to right (laid_out), disarming;
    # [] when tag is not armed.
    def self.take_laid_out(tag, source)
      return [] unless @tag == tag
      rows = @rows.select { |r| r[1] == source }
      @tag = nil
      @rows = []
      laid_out(rows)
    end

    # The captured rows as one spoken line, joined with ", " and cleaned; repeats dropped unless dedup is false
    # (a page that paints the same value in several places on purpose).
    def self.text(rows, dedup = true)
      return "" unless rows.is_a?(Array)
      PokeAccess.clean((dedup ? rows.uniq : rows).join(", "))
    end

    # Arms tag, runs the block (the game's paint) and speaks what landed through KeyHints.gate; returns its value.
    def self.speak_around(tag, interrupt)
      arm(tag)
      begin
        yield
      ensure
        t = text(PokeAccess::KeyHints.gate(take(tag) || []))
        PokeAccess.speak(t, interrupt)
      end
    end

    # The frame-poll twin of speak_around for a tag armed before a blocking loop: speaks the rows once a
    # burst has landed, leaving the tag disarmed until the next arm.
    def self.flush_pending(tag, interrupt)
      return unless pending?(tag)
      t = text(PokeAccess::KeyHints.gate(take(tag) || []))
      PokeAccess.speak(t, interrupt)
    end

    # What the block paints, as take_pairs gives it, under its own tag; a capture already armed is restored after.
    def self.sample
      saved = [@tag, @rows, @shades]
      arm(:sample)
      yield
      take_pairs(:sample)
    ensure
      @tag, @rows, @shades = saved
    end

    # The strings the block paints with pbDrawShadowText (command-list rows), which armed captures leave out.
    def self.shadow_sample
      saved = @shadow
      @shadow = []
      yield
      @shadow
    ensure
      @shadow = saved
    end

    def self.note_shadow(text)
      return if @unseen
      t = text.to_s
      remember(t, :shadow) unless t.strip.empty?
      @shadow.push(t) if @shadow
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The image paths the block draws through pbDrawImagePositions (its icons), also handed to an enclosing capture.
    def self.icons
      saved = @icons
      @icons = []
      yield
      @icons
    ensure
      mine = @icons
      @icons = saved
      @icons.concat(mine) if @icons && mine
    end

    # The images the block draws through pbDrawImagePositions as [path, x, y, source x, source y] rows in paint
    # order: where each icon sits, and which frame of a strip picture it shows; also handed to an enclosing capture.
    def self.icon_rows
      saved = @icon_rows
      @icon_rows = []
      yield
      @icon_rows
    ensure
      mine = @icon_rows
      @icon_rows = saved
      @icon_rows.concat(mine) if @icon_rows && mine
    end

    def self.note_icons(rows)
      return unless (@icons || @icon_rows) && rows.is_a?(Array)
      rows.each do |r|
        next unless r.is_a?(Array)
        @icons.push(r[0].to_s) if @icons
        @icon_rows.push([r[0].to_s, r[1], r[2], r[3], r[4]]) if @icon_rows
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Hooks.wrap_kernel("pbDrawTextPositions", "paint_capture_positions", :before) do |args, _r|
  PokeAccess::PaintCapture.note_positions(args[1])
end
PokeAccess::Hooks.wrap_kernel("drawTextEx", "paint_capture_dtex", :before) do |args, _r|
  PokeAccess::PaintCapture.note(args[5], :dtex, args[1], args[2])
end

# The v22 screens' own text (BitmapSprite#draw_themed_text), which paints on the bitmap past the functions above.
PokeAccess::Hooks.before_hook("BitmapSprite", :draw_themed_text, :optional => true) do |_sprite, args|
  PokeAccess::PaintCapture.note(args[0], :positions, args[1], args[2])
end

# Formatted paragraphs (drawFormattedTextEx), captured as :formatted.
PokeAccess::Hooks.wrap_kernel("drawFormattedTextEx", "paint_capture_formatted", :before) do |args, _r|
  PokeAccess::PaintCapture.note(args[4], :formatted, args[1], args[2])
end

# Shadow text feeds shadow_sample and the recent strings; images only icons and icon_rows, a no-op outside them.
PokeAccess::Hooks.wrap_kernel("pbDrawShadowText", "paint_capture_shadow", :before) do |args, _r|
  PokeAccess::PaintCapture.note_shadow(args[5])
end
PokeAccess::Hooks.wrap_kernel("pbDrawImagePositions", "paint_capture_icons", :before) do |args, _r|
  PokeAccess::PaintCapture.note_icons(args[1])
end
