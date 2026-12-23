module PokeAccess
  # BuscasalvajeV2, the radar over Encounter List UI (EncounterList_Scene with @sels, @selidx and a "legend" sprite):
  # a cursor over the species icons, and a legend under them that update_legend repaints with Bitmap#draw_text (the
  # species, its chain, the next encounter's details and the keys). While the screen runs, what is drawn on the legend
  # is recorded and read on the next frame, with the cursor's place and its key lines only while hints are said:
  # queued after the page encounter_list_ui says when the page has just been drawn (drawPresent repaints the legend
  # inside it), cutting in on a cursor move. The info key holds the page with the legend.
  module Buscasalvaje
    # A painted legend line that names keys ("C: Buscar | Z: Fijar", "D: Volver").
    HINT = /\A\S{1,12}: \S/
    # A run of the star the legend counts the next encounter's sure perfect IVs with.
    STARS = /(?:#{[0x2605].pack('U')})+/
    # Where the held item's line goes among the legend's rows: below every line of text.
    ITEM_ROW = 10_000
    # The pinned species' line, under the held item's.
    FIXED_ROW = 10_001
    @scene = nil
    @rows = nil
    @page_info = nil

    # Runs the screen (the block) with draw_text recording what is drawn on its scene's legend, which pulse reads; after a
    # message over it the legend is due again.
    def self.running(screen)
      scene, bmp = legend_of(screen)
      rows = []
      wrapped = wrap(bmp, rows)
      @scene = wrapped ? scene : nil
      @rows = rows
      again = lambda { PokeAccess::Cursor.again(@scene, :radar_legend) if @scene }
      begin
        PokeAccess::MenuReturn.over(again) { yield }
      ensure
        @scene = nil
        @rows = nil
        unwrap(bmp.class) if wrapped
      end
    end

    # The screen's scene and its legend's bitmap, or nils.
    def self.legend_of(screen)
      scene = PokeAccess.ivar(screen, :@scene)
      legend = scene ? PokeAccess.sprite(scene, "legend") : nil
      [scene, legend ? legend.bitmap : nil]
    rescue StandardError => e
      PokeAccess.swallowed(e)
      [nil, nil]
    end

    # Makes draw_text on bmp's class record each text drawn on bmp itself; false where it is wrapped already or cannot
    # be.
    def self.wrap(bmp, rows)
      klass = bmp.nil? ? nil : bmp.class
      return false if klass.nil? || klass.method_defined?(:draw_text__pa_radar)
      klass.send(:alias_method, :draw_text__pa_radar, :draw_text)
      klass.send(:define_method, :draw_text) do |*args|
        rows.push([args[4], args[0], args[1]]) if equal?(bmp) && args.length >= 5
        draw_text__pa_radar(*args)
      end
      true
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # Puts the class's own draw_text back.
    def self.unwrap(klass)
      klass.send(:alias_method, :draw_text, :draw_text__pa_radar)
      klass.send(:remove_method, :draw_text__pa_radar)
    rescue StandardError => e
      PokeAccess.swallowed(e)
    end

    # Runs scene's legend repaint (the block) noting the item whose icon it draws beside the text for a chain's next
    # encounter (held_item), then the species pinned on the map, which it draws as an icon in the corner.
    def self.repainting(scene = nil)
      @repainting = true
      yield
    ensure
      @repainting = false
      fixed_species(scene)
    end

    # The species the "fixed_icon" sprite shows after a repaint, recorded as the legend's last line: its name, not
    # caught while the icon is greyed, and no name while it is a silhouette.
    def self.fixed_species(scene)
      rows = @rows
      icon = scene ? PokeAccess.sprite(scene, "fixed_icon") : nil
      return unless rows && icon && icon.visible
      if (icon.color.alpha rescue 0) > 0
        line = PokeAccess::I18n.t(:radar_fixed_shadow)
      else
        name = PokeAccess::Data.species_name(icon.species)
        return if name.nil? || name.to_s.empty?
        grey = (icon.tone.gray rescue 0) > 0 ? PokeAccess::I18n.t(:dex_not_caught) : nil
        line = PokeAccess::I18n.t(:radar_fixed, :sp => [name, grey].compact.join(", "))
      end
      rows.push([line, 0, FIXED_ROW])
    rescue StandardError => e
      PokeAccess.swallowed(e)
    end

    # The held item a repaint draws as an icon, recorded as one more line under the legend's text.
    def self.held_item(item)
      rows = @rows
      return unless @repainting && rows
      name = PokeAccess::Data.item_name(item)
      rows.push([PokeAccess::I18n.t(:radar_item, :item => name), 0, ITEM_ROW]) if name && !name.to_s.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
    end

    # Reads the legend drawn since the last frame, its last repaint alone; with nothing drawn, the last one if it is due
    # again.
    def self.pulse
      scene = @scene
      rows = @rows
      return if scene.nil? || rows.nil?
      return repeat(scene) if rows.empty?
      drawn = last_repaint(rows)
      rows.clear
      read(scene, lines(drawn))
    rescue StandardError => e
      PokeAccess.swallowed(e)
    end

    # The chunks of the last repaint among those recorded: a repaint starts again from the top.
    def self.last_repaint(rows)
      start = 0
      rows.each_with_index { |r, i| start = i if i > 0 && r[2].to_i < rows[i - 1][2].to_i - 4 }
      rows[start, rows.length - start]
    end

    # The drawn chunks as lines, top to bottom, each its chunks joined in paint order with its bars read as stops and its
    # stars counted; a chunk's shadow, drawn just before it with the same text, is left out.
    def self.lines(rows)
      kept = []
      rows.each_with_index do |r, i|
        nxt = rows[i + 1]
        kept.push(r) unless nxt && nxt[0].to_s == r[0].to_s
      end
      kept.map { |r| r[2] }.uniq.map do |y|
        text = kept.select { |r| r[2] == y }.map { |r| r[0].to_s }.join
        text = text.gsub(STARS) { |run| PokeAccess::I18n.t(:stars_count, :n => run.scan(/./m).length) }
        PokeAccess.sentences(text.split(" | ").map { |part| PokeAccess.clean(part) })
      end.reject { |l| l.empty? }
    end

    # The legend as said: its lines less the key lines while hints are left out, with the cursor's place.
    def self.said(scene, lines)
      shown = PokeAccess::Verbosity.hints? ? lines : lines.reject { |l| l =~ HINT }
      text = PokeAccess.sentences(shown.map { |l| PokeAccess::KeyHints.localize(l) })
      sels = PokeAccess.ivar(scene, :@sels) || []
      return text if sels.empty? || text.empty?
      PokeAccess::Verbosity.list_entry(text, PokeAccess.ivar(scene, :@selidx).to_i + 1, sels.length)
    end

    # The page encounter_list_ui left for the info key, while the screen has encounter types to show.
    def self.page_info(scene)
      PokeAccess.ivar(scene, :@eLength).to_i > 0 ? PokeAccess::Info.info_text : nil
    end

    # Says a repainted legend: queued behind the page just drawn, which the info key keeps ahead of it, else cutting
    # in unless it says of the same place what was said last.
    def self.read(scene, lines)
      return if lines.empty?
      page = [PokeAccess.ivar(scene, :@index), PokeAccess.ivar(scene, :@eLength)]
      turned = PokeAccess::Cursor.changed?(scene, :radar_page, page)
      @page_info = page_info(scene) if turned
      PokeAccess::Info.set_info(:text, PokeAccess.sentences([@page_info, PokeAccess.sentences(lines)]))
      t = said(scene, lines)
      back = PokeAccess::Cursor.again?(scene, :radar_legend)
      @shown = [PokeAccess.ivar(scene, :@selidx), t]
      fresh = PokeAccess::Cursor.changed?(scene, :radar_legend, @shown)
      return if t.empty? || !(fresh || turned)
      PokeAccess.speak(t, !(turned || back))
      PokeAccess::Cursor.said(scene, :radar_legend)
    end

    # The legend as last said, once it is due again with no repaint to read.
    def self.repeat(scene)
      return unless PokeAccess::Cursor.again?(scene, :radar_legend)
      PokeAccess::Cursor.announce(scene, :radar_legend, @shown) { @shown[1] }
    end
  end
end

PokeAccess::Hooks.around_hook("EncounterList_Screen", :pbStartScreen, :optional => true) do |screen, nxt, _a|
  PokeAccess::Buscasalvaje.running(screen) { nxt.call }
end
PokeAccess::Frame.each_pulse { PokeAccess::Buscasalvaje.pulse }
PokeAccess::Hooks.around_hook("EncounterList_Scene", :update_legend, :optional => true) do |s, nxt, _a|
  PokeAccess::Buscasalvaje.repainting(s) { nxt.call }
end
PokeAccess::Hooks.wrap_singleton("GameData::Item", :icon_filename, "radar_held_item", :before) do |args, _r|
  PokeAccess::Buscasalvaje.held_item(args[0])
end
