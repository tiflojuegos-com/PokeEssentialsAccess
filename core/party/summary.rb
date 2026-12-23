module PokeAccess
  # Summary screen helpers shared by the gen-6 reader (gen6/summary_g6.rb), the modern one (v21/summary_v21.rb)
  # and profiles with a summary of their own.
  module Summary
    @single_page = false

    # Whether a pokemon is an egg, under either era's question.
    def self.egg?(pk)
      return false unless pk
      (pk.egg? rescue (pk.isEgg? rescue false)) ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # The marks an egg's picture shows besides being an egg: none on a stock screen; a plugin that tints a shiny
    # egg's icons overrides it.
    def self.egg_marks(_pk)
      []
    end

    # The marks set on a Pokemon, which every page paints, as a sentence, or nil; a profile whose summary leaves them out
    # overrides it.
    def self.marks_line(pk)
      marks = PokeAccess::Marking.shown(pk)
      marks.empty? ? nil : PokeAccess::I18n.t(:mk_list, :list => marks.join(", "))
    end

    # Speaks the egg page as painted: memo, item, origin, how close it is to hatching and the marks set. The capture is
    # taken before the egg check, since left armed it would collect the next screen's strings.
    # param pairs the page's capture, already taken, as [text, source] pairs; nil takes it here
    def self.say_egg_page(scene, pk, pairs = nil)
      pairs ||= PokeAccess::PaintCapture.take_pairs(:summary_egg)
      rows = pairs.map { |r| r[0] }
      return unless egg?(pk)
      t = PokeAccess::PaintCapture.text(rows)
      t = PokeAccess::I18n.t(:sm_egg) if t.to_s.strip.empty?
      parts = egg_marks(pk).dup
      parts.push(t, marks_line(pk))
      speak_page(scene, pk, :egg, PokeAccess.sentences(parts), true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Speaks a summary page and points the info key at its Pokemon: queued on opening, interrupting after, silent
    # on a redraw of the same page; another Pokemon is named first unless the page names it.
    # param page what tells the pages of one Pokemon apart: its number, or the page id of a plugin summary
    # param named true for a page whose text starts with the Pokemon (the data sheet, the egg page)
    def self.speak_page(scene, pk, page, text, named = false)
      return if pk.nil? || text.nil? || text.to_s.empty?
      last = PokeAccess.ivar(scene, :@access_page_key)
      key = [pk.object_id, page, text]
      return if key == last
      scene.instance_variable_set(:@access_page_key, key)
      PokeAccess::Info.set_info(:pokemon, pk)
      switched = !last.nil? && last[0] != pk.object_id
      PokeAccess.speak(switched && !named ? "#{whose(pk)}. #{text}" : text, !last.nil?, :menu)
    end

    # Forgets the page last spoken so its next redraw is read again, as a turn (the Pokemon is kept).
    def self.forget_page(scene)
      last = PokeAccess.ivar(scene, :@access_page_key)
      scene.instance_variable_set(:@access_page_key, last ? [last[0], nil, nil] : nil)
    end

    # A value the summary paints as a Pokedex number: three or four digits, or the question marks of one
    # outside every dex the player has.
    DEX_VALUE = /\A(\d{3,4}|\?{3})\z/

    # The Pokedex number page one paints, or nil: the value on the Dex label's row, else (a label drawn in the
    # background) the topmost value on the right half.
    # param pairs page one's capture, as take_pairs gives it (text, source, x, y)
    def self.painted_dex_number(pairs)
      rows = (pairs || []).select { |r| r[2].is_a?(Numeric) && r[3].is_a?(Numeric) }
      label = rows.find { |r| r[0].to_s =~ /dex/i }
      cands = if label
                rows.select { |r| (r[3] - label[3]).abs <= 8 && r[2] > label[2] }
              else
                half = (Graphics.width rescue 512) / 2
                rows.select { |r| r[2] > half }.sort_by { |r| r[3] }[0, 1]
              end
      v = cands.map { |r| PokeAccess.clean(r[0]) }.find { |t| t =~ DEX_VALUE }
      v ? PokeAccess::DexEntry.unknown_marks(v) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whose page it is, as the header shows it: the name with its sex sign, and the level.
    def self.whose(pk)
      PokeAccess::I18n.t(:sum_whose, :name => "#{pk.name}#{PokeAccess::Party.sign_phrase(pk)}", :level => pk.level)
    end

    # A slot of the moves page by name, for the reorder cursor: the move in it, empty, or the page's exit
    # row past the four.
    def self.move_slot_name(pk, i)
      return PokeAccess::I18n.t(:sm_exit) if i == 4
      return nil unless pk && i
      m = (pk.moves[i] rescue nil)
      id = m ? PokeAccess::MoveInfo.id_of(m) : nil
      return PokeAccess::I18n.t(:sm_empty_slot) unless PokeAccess::MoveInfo.real_id?(id)
      nm = (m.name rescue nil)
      nm = (PokeAccess::Data.move_name(id) rescue nil) if nm.nil? || nm.to_s.empty?
      (nm.nil? || nm.to_s.empty?) ? PokeAccess::I18n.t(:info_move) : nm.to_s
    end

    # Clears the move-reorder tracking, so a new summary does not compare against a stale swap state.
    def self.reset_reorder
      @reorder_sw = nil
      @reorder_idx = nil
      @reorder_back = false
    end

    # Speaks the move reorder from movesel and movepresel each frame: pick-up, position, and placed or cancelled.
    # Called from pbUpdate, where Input still holds the back key that tells a cancel from a drop.
    def self.reorder_poll(scene)
      mp = PokeAccess.sprite(scene, "movepresel")
      ms = PokeAccess.sprite(scene, "movesel")
      return if mp.nil? || ms.nil?
      pk = PokeAccess.ivar(scene, :@pokemon)
      sw = mp.visible ? true : false
      idx = (ms.index rescue nil)
      if sw != @reorder_sw
        prev = @reorder_sw
        @reorder_sw = sw
        @reorder_idx = idx
        return if prev.nil?
        if sw
          @reorder_back = false
          picked = PokeAccess::I18n.t(:sm_reorder, :name => move_slot_name(pk, (mp.index rescue idx)))
          PokeAccess.speak(PokeAccess::Verbosity.with_hint(picked, PokeAccess::I18n.t(:sm_reorder_hint)), true)
        elsif @reorder_back || idx == 4
          PokeAccess.speak(PokeAccess::I18n.t(:sm_reorder_cancel), true)
        else
          PokeAccess.speak(PokeAccess::I18n.t(:sm_placed, :n => (idx ? idx + 1 : '?')), true)
        end
        return
      end
      @reorder_back = true if sw && (Input.trigger?(Input::B) rescue false)
      return unless sw && idx != @reorder_idx
      @reorder_idx = idx
      return PokeAccess.speak(PokeAccess::I18n.t(:sm_exit), true) if idx == 4
      nm = move_slot_name(pk, idx)
      PokeAccess.speak(PokeAccess::I18n.t(:sm_position, :n => idx + 1) + (nm ? ", " + nm : ""), true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A ribbon as [name, description], from GameData::Ribbon or gen-6's PBRibbons, or nil.
    def self.ribbon_parts(id)
      return nil unless id
      r = (GameData::Ribbon.get(id) rescue nil)
      return [(r.name rescue nil), (r.description rescue nil)] if r
      name = (PBRibbons.getName(id) rescue nil)
      return nil if name.nil? || name.to_s.empty?
      [name, (PBRibbons.getDescription(id) rescue nil)]
    end

    # A painted key hint: a bracketed key ("[C]: Descripcion") or a sentence that asks for one. Pages composed
    # from the data leave these out, so they are read from the paint.
    HINT = PokeAccess::KeyHints::HINT

    # The key hints among a page's painted lines, each as one sentence: a hint line that does not end a sentence
    # is joined to the next.
    def self.page_hints(lines)
      rows = Array(lines).map { |l| PokeAccess.clean(l.to_s) }.reject { |l| l.empty? }
      out = []
      i = 0
      while i < rows.length
        if rows[i] =~ HINT
          h = rows[i]
          while h !~ /[.!?:]\z/ && h !~ /\A\[/ && i + 1 < rows.length && rows[i + 1] !~ HINT
            i += 1
            h = "#{h} #{rows[i]}"
          end
          out.push(PokeAccess::KeyHints.localize(h =~ /[.!?]\z/ ? h : "#{h}.", nil, true))
        end
        i += 1
      end
      out
    end

    # A page's text with the key hints it paints after it, while key hints are said.
    def self.with_hints(text, lines)
      return text if text.nil? || !PokeAccess::Verbosity.hints?
      hints = page_hints(lines)
      return text if hints.empty?
      "#{text.to_s.strip} #{hints.join(' ')}"
    end

    # The ribbon cell under the cursor (four to a row, scrolled by @ribbonOffset), as ribbon_line says it.
    def self.ribbon_cell_text(scene, id)
      idx = (PokeAccess.sprite(scene, "ribbonsel").index rescue nil)
      return ribbon_line(id) unless idx.is_a?(Integer)
      ribbon_line(id, PokeAccess.ivar_i(scene, :@ribbonOffset) + idx / 4, idx % 4)
    end

    # A cell of a ribbon grid: the ribbon, or that it is empty, and its row and column, counted from 0, when known.
    # Medium adds the place, full the description; the info key keeps all of it.
    def self.ribbon_line(id, row = nil, col = nil)
      pos = row ? PokeAccess::I18n.t(:pc_pos, :row => row + 1, :col => col + 1) : ""
      name, desc = ribbon_parts(id)
      head = name.nil? || name.to_s.empty? ? PokeAccess::I18n.t(:rb_empty) : name.to_s
      desc = nil if desc.to_s.strip.empty?
      PokeAccess::Info.set_info(:text, (desc ? "#{head}. #{desc}" : head) + pos)
      out = head
      out += ". #{desc}" if desc && PokeAccess::Verbosity.keep?(:ribbon, :full)
      PokeAccess::Verbosity.keep?(:ribbon, :medium) ? out + pos : out
    end

    # Speaks the ribbon grid's pick-up cursor (ribbonpresel) as reorder_poll does the moves: picked up, then
    # placed (queued behind the repainted cell) or cancelled with the back button.
    def self.ribbon_poll(scene)
      sel = PokeAccess.sprite(scene, "ribbonsel")
      pre = PokeAccess.sprite(scene, "ribbonpresel")
      return if sel.nil? || pre.nil?
      unless sel.visible
        @ribbon_carry = nil
        return
      end
      carrying = pre.visible ? true : false
      if carrying != @ribbon_carry
        prev = @ribbon_carry
        @ribbon_carry = carrying
        return if prev.nil?
        if carrying
          @ribbon_back = false
          PokeAccess.speak(PokeAccess::Verbosity.with_hint(PokeAccess::I18n.t(:rb_picked), PokeAccess::I18n.t(:rb_picked_hint)), true)
        else
          PokeAccess.speak(PokeAccess::I18n.t(@ribbon_back ? :rb_cancel : :rb_placed), @ribbon_back)
        end
        return
      end
      @ribbon_back = true if carrying && (Input.trigger?(Input::B) rescue false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The type the moves page draws a move with: display_type where the move has it (Hidden Power's own type), else the
    # plain one; a gen-6 page that works out Hidden Power's overrides it.
    def self.shown_type(m, pk)
      m.respond_to?(:display_type) ? m.display_type(pk) : m.type
    end

    # Yields (name, pp, total_pp, type name, move) for each real move of a pokemon, under either era's names. The type
    # is the one the page draws (shown_type); name and type pass through MoveInfo.painted.
    def self.each_real_move(pk)
      (pk.moves rescue []).each do |m|
        id = m ? PokeAccess::MoveInfo.id_of(m) : nil
        next unless PokeAccess::MoveInfo.real_id?(id)
        nm = (m.name rescue nil)
        nm = (PokeAccess::Data.move_name(id) rescue nil) if nm.nil? || nm.to_s.empty?
        nm = PokeAccess::I18n.t(:info_move) if nm.nil? || nm.to_s.empty?
        pp = (m.pp rescue nil)
        tot = PokeAccess.attr_of(m, :totalpp, :total_pp)
        ty = (PokeAccess::Data.type_name(shown_type(m, pk)) rescue nil)
        ty = (PokeAccess::Data.move_type_name(id) rescue nil) if ty.nil? || ty.to_s.empty?
        nm, ty = PokeAccess::MoveInfo.painted(m, nm.to_s, ty)
        yield(nm.to_s, pp, tot, ty, m)
      end
    end

    # The trainer memo as a page paints it: the memo heading and one sentence per painted line, or nil when
    # nothing was painted.
    def self.painted_memo(painted)
      lines = Array(painted).join("\n").split(/\r?\n/).map { |l| PokeAccess.clean(l).strip }.reject { |l| l.empty? }
      body = lines.map { |l| l =~ /[.!?:]\z/ ? l : "#{l}." }.join(" ")
      body.empty? ? nil : "#{PokeAccess::I18n.t(:sm_memo)}. #{body}"
    end

    # The summary header's icons: the ball; the state slot (Party.status_slot: fainted, else the status, else active
    # pokerus); cured pokerus, the shiny star and the marks set. "" when the header draws none.
    def self.header_icons(pk)
      parts = []
      b = ball_name(pk)
      parts.push(PokeAccess::I18n.t(:sum_ball, :b => b)) if b
      st = PokeAccess::Party.status_slot(pk, true)
      parts.push(st) if st
      parts.push(PokeAccess::I18n.t(:pk_pokerus_cured)) if pokerus_cured?(pk)
      parts.push(PokeAccess::Party.shiny_word(pk)) if PokeAccess::Party.shiny?(pk)
      parts.push(marks_line(pk))
      parts.compact.join(", ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      ""
    end

    # The name of a Pokemon's ball: modern poke_ball, or gen-6's ballused number turned into its item
    # (pbBallTypeToBall); nil if neither.
    def self.ball_name(pk)
      b = (pk.poke_ball rescue nil)
      if b.nil?
        used = (pk.ballused rescue nil)
        own = used.is_a?(Symbol) && !PokeAccess::Data.item_name(used).nil?
        b = own ? used : (used.nil? ? nil : (pbBallTypeToBall(used) rescue nil))
      end
      return nil if b.nil?
      n = (PokeAccess::Data.item_name(b) rescue nil)
      (n.nil? || n.to_s.empty?) ? nil : n.to_s
    end

    # Whether the Pokemon had pokerus and got over it (stage 2), which the header marks with an icon of its own.
    def self.pokerus_cured?(pk)
      (pk.pokerusStage rescue 0).to_i == 2
    end

    # Page one's trainer lines: original trainer, with the sex the page tints the name with, ID, experience and
    # what the next level needs. "On loan" and question marks with no trainer; no experience for a Shadow Pokemon
    # (the caller adds heart_of).
    # param painted_id the ID the page painted, or nil to pad the Pokemon's own
    def self.trainer_facts(pk, painted_id = nil)
      ot = (pk.owner.name rescue nil) || PokeAccess.attr_of(pk, :ot)
      loaned = ot.nil? || ot.to_s.empty?
      sex = loaned ? nil : ot_sex(pk)
      name = loaned ? PokeAccess::I18n.t(:sum_loaned) : ot
      out = [PokeAccess::I18n.t(:sum_ot, :name => sex ? "#{name}, #{sex}" : name)]
      id = ot_id(pk, loaned, painted_id)
      out.push(PokeAccess::I18n.t(:sum_id, :id => id)) if id
      out.concat(exp_facts(pk))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # The ID trainer_facts says: question marks for a Pokemon on loan, else the one painted or the Pokemon's own; nil on
    # a page that paints none, whose profile overrides this.
    def self.ot_id(pk, loaned, painted_id)
      return PokeAccess::DexEntry.unknown_marks("?????") if loaned
      id = (pk.owner.public_id rescue nil) || PokeAccess.attr_of(pk, :publicID)
      painted_id || (id ? sprintf("%05d", id.to_i) : nil)
    end

    # The experience lines of the page's trainer block: the experience and what the next level needs; none for a Shadow
    # Pokemon. Alone they are the block of a summary that paints no original trainer.
    def self.exp_facts(pk)
      return [] if shadow?(pk)
      exp = (pk.exp rescue nil)
      [exp ? PokeAccess::I18n.t(:sum_exp, :n => exp) : nil, exp_next_fact(pk)].compact
    end

    # What page one paints of the next level: the experience it needs, or nil where it cannot be asked; a page that paints
    # words there for a Pokemon at its level cap overrides this.
    def self.exp_next_fact(pk)
      left = exp_to_next(pk)
      left ? PokeAccess::I18n.t(:sum_exp_next, :n => left) : nil
    end

    # The original trainer's sex by the owner's gender (v19+) or gen-6's otgender, as page one tints the name: blue
    # for a boy, red for a girl; the grey of any other is no sex.
    OT_SEXES = { 0 => :chr_male, 1 => :chr_female }

    # The word for the sex page one tints the original trainer's name with, or nil: none for the grey, nor on a page
    # that paints every name in one colour, whose profile overrides this.
    def self.ot_sex(pk)
      sex = (pk.owner.gender rescue nil)
      sex = PokeAccess.attr_of(pk, :otgender) if sex.nil?
      key = OT_SEXES[sex]
      key ? PokeAccess::I18n.t(key) : nil
    end

    # A value page one paints as a trainer ID: five digits.
    ID_VALUE = /\A\d{5}\z/

    # The trainer ID page one paints, or nil: the five digits right of the ID label on its row, which a page may write
    # other than the Pokemon's own.
    # param pairs page one's capture, as take_pairs gives it (text, source, x, y)
    def self.painted_trainer_id(pairs)
      rows = (pairs || []).select { |r| r[2].is_a?(Numeric) && r[3].is_a?(Numeric) }
      label = rows.find { |r| PokeAccess.clean(r[0]) =~ /\bID\b/i }
      return nil unless label
      cands = rows.select { |r| (r[3] - label[3]).abs <= 8 && r[2] > label[2] }
      cands.map { |r| PokeAccess.clean(r[0]) }.find { |t| t =~ ID_VALUE }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether a Pokemon is a Shadow Pokemon, under either era's question.
    def self.shadow?(pk)
      v = (pk.shadowPokemon? rescue nil)
      v = (pk.isShadow? rescue nil) if v.nil?
      v ? true : false
    end

    # The heart paragraph page one paints for a Shadow Pokemon, from the page's formatted paragraphs, or nil.
    def self.heart_of(pk, memo)
      return nil unless shadow?(pk)
      t = Array(memo).map { |m| PokeAccess.clean(m.to_s) }.reject { |m| m.empty? }.join(" ")
      t.empty? ? nil : t
    end

    # The held item as page one writes it: its name (each one's, where it holds several), or the word for none the
    # page writes in its place.
    def self.item_fact(pk)
      names = PokeAccess::Party.items_shown(pk)
      PokeAccess::I18n.t(:sum_item, :i => names.empty? ? PokeAccess::I18n.t(:sum_none) : names.join(", "))
    end

    # The experience the next level still needs, from the era's growth rate (GameData's, gen-6's PBExperience or an
    # engine's data provider), or nil when it cannot be asked. At the top level every one of them holds that level's
    # value for the next, so the page paints 0.
    def self.exp_to_next(pk)
      lvl = pk.level.to_i
      return pk.growth_rate.minimum_exp_for_level(lvl + 1) - pk.exp.to_i if pk.respond_to?(:growth_rate)
      return PokeAccess::Data.optional(:exp_left, pk) unless defined?(PBExperience)
      PBExperience.pbGetStartExperience(lvl + 1, pk.growthrate) - pk.exp.to_i
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The nature the stats page colours its labels by: a mint's where used (v19 on, v18), else the Pokemon's own. A page
    # that colours them by the own one overrides this.
    def self.stats_nature(pk)
      (pk.nature_for_stats rescue nil) || (pk.calcNature rescue nil) || (pk.nature rescue nil)
    end

    # Keeps whether the page of pk just captured tints the labels of its stats (PaintCapture.tinted_column?).
    def self.note_tint(pk)
      @tint = [pk.object_id, PokeAccess::PaintCapture.tinted_column?]
    end

    # Whether the stats page shows the nature. It hides a Shadow Pokemon's while its heart is shut, or, from v17 to v19,
    # once it opens: told by the labels as that page painted them, else by the heart stage as the rest have it.
    def self.nature_shown?(pk)
      return true unless shadow?(pk)
      tinted = @tint && @tint[0] == pk.object_id ? @tint[1] : nil
      tinted.nil? ? (pk.heartStage rescue 0).to_i <= 3 : tinted
    end

    # The stock gen-6 stats page's rows as [PBStats index, stat name key]: speed, index 3, painted last.
    STAT_ROWS = [[0, :st_hp], [1, :st_atk], [2, :st_def], [4, :st_spatk], [5, :st_spdef], [3, :st_speed]]

    # Each stat's EV and IV as an EV and IV page lists them, in its rows' order (STAT_ROWS unless its engine numbers
    # them otherwise); the page's title and what follows the rows are its game's.
    def self.eviv_rows(pk, rows = STAT_ROWS)
      rows.map do |i, key|
        PokeAccess::I18n.t(:sm_eviv_row, :stat => PokeAccess::I18n.t(key), :ev => pk.ev[i].to_i, :iv => pk.iv[i].to_i)
      end
    end

    # The stats the nature raises and lowers (the stats page colours their labels) as a sentence, or nil: from
    # stat_changes, gen-6's index (raised index / 5, lowered index % 5, in Atk, Def, Spe, SpA, SpD order), or a nature
    # symbol whose stats an engine's data provider knows.
    def self.nature_effect_line(pk)
      return nil unless nature_shown?(pk)
      nat = stats_nature(pk)
      up = down = nil
      if nat.respond_to?(:stat_changes)
        nat.stat_changes.each do |stat, change|
          up = stat if change > 0
          down = stat if change < 0
        end
      elsif nat.is_a?(Integer)
        up = nat / 5 + 1
        down = nat % 5 + 1
        return nil if up == down
      elsif (pair = PokeAccess::Data.optional(:nature_stats, nat))
        up, down = pair
        return nil if up == down
      end
      return nil unless up && down
      PokeAccess::I18n.t(:sm_nature_effect, :up => PokeAccess::Data.stat_name(up), :down => PokeAccess::Data.stat_name(down))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The ability the stats page names, with its description only when the page painted it (full, or the provider's
    # short one); nil with no ability. An Integer or Symbol id is named by the data (Ruby 3's Symbol#name is the id).
    # param painted the strings the page painted; nil or empty when the page was not captured, which keeps it
    def self.ability_line(pk, painted = nil)
      ab = (pk.ability rescue nil)
      return nil if ab.nil? || ab == 0
      bare = ab.is_a?(Integer) || ab.is_a?(Symbol)
      id = bare ? ab : (ab.id rescue ab)
      name = (!bare && ab.respond_to?(:name)) ? ab.name : PokeAccess::Data.ability_name(id)
      return nil if name.nil? || name.to_s.empty?
      desc = (!bare && ab.respond_to?(:description)) ? ab.description : PokeAccess::Data.ability_description(id)
      desc = PokeAccess.clean(desc.to_s)
      unless painted.nil? || painted.empty?
        rows = painted.map { |r| PokeAccess.clean(r.to_s) }
        shown = [desc, PokeAccess.clean(PokeAccess::Data.optional(:ability_summary, id).to_s)]
        desc = shown.find { |d| !d.empty? && rows.include?(d) } || ""
      end
      desc.empty? ? PokeAccess::I18n.t(:sum_ability, :a => name) : PokeAccess::I18n.t(:sum_ability_desc, :a => name, :d => desc)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The word of the category icon a page draws beside each move it lists, or nil: none on a stock page, whose category
    # shows under the move cursor; a profile whose page draws it overrides this.
    def self.listed_category(_pk, _move); nil; end

    # The pp a page writes beside each move it lists, or nil; a profile whose page writes none there overrides this.
    def self.listed_pp(pp, tot)
      pp && tot ? PokeAccess::I18n.t(:mv_pp, :pp => pp, :tot => tot) : nil
    end

    # Lists a pokemon's moves with what the page draws beside each, over each_real_move: the type icon, the category's
    # (listed_category) and the pp (listed_pp).
    # param categorized true for a page that draws the category icons in every game, as v22's does
    def self.moves_text(pk, categorized = false)
      return nil unless pk && pk.moves
      out = []
      each_real_move(pk) do |nm, pp, tot, ty, m|
        parts = [[nm, :brief]]
        parts.push([PokeAccess::I18n.t(:mv_type, :t => ty), :medium]) if ty && !ty.to_s.empty?
        cat = listed_category(pk, m) || (categorized ? PokeAccess::MoveInfo.category_word((m.display_category(pk) rescue nil)) : nil)
        parts.push([cat, :full], [listed_pp(pp, tot), :brief])
        out.push(PokeAccess::Verbosity.line(:summary_move, parts, ". "))
      end
      out.empty? ? PokeAccess::I18n.t(:sm_no_moves) : PokeAccess::I18n.t(:sm_moves, :list => out.join(", "))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The Pokemon's own types, which the page with the move cursor draws above the moves; a profile whose page draws
    # none overrides it with none.
    def self.detail_types(pk)
      PokeAccess::Data.pokemon_types(pk)
    end

    # The move cursor or the ribbon grid opens: the page is forgotten, so the redraw that ends them is read again, and
    # the first move's detail says the Pokemon's types once more.
    def self.open_cursor(scene)
      forget_page(scene)
      scene.instance_variable_set(:@access_detail_typed, nil)
    end

    # The focused move as the page with the move cursor paints it: line, the first since the cursor opened after the
    # Pokemon's own types. The move said is then the one the choice is on (see forget_loop).
    def self.move_detail(scene, pk, line)
      scene.instance_variable_set(:@access_forget_back, nil)
      return line if PokeAccess.ivar(scene, :@access_detail_typed)
      scene.instance_variable_set(:@access_detail_typed, true)
      types = detail_types(pk)
      types.empty? ? line : PokeAccess.sentences([PokeAccess::I18n.t(:sum_type, :t => types.join(' ')), line])
    end

    # The move-to-forget prompt: the move being learned, that one is to be forgotten and the moves; for a move an item
    # asks for (an Ether's), whose question the game puts first, the moves alone.
    def self.forget_prompt(scene, move_to_learn)
      moves = moves_text(PokeAccess.ivar(scene, :@pokemon))
      return moves if PokeAccess.ivar(scene, :@access_choosing_move)
      name = PokeAccess::MoveInfo.real_id?(move_to_learn) ? PokeAccess::Data.move_name(move_to_learn).to_s : ""
      learn = name.empty? ? nil : PokeAccess::I18n.t(:sm_learn, :move => name)
      PokeAccess.sentences([learn, PokeAccess::I18n.t(:sm_choose_forget), moves])
    end

    # Runs the move-to-forget loop after its prompt. The loop keeps its choice to itself and starts it over each time,
    # the painted cursor staying where it was, so a loop that starts again (a refused HM, a B under an Ether's question)
    # ends its prompt on the move chosen now.
    def self.forget_loop(scene, move_to_learn)
      forget_page(scene)
      again = PokeAccess.ivar(scene, :@access_forget_back)
      unless again
        scene.instance_variable_set(:@access_forget_from, forget_cursor(scene))
      end
      said = [forget_prompt(scene, move_to_learn), again ? forget_focus(scene, move_to_learn) : nil]
      PokeAccess.speak(PokeAccess.sentences(said), false)
      ret = yield
      scene.instance_variable_set(:@access_forget_back, true)
      ret
    end

    # The row the page that asks which move to forget paints its cursor on.
    def self.forget_cursor(scene)
      (PokeAccess.sprite(scene, "movesel").index rescue 0).to_i
    end

    # The move the move-to-forget loop is on, now the info key's too: one of the four with its place, or the one being
    # learned. A loop started again is on the move it starts from until the cursor moves; the painted cursor says it after.
    def self.forget_focus(scene, move_to_learn)
      pk = PokeAccess.ivar(scene, :@pokemon)
      at = if PokeAccess.ivar(scene, :@access_forget_back)
             PokeAccess.ivar_i(scene, :@access_forget_from)
           else
             forget_cursor(scene)
           end
      known = at < 4
      move = known ? (pk.moves[at] rescue nil) : (::Pokemon::Move.new(move_to_learn) rescue nil)
      PokeAccess::Info.set_info(:move, move) if move
      return PokeAccess::Data.move_name(move_to_learn) unless known
      "#{PokeAccess::I18n.t(:sm_position, :n => at + 1)}, #{move_slot_name(pk, at)}"
    end

    # Whether this game's summary is a single redrawn page (set true by a profile with such a summary),
    # suppressing the generic per-page reads.
    def self.single_page; @single_page; end

    # Marks the summary as single-page (called from a game file).
    def self.single_page=(v); @single_page = v; end
  end
end

# Arms the egg page's capture under either class name: afresh on drawPage, the dispatcher, and on drawPageOne
# unless drawPage already did, so its header stays in (hooks on the nested drawPageOneEgg are skipped).
# say_egg_page takes it.
PokeAccess::Hooks.variants(["PokemonSummaryScene", "PokemonSummary_Scene"], :drawPageOne, "summary_egg") do |cname|
  a = PokeAccess::Hooks.before_hook(cname, :drawPageOne, :optional => true) do
    PokeAccess::PaintCapture.arm(:summary_egg) unless PokeAccess::PaintCapture.armed?(:summary_egg)
  end
  b = PokeAccess::Hooks.before_hook(cname, :drawPage, :optional => true) { PokeAccess::PaintCapture.arm(:summary_egg) }
  a || b
end

# Entering the move cursor or the ribbon grid, and the loop that asks which move to forget.
PokeAccess::Engine.scene_classes("PokemonSummary_Scene", "PokemonSummaryScene").each do |cn|
  %w[pbMoveSelection pbRibbonSelection].each do |m|
    PokeAccess::Hooks.before_hook(cn, m.to_sym, :optional => true) { |s, _a| PokeAccess::Summary.open_cursor(s) }
  end
  PokeAccess::Hooks.around_hook(cn, :pbChooseMoveToForget) do |s, nxt, args|
    PokeAccess::Summary.forget_loop(s, args[0]) { nxt.call }
  end
end

# An item that restores a move's PP (an Ether) asks for the move on the move-to-forget scene, under its own question:
# marked on that scene, so its prompt is not the one for forgetting.
PokeAccess::Engine.scene_classes("PokemonSummaryScreen", "PokemonSummary").each do |cn|
  PokeAccess::Hooks.before_hook(cn, :pbStartChooseMoveScreen, :optional => true) do |s, _a|
    scene = PokeAccess.ivar(s, :@scene)
    scene.instance_variable_set(:@access_choosing_move, true) if scene
  end
end
