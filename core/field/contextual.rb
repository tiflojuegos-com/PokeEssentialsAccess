module PokeAccess
  # What the info key reads: the focused move, item, Pokemon, trainer or foe, or a ready line; and, with Ctrl, the
  # focused row whole.
  module Info
    @map_owners = []
    @published = 0

    # Stores what the info key reads next and the focused row for Ctrl+T.
    # param kind one of :move/:item/:pokemon/:trainer/:battle_foe/:text (a ready string)/:message (the dialogue's open
    #   message)/:map (map_text)
    # param row the focused row at full verbosity, a Proc for a panel that changes in place, or nil for no row
    def self.set_info(kind, data, row = nil)
      @kind = kind
      @data = data
      @row = row
      @row_windows = []
      @asking = false
      @stamp = (@published += 1)
    end

    # Marks who holds the info key: another one with each set_info, the earlier one again as kept gives the key back.
    def self.stamp; @stamp; end

    # Adds a standing window that belongs to the focused row (a shop's count in the bag) to what Ctrl+T says, until
    # the next set_info; one text per slot.
    def self.add_to_row(text, slot)
      return if text.nil? || text.to_s.strip.empty?
      @row_windows ||= []
      return if @row_windows.include?([slot, text.to_s])
      @row_windows = @row_windows.reject { |r| r[0] == slot }
      @row_windows.push([slot, text.to_s])
    end

    # Takes a standing window off the focused row, once it shows nothing.
    def self.drop_from_row(slot)
      @row_windows = (@row_windows || []).reject { |r| r[0] == slot }
    end

    # Whether a line on show is on the keys (while_shown, asked_over) and nothing else has been published since.
    def self.asking?; @asking ? true : false; end

    # The line on show (while_shown, asked_over), whoever answers T over it, or nil.
    def self.shown_line; @asking ? @row : nil; end

    # The option focused in a list that a line on show opened (while_shown, asked_over): Ctrl+T says it after the line.
    def self.option(text)
      add_to_row(text, :option) if @asking
    end

    # What Ctrl+T says: the focused row whole and its windows, or nil where the screen published no row.
    def self.row_text
      row = @row.is_a?(Proc) ? @row.call : @row
      return nil if row.nil? || row.to_s.strip.empty?
      PokeAccess.sentences([row].concat((@row_windows || []).map { |r| r[1] }))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Forgets the battle's info (move, foe, ready line) when the fight ends; field info stays.
    def self.clear_combat
      PokeAccess::MoveInfo.forget_shown
      set_info(nil, nil) if @kind == :move || @kind == :battle_foe || @kind == :text
    end

    # Forgets a ready line when the screen that published it closes; a Pokemon or an item stays.
    def self.clear_text
      set_info(nil, nil) if @kind == :text
    end

    # Runs a block and leaves the info key and the focused row as they were before it: a screen opened over another,
    # which says nothing anew when it comes back.
    def self.kept
      was = [@kind, @data, @row, @row_windows, @asking, @stamp]
      yield
    ensure
      @kind, @data, @row, @row_windows, @asking, @stamp = was
    end

    # Runs a block with a line on the info key and Ctrl+T while what shows it is up, and gives both back as they were; a
    # blank line leaves them alone.
    # param kind :text, or :message for the game's dialogue
    def self.while_shown(line, kind = :text)
      kept do
        unless line.to_s.strip.empty?
          set_info(kind, line, line)
          @asking = true
        end
        yield
      end
    end

    # Runs a block with the question of a menu opened on what is focused (a Pokemon's actions): Ctrl+T says it, with the
    # option, and T goes on with what is focused; both are given back as they were. With nothing on T it says the
    # question too (while_shown).
    def self.asked_over(line)
      return while_shown(line) { yield } if @kind.nil?
      kept do
        unless line.to_s.strip.empty?
          @row = line
          @row_windows = []
          @asking = true
        end
        yield
      end
    end

    # The text of the stored info.
    def self.info_text
      case @kind
      when :move       then move_info(@data)
      when :item       then item_info(@data)
      when :pokemon    then pokemon_info(@data)
      when :trainer    then trainer_info
      when :battle_foe then PokeAccess::Battle.foe_info
      when :text       then @data
      when :message    then owner_line || @data
      when :map        then map_text
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Registers an owner of the info key on the map under a name (registering a name again replaces it): a block
    # answering its line, that line in an array to go before the rest's (map_text), or nil to pass. Owners are asked in order
    # (the puzzles first, then the profiles' screens over the map) only when the key is pressed; with first, before every
    # other (the free camera's).
    def self.map_owner(name, first = false, &blk)
      i = @map_owners.index { |o| o[0] == name }
      if i
        @map_owners[i] = [name, blk]
      elsif first
        @map_owners.unshift([name, blk])
      else
        @map_owners.push([name, blk])
      end
    end

    # What the info key says on the map: the first owner that answers, else where the last forced move left the player
    # while they stand there (ForcedMove.line) and then where each press leaves them on terrain that moves them by
    # itself (forced_ways), either alone when the other is not, else the trainer. An owner answering its line in an array
    # says it before what the rest would, instead of in its place.
    def self.map_text
      before = []
      owned = owner_line(before)
      return owned if owned
      lines = [PokeAccess::ForcedMove.line, forced_ways].compact
      usual = lines.empty? ? trainer_info : lines.join("; ")
      before.empty? ? usual : PokeAccess.sentences(before.push(usual))
    end

    # The line of the first owner that answers one, after the arrays answered up to it, or nil. Under a message it goes
    # before the message, which may be asking about it: a card table, a quiz's clues, a puzzle.
    # param before takes those arrays
    def self.owner_line(before = [])
      @map_owners.each do |name, fn|
        begin
          t = fn.call
        rescue StandardError => e
          PokeAccess.log_once("map_owner_#{name}", e)
          t = nil
        end
        next before.concat(t) if t.is_a?(Array)
        return PokeAccess.sentences(before.push(t)) if t && !t.to_s.empty?
      end
      nil
    end

    # The presses up, right, down and left in the order said.
    WAY_ORDER = [8, 6, 2, 4]

    # Where each press leaves the player when one of them is carried on past the tile it steps to (ice, a spin tile,
    # a slider, a current: Routes::Moves.step's :slide or :carry), "up: 4 up; right: 3 right and 2 down; ...", the
    # pressed way's tiles first, a doorway or a map edge out as the exit; nil where every press is a plain step.
    def self.forced_ways
      p = $game_player
      return nil unless p && $game_map
      moves = PokeAccess::Routes::Moves
      lvl = PokeAccess::Pathfinder.flat_level
      dirs = PokeAccess::Routes::DIRS
      steps = WAY_ORDER.map { |d| [d, moves.step(p.x, p.y, lvl, dirs.find { |v| v[2] == d }, moves::LEDGE)] }
      return nil unless steps.any? { |_d, s| s && (s.kind == :slide || s.kind == :carry) }
      steps.map do |d, s|
        s && s.kind != :exit ? way_line(d, s.x - p.x, s.y - p.y) : way_line(d, 0, 0, exit_way?(p.x, p.y, lvl, d))
      end.join("; ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # One press's part of forced_ways: its way, then the tiles it leaves the player from where they stand (dx, dy),
    # along the way pressed first, else the exit it leads out by (out) or that it does not move them.
    def self.way_line(d, dx, dy, out = false)
      text = PokeAccess::Routes::Text
      legs = []
      legs.push(text.leg(dx < 0 ? 4 : 6, dx.abs)) if dx != 0
      legs.push(text.leg(dy < 0 ? 8 : 2, dy.abs)) if dy != 0
      legs.reverse! if d == 8 || d == 2
      to = legs.empty? ? PokeAccess::I18n.t(out ? :loc_exit : :loc_way_still) : text.and_list(legs)
      PokeAccess::I18n.t(:loc_way, :dir => text.dir(d), :to => to)
    end

    # Whether a press from (x,y) at level lvl toward d goes through a doorway (Routes::Planner.transfer_press?) or
    # off the map by an edge that leads on, which Routes::Moves.step answers as no move.
    def self.exit_way?(x, y, lvl, d)
      PokeAccess::Routes::Planner.transfer_press?(x, y, lvl, d) || edge_exit?(x, y, d)
    end

    # Whether a press from the border tile (x,y) toward d steps off the map by an edge that leads to another, the step
    # open as the engine says (Locator.connection_edges, Locator.edge_open?).
    def self.edge_exit?(x, y, d)
      loc = PokeAccess::Locator
      loc.connection_edges.values.any? do |tiles|
        tiles.any? { |w| w[0] == x && w[1] == y && w[2] == d && loc.edge_open?(w) }
      end
    end

    #builders

    # Describes a move: type, category, power, accuracy, pp and description, each field from the move object or
    # else PokeAccess::Data, the type and category of the fight menu's focused move as it painted them (MoveInfo.shown);
    # the wording is MoveInfo.leveled's. A move with no pp count (a total of 0, as a Z-move's)
    # has its pp left out, as fight menus paint none for it.
    # param reading the verbosity reading a screen says it as; nil (the info key) for the whole line
    def self.move_info(m, reading = nil)
      return nil unless m
      mid  = PokeAccess::MoveInfo.id_of(m)
      bd   = (m.basedamage rescue nil); bd  = PokeAccess::Data.move_power(mid) if bd.nil?
      acc  = (m.accuracy rescue nil);   acc = PokeAccess::Data.move_accuracy(mid) if acc.nil?
      name = (m.name rescue nil); name = (PokeAccess::Data.move_name(mid) || PokeAccess::I18n.t(:info_move)) if name.nil? || name.to_s.empty?
      pp   = (m.pp rescue nil)
      tot  = PokeAccess.attr_of(m, :totalpp, :total_pp)
      tot  = nil unless tot.to_i > 0
      desc = PokeAccess::Data.move_description(mid)
      tipo, cat = PokeAccess::MoveInfo.shown(m)
      ty   = (m.type rescue nil)
      tipo = (PokeAccess::Data.type_name(ty) rescue nil) if tipo.nil? && ty
      tipo = PokeAccess::Data.move_type_name(mid) if tipo.nil? || tipo.to_s.empty?
      cat ||= PokeAccess::MoveInfo.category_word(PokeAccess::MoveInfo.category_of(m))
      PokeAccess::MoveInfo.leveled(reading, name.to_s, tipo, bd, acc, :cat => cat, :pp => pp, :total_pp => tot, :desc => desc)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      (PokeAccess::Data.move_name(PokeAccess::MoveInfo.id_of(m)) || PokeAccess::I18n.t(:info_move))
    end

    # Describes an item: name and description (the one a screen noted, else PokeAccess::Data's), plus the move a
    # TM/HM teaches.
    def self.item_info(itemid)
      name = item_name_for(itemid)
      desc = noted_item_desc(itemid) || item_desc_for(itemid)
      parts = [name, desc].reject { |x| x.nil? || x.to_s.strip.empty? }
      mv = machine_move(itemid)
      if mv
        mname = PokeAccess::Data.move_name(mv)
        mdesc = PokeAccess::Data.move_description(mv)
        if mname
          teaching = PokeAccess::I18n.t(:it_teaches, :move => mname)
          same_description = PokeAccess.clean(mdesc) == PokeAccess.clean(desc)
          parts.push(teaching + (same_description ? "." : ". #{mdesc}"))
        end
      end
      PokeAccess.sentences(parts)
    end

    # The move a TM/HM/TR teaches, or nil for a normal item, on either era.
    def self.machine_move(itemid)
      if (pbIsMachine?(itemid) rescue false)
        mv = PokeAccess::Data.optional(:machine_move, itemid)
        return mv if mv && (!mv.respond_to?(:>) || mv > 0)
      end
      if defined?(GameData) && defined?(GameData::Item)
        it = (GameData::Item.get(itemid) rescue nil)
        mv = (it && it.respond_to?(:move) ? it.move : nil)
        return mv if mv
      end
      nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The item name, via the engine's data provider.
    def self.item_name_for(itemid)
      PokeAccess::Data.item_name(itemid)
    end

    # The item description, via the engine's data provider (empty reads as nil so a caller can fall back).
    def self.item_desc_for(itemid)
      d = PokeAccess::Data.item_description(itemid)
      (d && !d.to_s.empty?) ? d : nil
    end

    # Remembers the description a screen shows for an item id, read ahead of the generic lookup.
    def self.note_item_desc(id, desc); @idesc = (desc && !desc.to_s.empty?) ? [id, desc] : nil; end

    # The remembered description if it is for this item, else nil.
    def self.noted_item_desc(id); (@idesc && @idesc[0] == id) ? @idesc[1] : nil; end

    # Describes a party pokemon at a glance: name, level, hp, the marks its panel draws, gender, held item and the
    # state slot its panel draws (Party.status_slot); an egg is only "egg" with the marks its icon carries
    # (Party.egg_word), as its panel shows it.
    def self.pokemon_info(pk)
      return nil unless pk
      return PokeAccess::Party.egg_word(pk) if PokeAccess::Summary.egg?(pk)
      t = PokeAccess::I18n.t(:pk_glance, :name => pk.name, :level => pk.level, :hp => pk.hp, :tot => pk.totalhp)
      marks = PokeAccess::Party.icon_mark_list(pk) + PokeAccess::Party.panel_marks(pk)
      t += " #{marks.join(', ')}." unless marks.empty?
      g = PokeAccess::Party.gender_glyph(pk); t += " #{g}." if g
      its = PokeAccess::Party.items_shown(pk)
      t += " #{PokeAccess::I18n.t(:pk_holds, :item => its.join(', '))}." unless its.empty?
      st = PokeAccess::Party.status_slot(pk)
      t += " #{st}." if st
      t
    end

    # The full pokemon data sheet: name and sex sign, header icons, dex number, species, types, nature, ability,
    # item and six stats, then the first page's trainer lines (original trainer, ID, experience, next level). A Shadow
    # Pokemon's nature is left to the memo page, which hides it at some stages of its heart.
    # param id the trainer ID the page painted, or nil to say the Pokemon's own
    def self.summary_text(pk, dex = nil, id = nil)
      return nil unless pk
      nm = "#{(pk.name rescue "?")}#{PokeAccess::Party.sign_phrase(pk)}"
      t = PokeAccess::I18n.t(:sum_data_of, :name => nm, :level => (pk.level rescue "?")) + " "
      icons = PokeAccess::Summary.header_icons(pk)
      t += "#{icons}. " unless icons.empty?
      t += PokeAccess::I18n.t(:sum_dex, :n => dex) + " " if dex
      sp = PokeAccess::Data.species_name(pk.species); t += PokeAccess::I18n.t(:sum_species, :s => sp) + " " if sp
      ty = PokeAccess::Data.pokemon_types(pk)
      t += PokeAccess::I18n.t(:sum_type, :t => ty.join(' ')) + " " unless ty.empty?
      nat = PokeAccess::Summary.shadow?(pk) ? nil : PokeAccess::Data.nature_name(pk.nature); t += PokeAccess::I18n.t(:sum_nature, :n => nat) + " " if nat
      ab  = PokeAccess::Data.ability_name(pk.ability); t += PokeAccess::I18n.t(:sum_ability, :a => ab) + " " if ab && !ab.to_s.empty?
      t += PokeAccess::Summary.item_fact(pk) + " "
      stats = (PokeAccess::I18n.t(:sum_stats, :hp => pk.hp, :tot => pk.totalhp, :atk => pk.attack,
                                  :def => pk.defense, :spa => pk.spatk, :spd => pk.spdef, :spe => pk.speed) rescue nil)
      t += stats if stats
      facts = PokeAccess::Summary.trainer_facts(pk, id)
      t += " " + facts.join(" ") unless facts.empty?
      t
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Resolves a move by id on a pokemon and describes it, also storing it for the info key.
    # param reading the verbosity reading the screen says it as; nil for the whole line
    def self.move_by_id_info(pk, moveid, reading = nil)
      m = (pk.moves.detect { |mv| mv && PokeAccess::MoveInfo.id_of(mv) == moveid } rescue nil)
      if m
        set_info(:move, m)
        move_info(m, reading)
      else
        move_info_by_id(moveid, reading)
      end
    end

    # Describes a move known only by id, storing it for the info key: through a PBMove (gen-6), else just its name.
    def self.move_info_by_id(moveid, reading = nil)
      return nil unless PokeAccess::MoveInfo.real_id?(moveid)
      m = (PBMove.new(moveid) rescue nil)
      if m
        set_info(:move, m)
        move_info(m, reading)
      else
        (PokeAccess::Data.move_name(moveid) || PokeAccess::I18n.t(:info_move))
      end
    end

    # The named parts of the trainer line (info key and trainer card): each takes the player object and answers a
    # fragment or nil. The order is Config.trainer_parts; a profile swaps or adds one with set_trainer_part.
    TRAINER_PARTS = {
      :name     => lambda { |tr| tr.name.to_s },
      :money    => lambda { |tr|
        m = (tr.money rescue nil)
        m.nil? ? nil : PokeAccess::I18n.t(PokeAccess::Config.money_label, :n => m)
      },
      :badges   => lambda { |tr|
        n = PokeAccess::Util.badge_count(tr)
        n.nil? ? nil : PokeAccess::I18n.t(:tr_badges, :n => n)
      },
      :pokedex  => lambda { |tr| PokeAccess::Info.pokedex_tally(tr) },
      :playtime => lambda { |_tr|
        hm = PokeAccess::Util.playtime_parts(PokeAccess::Util.playtime_seconds)
        hm ? PokeAccess::I18n.t(:tr_playtime, :h => hm[0], :m => hm[1]) : nil
      }
    }

    # The player object the engine exposes: $player (GameData era) else gen-6 $Trainer, nil before a game.
    def self.player_object
      return $player if defined?($player) && $player
      return $Trainer if defined?($Trainer) && $Trainer
      nil
    end

    # The Pokedex tally fragment: v19+ keeps the counts on a Pokedex object, gen-6 on the trainer itself
    # behind a boolean pokedex flag.
    def self.pokedex_tally(tr)
      dex = (tr.pokedex rescue nil)
      return nil unless dex
      if (dex.respond_to?(:owned_count) rescue false)
        return PokeAccess::I18n.t(:tr_pokedex, :owned => dex.owned_count, :seen => dex.seen_count)
      end
      seen = (tr.pokedexSeen rescue nil)
      own  = (tr.pokedexOwned rescue nil)
      (seen && own) ? PokeAccess::I18n.t(:tr_pokedex, :owned => own, :seen => seen) : nil
    end

    # Describes the trainer: the configured parts, in order, those that answered.
    def self.trainer_info
      tr = player_object
      return nil unless tr
      parts = PokeAccess::Config.trainer_parts.map { |key| trainer_part(key, tr) }.compact
      parts.empty? ? nil : parts.join(". ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # One named part, rescued on its own: a reader that fails costs its fragment, not the line.
    def self.trainer_part(key, tr)
      reader = TRAINER_PARTS[key]
      return nil unless reader
      t = reader.call(tr)
      (t.nil? || t.to_s.empty?) ? nil : t.to_s
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Defines or replaces a named part (the block gets the player object); a new name joins the end of the order.
    def self.set_trainer_part(key, &reader)
      TRAINER_PARTS[key] = reader
      order = PokeAccess::Config.trainer_parts
      order.push(key) unless order.include?(key)
      key
    end
  end
end

# When the battle ends, drops the battle-only info.
PokeAccess::Hooks.after_hook("Game_Temp", :in_battle=) do |_t, _r, args|
  PokeAccess::Info.clear_combat unless args[0]
end
