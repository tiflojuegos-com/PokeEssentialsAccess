module PokeAccess
  # Rejuvenation's fight menus. Battle command 5 against King and Queen and the A-Gang opens the special-move menu
  # (FightMenuDisplaySpecial), whose ally moves are icons over a list and a PP window kept off screen, with their
  # details panel open (PokeBattle_Scene#pbDrawSpecialMoveDetails); A in the fight menu opens a move's details panel
  # (#pbDrawMoveDetails), its power and accuracy worked out against the foe ahead.
  module RejuvFight
    # What an accuracy that never misses is compared as.
    NEVER_MISSES = 1000

    # The focused ally move, once per move: its name, type and category at the fight line's levels, and its PP where
    # it has a count (the ally moves paint "---"); handed whole to the info key.
    def self.read_special(disp)
      b = PokeAccess.ivar(disp, :@battler)
      idx = PokeAccess.ivar(disp, :@index)
      m = (b.specialmoves[idx] rescue nil)
      return unless m
      PokeAccess::Cursor.on_change(disp, :rj_special_move, [idx, PokeAccess::MoveInfo.id_of(m)]) do
        PokeAccess.speak(PokeAccess::Verbosity.info_line(:battle_move, special_parts(m), ". "), true, :menu)
        PokeAccess::Cursor.store(disp, :rj_named, named_key(b, idx))
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Battler's ally move idx as the menu's line names it, with the frame: pbFightMenuDX draws the panel that follows
    # the line in the frame the cursor moved in, and A opens it in a later one.
    def self.named_key(battler, idx)
      [(battler.index rescue nil), idx, (Graphics.frame_count rescue nil)]
    end

    # The ally move's line as core's fight line parts it: its name, the type its panel paints ("???" as unknown), its
    # category and its PP.
    def self.special_parts(m)
      ty = PokeAccess::DexEntry.unknown_marks(PokeAccess::Data.type_name(m.type))
      PokeAccess::Battle.fight_parts(m, PokeAccess.clean(m.name.to_s), ty, PokeAccess::Battle.fight_pp(m))
    end

    # Runs a panel's paint (the block) and answers [its value, whether it opened, the rows it painted]: drawn while
    # another shows, it is a redraw for the moved cursor (or the Z-Move button).
    def self.paint(scene)
      fresh = !(scene.showingMoveDetails? rescue false)
      ret = nil
      pairs = PokeAccess::PaintCapture.sample { ret = yield }
      [ret, fresh, pairs]
    end

    # The special panel the block paints for battler's ally move idx, said after the menu's line and the move handed
    # whole to the info key; the game's value kept.
    def self.special_panel(scene, battler, idx)
      ret, fresh, pairs = paint(scene) { yield }
      say_special(scene, battler, idx, fresh, pairs)
      ret
    end

    # The fight panel the block paints for move idx, said as it opens or follows the fight line; the game's value kept.
    # param move the move the panel shows; battler its user
    def self.fight_panel(scene, idx, battler, move)
      ret, fresh, pairs = paint(scene) { yield }
      say_fight(scene, idx, fresh, pairs, battler, move)
      ret
    end

    # The move the fight panel shows: the Z-move in its place while Z-Move is on and the move has one.
    def self.panel_move(battler, idx, zmove)
      z = zmove && battler.pbCompatibleZMoveFromMove?(idx, true)
      z ? battler.zmoves[idx] : battler.moves[idx]
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A figure said as raised or lowered where the panel paints it green or red against the move's own.
    # param shown, own the two compared; one that is no number leaves the figure as it is
    def self.tinted(text, shown, own)
      return text unless text && shown.is_a?(Numeric) && own.is_a?(Numeric) && shown != own
      "#{text}, #{PokeAccess::I18n.t(shown > own ? :mv_figure_up : :mv_figure_down)}"
    end

    # The power as painted, tinted against the one the move has in its user's hands.
    def self.tinted_power(s, battler, move)
      own = (move.summaryPower(battler) rescue nil)
      tinted(power(s), s =~ /\A\d+\z/ ? s.to_i : nil, own)
    end

    # The accuracy as painted, tinted against the move's own; never missing counts as the highest.
    def self.tinted_accuracy(s, move)
      own = (move.accuracy rescue nil)
      own = NEVER_MISSES if own == 0
      tinted(accuracy(s), s == "---" ? NEVER_MISSES : s.to_i, own)
    end

    # The priority as painted, tinted against the move's own.
    def self.tinted_priority(s, move)
      tinted(priority(s) || priority_none(s, move), s.to_i, (move.priority rescue nil))
    end

    # The words for a priority brought down or up to 0, which is painted in its colour; nil for a plain 0.
    def self.priority_none(s, move)
      own = (move.priority rescue nil)
      own.is_a?(Numeric) && own != s.to_i ? PokeAccess::I18n.t(:mv_priority, :n => s.to_i) : nil
    end

    # The category the panel's icon shows where the field or its user's stats give the move another; nil otherwise.
    def self.changed_category(battler, move)
      return nil unless move.respond_to?(:betterCategory)
      own = move.category
      shown = move.betterCategory(battler, move.pbType(battler))
      shown == own ? nil : PokeAccess::MoveInfo.category_word(PokeAccess::MoveInfo::CATEGORY_SYMS[shown])
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The Pokemon whose icon the special panel paints, the one that makes the ally move, by its species.
    def self.performer(battler, move)
      pk = battler.battle.pbPokemonFromSpecialParty(move.move, battler).pokemon
      PokeAccess::I18n.t(:rj_ally_performer, :name => PokeAccess::Data.species_name(pk.species))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The special panel's power and "Used" or its charge as painted, then the description; its name only when the
    # menu's line did not just say it, in the same frame (the panel opened with A), cutting in then, queued behind the
    # line otherwise.
    def self.say_special(scene, battler, idx, fresh, pairs)
      figures, desc, _below = laid_out(pairs)
      return unless figures.length == 3
      disp = PokeAccess.sprite(scene, "fightwindowdx")
      named = disp ? PokeAccess::Cursor.current(disp, :rj_named) == named_key(battler, idx) : false
      PokeAccess::Cursor.reset(disp, :rj_named) if disp
      m = (battler.specialmoves[idx] rescue nil)
      stats = [power(figures[1]), figures[2], m ? performer(battler, m) : nil].compact.join(", ")
      if m
        whole = PokeAccess.sentences([PokeAccess::Verbosity.full_line(special_parts(m), ". "), stats, desc.join(" ")])
        PokeAccess::Info.set_info(:text, whole, whole)
      end
      text = PokeAccess.sentences([named ? nil : figures[0], stats, description(desc)])
      speak_panel(scene, [idx, pairs.map { |r| r[0] }], text, fresh, !named)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The fight panel's power and accuracy against the foe ahead, priority and flags, then the description; the name
    # only as it opens with A, cutting in then, since the fight line names the move or the Z-move standing in for it.
    def self.say_fight(scene, idx, fresh, pairs, battler, move)
      figures, desc, below = laid_out(pairs)
      return unless figures.length == 4
      flags = below.empty? ? nil : PokeAccess::I18n.t(:dbk_flags, :list => below.join(", "))
      stats = [changed_category(battler, move), tinted_power(figures[1], battler, move), tinted_accuracy(figures[2], move),
               tinted_priority(figures[3], move), flags].compact.join(", ")
      text = PokeAccess.sentences([fresh ? figures[0] : nil, stats, description(desc)])
      speak_panel(scene, [idx, pairs.map { |r| r[0] }], text, fresh, fresh)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Says a panel's line once per painted content: always as it opens, and on a redraw only when the rows changed
    # (the special menu repaints the last move's panel when the cursor cannot go further).
    def self.speak_panel(scene, key, text, fresh, interrupt)
      PokeAccess::Cursor.reset(scene, :rj_move_panel) if fresh
      PokeAccess.speak(text, interrupt, :menu) if PokeAccess::Cursor.changed?(scene, :rj_move_panel, key)
    end

    # A panel's painted rows as [top line, description, lower lines]: the top one left to right (the name, then the
    # figures), the description, and what sits below the top line (the fight panel's flags).
    def self.laid_out(pairs)
      lines = PokeAccess::PaintCapture.cells(pairs) { |r| r[1] == :positions }
      desc = pairs.select { |r| r[1] == :dtex }.map { |r| PokeAccess.clean(r[0].to_s) }.reject { |t| t.empty? }
      [lines.first || [], desc, (lines[1..-1] || []).flatten]
    end

    # The painted power: nothing where it has none ("---"), the word for a variable one ("???"), else the figure.
    def self.power(s)
      return nil if s == "---"
      PokeAccess::I18n.t(:mv_power, :p => (s == "???" ? PokeAccess::I18n.t(:mv_power_var) : s))
    end

    # The painted accuracy: the word for a move that never misses ("---"), else the figure.
    def self.accuracy(s)
      PokeAccess::I18n.t(:mv_acc, :a => (s == "---" ? PokeAccess::I18n.t(:mv_acc_perfect) : s))
    end

    # The painted priority, nothing at 0 (painted "+0" from 14.0.32 on).
    def self.priority(s)
      s.to_s =~ /\A[+-]?0\z/ ? nil : PokeAccess::I18n.t(:mv_priority, :n => s)
    end

    # The painted description, while descriptions are said.
    def self.description(desc)
      PokeAccess::Verbosity.descriptions? ? desc.join(" ") : nil
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  after("FightMenuDisplaySpecial", :battler=, :optional => true) do |disp, _r, _a|
    PokeAccess::Cursor.reset(disp, :rj_special_move)
  end

  after("FightMenuDisplaySpecial", :setIndex, :optional => true) do |disp, _r, _a|
    PokeAccess::RejuvFight.read_special(disp)
  end

  around("PokeBattle_Scene", :pbDrawSpecialMoveDetails, :optional => true) do |scene, nxt, args|
    PokeAccess::RejuvFight.special_panel(scene, args[0], args[1]) { nxt.call }
  end

  around("PokeBattle_Scene", :pbDrawMoveDetails, :optional => true) do |scene, nxt, args|
    move = PokeAccess::RejuvFight.panel_move(args[0], args[1], args[2])
    PokeAccess::RejuvFight.fight_panel(scene, args[1], args[0], move) { nxt.call }
  end
end
