# Tectonic's battle (Chasm Battle, v19 names): six command buttons drawn as pictures whose row depends on the battle
# (Docs and Forfeit only painted), fight buttons from getMoves (moves an ability or room adds included) with the
# outcome predicted over each foe, the move panel ACTION toggles, the target cursor in single battles (the Dex button
# and moves aimed at the user or a foe ask there too), the ability, tribe and turn splashes, the avatar's target
# reticle, stat steps kept in @steps, the game's own weathers by its names, an avatar's health bars (the shielded ones
# too) and golden name, the party
# lineup's balls as drawn, the databox's own icons, the damage numbers, and the Battle Info screen.
module PokeAccess
  # Tectonic's status icons: a burn, numbness or frostbite drawn severe while its count runs (statusCount;
  # bossStatusCount for an avatar's second status). Fear, which only the party, the PC and the summary draw, is
  # their state slot's (Party.status_slot).
  module TecStatus
    SEVERE = [:BURN, :NUMB, :FROSTBITE]

    # One status as its icon shows it, or nil for none.
    def self.word(st, count)
      w = PokeAccess::Party.status_word(st)
      return nil unless w
      SEVERE.include?(st) && count.to_i > 0 ? PokeAccess::I18n.t(:tec_severe, :s => w) : w
    end

    # The status icons a Pokemon or battler shows, as words: each status it holds.
    def self.words(pk)
      list = (pk.getStatuses rescue nil)
      list = [(pk.status rescue nil)] unless list.is_a?(Array)
      counts = [(pk.statusCount rescue 0), (pk.bossStatusCount rescue 0)]
      out = []
      list.each_with_index do |st, i|
        w = word(st, counts[i])
        out.push(w) if w
      end
      out
    end
  end

  module TecBattle
    # Picture rows of cursor_command.png whose label is one of the texts pbCommandMenu passes, by text index.
    ROW_TEXT = { 0 => 1, 1 => 4, 2 => 3, 3 => 6, 8 => 2, 9 => 6, 11 => 5 }
    # Picture rows painted with no text behind them, by the mod's word for them.
    ROW_KEY = { 10 => :tec_cmd_forfeit, 12 => :tec_cmd_docs }

    # The six labels the command buttons paint in a mode (CommandMenuDisplay::MODES), from the texts of setTexts.
    def self.command_labels(texts, mode)
      modes = PokeAccess.const_at("CommandMenuDisplay::MODES")
      rows = modes.is_a?(Array) ? modes[mode.to_i] : nil
      return nil unless rows.is_a?(Array) && texts.is_a?(Array)
      out = []
      rows.each_index do |i|
        row = rows[i]
        out.push(ROW_KEY[row] ? PokeAccess::I18n.t(ROW_KEY[row]) : texts[ROW_TEXT[row] || (i + 1)].to_s)
      end
      out
    end

    # What the outcome predictors over the foes paint for the focused move: the effectiveness, and the power a
    # variable move is predicted to have; each foe named when more than one shows one.
    def self.outcomes(battler)
      shown = []
      battler.eachOpposing do |foe|
        pred = (foe.moveOutcomePredictor rescue nil)
        eff = pred ? PokeAccess.ivar(pred, :@effectiveness) : nil
        next if eff.nil? || eff.to_s.empty?
        pw = PokeAccess.ivar(pred, :@basePower)
        text = pw.nil? ? eff.to_s : "#{eff}, #{PokeAccess::I18n.t(:mv_power, :p => pw)}"
        shown.push([foe.name.to_s, text])
      end
      return nil if shown.empty?
      return shown[0][1] if shown.length == 1
      shown.map { |name, text| PokeAccess::I18n.t(:tec_outcome, :name => name, :outcome => text) }.join(". ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Speaks the focused fight button once per change: core's parts for the move getMoves gives at the cursor, then
    # the predicted outcome; with the move panel open, the panel in their place, which already names the move, its type
    # and PP, then the button's shade and the outcome. The info key keeps the move.
    def self.read_fight_move(disp, battler, moves, interrupt)
      idx = PokeAccess.ivar(disp, :@index)
      m = idx.is_a?(Integer) ? moves[idx] : nil
      ok = m && PokeAccess::MoveInfo.real_id?(PokeAccess::MoveInfo.id_of(m))
      first = PokeAccess::Cursor.pending?(disp, :fight_move)
      PokeAccess::Cursor.on_change(disp, :fight_move, ok ? idx : nil) do
        panel = PokeAccess.ivar(disp, :@extraInfoToggled) ? PokeAccess::Tectonic.move_line(m.id, nil, nil, m) : nil
        if panel
          line = PokeAccess.sentences([panel].concat([fight_mark(disp, idx), outcomes(battler)].compact))
        else
          ty = (PokeAccess::Data.type_name(m.type) rescue nil)
          parts = PokeAccess::Battle.fight_parts(m, m.name.to_s, ty, PokeAccess::Battle.fight_pp(m))
          parts.insert(1, [fight_mark(disp, idx), :brief])
          parts.push([outcomes(battler), :brief])
          line = PokeAccess::Verbosity.line(:battle_move, parts, ". ")
        end
        line = PokeAccess::Verbosity.with_hint(line, info_hint) if first
        PokeAccess.speak_clean(line, interrupt, :menu)
        PokeAccess::Info.set_info(:move, m)
      end
    end

    # What the button paints over a move: a shade where it would fail or do nothing, a glow where its power is raised.
    def self.fight_mark(disp, idx)
      vis = PokeAccess.ivar(disp, :@visibility)
      return nil unless vis.is_a?(Hash)
      return PokeAccess::I18n.t(:tec_move_dimmed) if vis["shader_#{idx}"]
      vis["highlight_#{idx}"] ? PokeAccess::I18n.t(:tec_move_highlighted) : nil
    end

    # The reminder the fight menu paints of the key that shows the move panel, "Toggle Info: ACTION/Z".
    def self.info_hint
      "#{PokeAccess::Tectonic.intl('Toggle Info:')} #{PokeAccess::Tectonic.intl('ACTION/Z')}"
    end

    @choosing_target = 0

    # Runs a target choice; core says the target cursor only in doubles, and Tectonic asks for one in singles too.
    def self.choosing_target
      @choosing_target += 1
      yield
    ensure
      @choosing_target -= 1
    end

    def self.choosing_target?
      @choosing_target > 0
    end

    # A stat-step suffix from Tectonic's @steps, as core words @stages.
    def self.stat_steps(steps)
      parts = []
      steps.each do |sym, v|
        next if v.nil? || v == 0
        parts.push("#{PokeAccess::Data.stat_name(sym) || sym} #{v > 0 ? '+' : ''}#{v}")
      end
      parts.empty? ? "" : PokeAccess::I18n.t(:bt_changes, :list => parts.join(", "))
    end

    # The tribe splash as its bar paints it: whose bonus, then which.
    def self.tribe_text(side, tribe, trainer)
      trainer ||= (side.owner.name rescue nil)
      name = tribe.is_a?(Symbol) ? (GameData::Tribe.get(tribe).name rescue tribe.to_s) : tribe.to_s
      owner = trainer ? PokeAccess::Tectonic.intl("{1}'s", trainer) : nil
      [owner, PokeAccess::Tectonic.intl("{1} Tribe Bonus", name)].compact.join(" ")
    end

    # How many of an avatar's health bars still hold hit points, as its box draws them: PokemonDataBox#updateHealthBars
    # splits the total over the avatar's num_health_bars as a float and fills each bar the hit points pass the floor
    # of, and paints shielded (its fourth colour) each filled bar its phase has not reached while the overkill
    # resistance is a quarter or more; nil for a battler with a single bar.
    def self.bars_left(b)
      return nil unless b.respond_to?(:boss) && b.boss
      n = GameData::Avatar.get_from_pokemon(b.pokemon).num_health_bars.to_i
      return nil if n <= 1 || b.totalhp.to_i <= 0
      share = b.totalhp.to_i / n.to_f
      hp = b.hp.to_i
      filled = (0...n).select { |i| hp > share * i }
      line = PokeAccess::I18n.t(:tec_hp_bars, :n => filled.length, :tot => n)
      phase = (b.avatarPhase rescue nil)
      resist = PokeAccess.const_at("AVATAR_OVERKILL_RESISTANCE")
      return line unless phase.is_a?(Integer) && resist.is_a?(Numeric) && resist >= 0.25
      shielded = filled.select { |i| n - i > phase }.length
      shielded > 0 ? "#{line}, #{PokeAccess::I18n.t(:tec_hp_bars_shielded, :n => shielded)}" : line
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The battler's marks with the golden name its box paints an avatar past its first phase (empowered?).
    def self.marks(b, marks)
      return marks unless (b.empowered? rescue false)
      out = marks.dup
      out.push(PokeAccess::I18n.t(:tec_golden_name))
      out
    end

    # The balls a lineup animation draws, each by the picture its createBall set (PictureEx#setName): createBall asks
    # able? past the abilities that start a Pokemon unable, which core's plain able? counts as fainted. nil for an
    # empty ball.
    def self.lineup_kinds(anim)
      named = PokeAccess.const_at("Processes::Name")
      pictures = (PokeAccess.ivar(anim, :@pictureEx) || []).map do |pic|
        set = (PokeAccess.ivar(pic, :@processes) || []).find { |p| p.is_a?(Array) && p[0] == named }
        set ? set[5] : nil
      end
      pictures.compact.map { |name| PokeAccess::BattleLineup.kind_by_name(name) }
    end
  end

  # The damage numbers Tectonic floats over a battler (BattlerDamageAnimation) while its option shows them, a hit's and any
  # other damage's: a foe's loss under one is said in hit points, and the number itself where it is not the hit points
  # lost (a knockout, a Substitute).
  module TecDamage
    # The number the next damage animation paints over a battler, nil for none.
    def self.number(b)
      n = $Options.damage_numbers == 0 ? b.damageState.displayedDamage.round : 0
      n == 0 ? nil : n
    end

    # Keeps the number pbDamageAnimation is about to paint, whose hit points are lost once it has run.
    def self.note(b)
      @noted = [b, number(b)]
    end

    # Runs the hp line of a change (the block) under the number painted for it, said after it where it is another.
    def self.changing(b, oldhp)
      noted = @noted
      @noted = nil
      @shown = nil
      lost = oldhp - b.hp
      @shown = number(b) || (noted && noted[0].equal?(b) ? noted[1] : nil) if lost >= 0
      yield
      PokeAccess.speak(PokeAccess::I18n.t(:zdmg_number, :n => @shown), false) if @shown && @shown != lost
    ensure
      @shown = nil
    end

    # Whether the change being said has its number painted.
    def self.shown?
      @shown ? true : false
    end
  end

  # The Battle Info screen (BattleInfoDisplay, refreshed each frame by pbBattleInfoMenu): the whole field on opening,
  # then the battler under the cursor with its turn order, and a battler's page as painted once chosen.
  module TecBattleInfo
    SLOT = :tec_battle_info

    # The battlers in the order the screen lists them: the player's side, then the other.
    def self.battlers(disp)
      list = []
      disp.battle.eachSameSideBattler { |b| list.push(b) unless b.nil? }
      disp.battle.eachOtherSideBattler { |b| list.push(b) unless b.nil? }
      list
    end

    # A section of effects as the screen lists them, None when empty.
    def self.effects(disp, holder, tribes)
      arr = []
      disp.pushEffectDescriptorsToArray(holder, arr)
      arr.concat(tribes)
      arr.empty? ? [PokeAccess::Tectonic.intl("None")] : arr
    end

    # The tribes whose bonus a side has active, as the screen lists them.
    def self.tribes(trainers, foe)
      out = []
      trainers.each { |t| out.concat(t.tribalBonus.getActiveBonusesList(true, foe)) rescue nil }
      out
    end

    # The whole field as the screen paints it: title, turn, weather and the three lists of effects.
    def self.overview(disp)
      battle = disp.battle
      w = battle.field.weather
      dur = battle.field.weatherDuration
      weather = if w == :None
                  PokeAccess::Tectonic.intl("No Weather")
                else
                  PokeAccess::Tectonic.intl("{1} ({2})", GameData::BattleWeather.get(w).name,
                                            dur < 0 ? PokeAccess::Tectonic.intl("Inf.") : dur)
                end
      t = PokeAccess::Tectonic
      sections = [[t.intl("Field Effects"), effects(disp, battle.field, [])],
                  [t.intl("Our Side"), effects(disp, battle.sides[0], tribes([$Trainer], false))],
                  [t.intl("Their Side"), effects(disp, battle.sides[1], tribes(battle.opponent || [], true))]]
      PokeAccess.sentences([t.intl("BATTLE INFO"), t.intl("Turn {1}", battle.turnCount + 1), weather] +
                           sections.map { |title, list| "#{title}: #{list.join(', ')}" })
    end

    # The listed battler at the cursor with the turn order the screen paints beside it.
    def self.row(disp)
      list = battlers(disp)
      b = list[disp.selected.to_i]
      return nil unless b
      order = PokeAccess.ivar(disp, :@turnOrder)
      turn = order.is_a?(Hash) ? order[b.index] : nil
      PokeAccess::Verbosity.list_entry([b.name.to_s, turn ? turn.to_s : nil].compact.join(", "),
                                       disp.selected.to_i + 1, list.length)
    end

    # The effects a battler's page lists, built as the page builds them: its form, its own and its position's
    # effects, the abilities it gained and its sleep and poison counts. The page paints only those its strip shows.
    def self.battler_effects(disp, b)
      t = PokeAccess::Tectonic
      list = []
      form = (b.form != 0 ? GameData::Species.get_species_form(b.species_data.id, b.form).form_name : nil) rescue nil
      list.push(t.intl("{1} Form", form)) if form && !form.to_s.strip.empty?
      disp.pushEffectDescriptorsToArray(b, list)
      disp.pushEffectDescriptorsToArray(disp.battle.positions[b.index], list)
      (b.addedAbilities rescue []).each do |a|
        list.push(t.intl("Ability: {1}", (Object.new.send(:getAbilityName, a) rescue a.to_s)))
      end
      [:SLEEP, :POISON].each do |st|
        n = (b.getStatusCount(st) rescue 0).to_i
        list.push(t.intl("{1}: {2}", GameData::Status.get(st).name, n)) if n >= 1
      end
      list
    end

    # A battler's page: the stat table as painted, each stat's values under their column's name, then its effects
    # whole.
    def self.individual(disp, b)
      rows = PokeAccess::PaintCapture.sample { disp.drawIndividualBattlerInfo(b) }
      lines = table(PokeAccess::PaintCapture.cells(rows) { |r| r[2].to_i < 300 })
      effects = battler_effects(disp, b)
      effects = [PokeAccess::Tectonic.intl("None")] if effects.empty?
      lines.push("#{PokeAccess::Tectonic.intl('Battler Effects')}: #{effects.join(', ')}")
      PokeAccess.sentences(lines)
    end

    # The stat table's painted lines (drawIndividualBattlerInfo): the first of four cells is the header (Stat, Step,
    # Mult, Value), said through each stat's row, "Atk: Step +1, Mult 1.5, Value 150"; any other line as it stands.
    def self.table(cells)
      head = nil
      out = []
      cells.each do |c|
        if head.nil? && c.length == 4
          head = c
        elsif head && c.length == head.length
          out.push("#{c[0]}: " + (1...c.length).map { |i| "#{head[i]} #{c[i]}" }.join(", "))
        else
          out.push(c.join(" "))
        end
      end
      out
    end

    # One refresh of the screen: says what changed, the overview queued ahead of the first row.
    def self.refreshed(disp)
      ind = disp.individual
      key = ind ? [:battler, ind.index] : [:row, disp.selected]
      return unless PokeAccess::Cursor.changed?(disp, SLOT, key)
      if ind
        line = individual(disp, ind)
        PokeAccess::Info.set_info(:text, line)
        PokeAccess.speak(line, true)
        return
      end
      opened = PokeAccess.ivar(disp, :@tec_info_opened)
      if opened.nil?
        disp.instance_variable_set(:@tec_info_opened, true)
        all = overview(disp)
        PokeAccess::Info.set_info(:text, all)
        PokeAccess.speak(all, false)
      end
      PokeAccess.speak(row(disp), !opened.nil?)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

# The databox's own icons (PokemonDataBox#refresh): the shiny variant's star, the trap, and the held items' icons, a
# Super Item's apart and each greyed while the item does nothing (itemActive?); each kind is said once.
PokeAccess::Battle.icon_mark(/\Ashiny_variant\z/i, :tec_shiny_variant)
PokeAccess::Battle.icon_mark(/\Aicon_trapped\z/i, :tec_trapped)
PokeAccess::Battle.icon_mark(/\Aicon_item\z/i, :pty_item)
PokeAccess::Battle.icon_mark(/\Aicon_item_super\z/i, :tec_item_super)
PokeAccess::Battle.icon_mark(/\Aicon_item_inactive\z/i, :tec_item_inactive)
PokeAccess::Battle.icon_mark(/\Aicon_item_super_inactive\z/i, :tec_item_super_inactive)

PokeAccess::Game.define("tectonic") do
  override("PokeAccess::BattleLineup", :animation_kinds) do |_mod, _original, args|
    PokeAccess::TecBattle.lineup_kinds(args[0])
  end
  override("PokeAccess::Battle", :shown_hp) do |_mod, original, args|
    bars = PokeAccess::TecBattle.bars_left(args[0])
    bars ? "#{original.call}, #{bars}" : original.call
  end
  after("CommandMenuDisplay", :setTexts) do |disp, _r, args|
    disp.instance_variable_set(:@tec_cmd_texts, args[0]) if args[0].is_a?(Array)
  end

  before("CommandMenuDisplay", :setIndexAndMode) do |disp, args|
    labels = PokeAccess::TecBattle.command_labels(PokeAccess.ivar(disp, :@tec_cmd_texts), args[1])
    disp.instance_variable_set(:@access_cmd_texts, labels) if labels
  end

  override("PokeAccess::Battle", :read_fight_move) do |_mod, original, args|
    b = PokeAccess.ivar(args[0], :@battler)
    moves = b && b.respond_to?(:getMoves) ? (b.getMoves rescue nil) : nil
    next original.call unless moves.is_a?(Array)
    PokeAccess::TecBattle.read_fight_move(args[0], b, moves, args.length > 1 ? args[1] : true)
  end

  before("PokeBattle_Scene", :pbDamageAnimation) { |_s, args| PokeAccess::TecDamage.note(args[0]) }
  override("PokeAccess::Battle", :announce_hp_change) do |_mod, original, args|
    PokeAccess::TecDamage.changing(args[0], args[1]) { original.call }
  end
  override("PokeAccess::Battle", :foe_change_painted?) do |_mod, original, _a|
    PokeAccess::TecDamage.shown? || original.call
  end

  # The further attacks of an avatar, a phase of the turn between the attack and its close.
  around("PokeBattle_Battle", :pbExtraAttackPhase) { |b, nxt, _a| PokeAccess::TurnLines.phase(b) { nxt.call } }

  around("PokeBattle_Scene", :pbChooseTarget) { |_s, nxt, _a| PokeAccess::TecBattle.choosing_target { nxt.call } }
  override("PokeAccess::Battle", :doubles?) do |_mod, original, _a|
    PokeAccess::TecBattle.choosing_target? || original.call
  end

  after("FightMenuDisplay", :toggleExtraInfo) do |disp, _r, _a|
    next unless PokeAccess.ivar(disp, :@extraInfoToggled)
    b = PokeAccess.ivar(disp, :@battler)
    m = b ? (b.getMoves[PokeAccess.ivar_i(disp, :@index)] rescue nil) : nil
    PokeAccess.speak(PokeAccess::Tectonic.move_line(m.id, nil, nil, m), true) if m
  end

  override("PokeAccess::BattleScene", :splash_ability) do |_mod, original, args|
    ab = args[1].is_a?(Array) ? args[1][1] : nil
    ab = ab.is_a?(Symbol) ? ab : nil
    ab ? (GameData::Ability.get(ab).name rescue nil) : original.call
  end

  before("PokeBattle_Scene", :pbShowPokemonAbilitySplash) do |_s, args|
    name = (GameData::Ability.get(args[2]).name rescue nil)
    PokeAccess.speak(PokeAccess::I18n.t(:bt_ability, :name => args[0].name, :ability => name), false) if name
  end

  before("PokeBattle_Scene", :pbShowTribeSplash) do |_s, args|
    PokeAccess.speak(PokeAccess::TecBattle.tribe_text(args[0], args[1], args[2]), false)
  end

  before("PokeBattle_Scene", :updateTurnCountReminder) do |s, args|
    next unless PokeAccess::Cursor.changed?(s, :tec_turns, args[0])
    PokeAccess.speak(PokeAccess::Tectonic.intl("Turns Left: {1}", args[0]), false)
  end

  before("PokeBattle_Scene", :setAvatarTargetReticleOnIndex) do |s, args|
    foe = (PokeAccess.ivar(s, :@battle).battlers[args[0]] rescue nil)
    next unless foe
    key = args[1] ? :tec_avatar_target_extra : :tec_avatar_target
    PokeAccess.speak(PokeAccess::I18n.t(key, :name => foe.name), false)
  end

  override("PokeAccess::Battle", :shown_marks) do |_mod, original, args|
    PokeAccess::TecBattle.marks(args[0], original.call)
  end

  override("PokeAccess::Battle", :shown_status) do |_mod, original, args|
    words = PokeAccess::TecStatus.words(args[0])
    words.empty? ? original.call : words.join(", ")
  end

  override("PokeAccess::Battle", :shown_types) do |_mod, original, args|
    list = (args[0].pbTypes(true, true) rescue nil)
    next original.call unless list.is_a?(Array) && !list.empty?
    list.uniq.map { |t| PokeAccess::Data.type_name(t) }.compact
  end

  override("PokeAccess::Battle", :stat_changes) do |_mod, original, args|
    steps = PokeAccess.ivar(args[0], :@steps)
    steps.is_a?(Hash) ? PokeAccess::TecBattle.stat_steps(steps) : original.call
  end

  after("BattleInfoDisplay", :refresh) do |disp, _r, _a|
    PokeAccess::TecBattleInfo.refreshed(disp)
  end
end
