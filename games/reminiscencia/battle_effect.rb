module PokeAccess
  # Reminiscencia's own battle cues: the power and accuracy its fight buttons write (Hidden Power's with the type and
  # power of its user), the fight menu's effectiveness icon and the foe's type icons (rewriteType), and the floating
  # text over a hit ("-12.5%", "¡Muy eficaz!"), in place of the effectiveness messages the game drops.
  module ReminBattle
    # The word for each EffectivenessCheck picture, by its file name.
    EFFECT_ICONS = { "x0" => :mv_eff_none, "m4" => :mv_eff_barely, "m2" => :mv_eff_weak,
                     "x1" => :mv_eff_neutral, "x2" => :mv_eff_super, "x4" => :mv_eff_hyper }

    # A fight line's parts with the power and accuracy the focused button writes, before the PP. Hidden Power's own, kept
    # on the move for the info key, are the ones of the battler that uses it.
    def self.with_figures(parts, move, battler)
      hp = move.id == RemiSummary::HIDDEN_POWER ? RemiSummary.hidden_power(battler) : nil
      move.instance_variable_set(:@access_hidden_power, hp) if hp
      info = PokeAccess::MoveInfo
      figures = [PokeAccess::I18n.t(:mv_power, :p => info.power_phrase(hp ? hp[1] : move.basedamage)),
                 PokeAccess::I18n.t(:mv_acc, :a => info.accuracy_phrase(move.accuracy))]
      parts.dup.insert(3, *figures.map { |text| [text, :full] })
    end

    # The type a fight button paints for a move: Hidden Power's worked out of the battler's IVs, or nil for any other.
    def self.button_type(move, battler)
      move.id == RemiSummary::HIDDEN_POWER ? (pbHiddenPower(battler.iv)[0] rescue nil) : nil
    end

    # The info key's line for a Hidden Power focused in battle, or nil for any other move.
    def self.hidden_power_info(move, reading)
      hp = move ? PokeAccess.ivar(move, :@access_hidden_power) : nil
      hp ? PokeAccess::MoveInfo.leveled(reading, *RemiSummary.hidden_power_line(move, hp)) : nil
    end

    # The foe rewriteType measures the move against: the given index, or in a double or SOS battle the one left
    # standing.
    def self.foe(battle, index)
      bs = battle.battlers
      pk = bs[index]
      if (battle.doublebattle rescue false) || (battle.sosbattle rescue false)
        pk = bs[1] if (bs[3].isFainted? rescue false)
        pk = bs[3] if (bs[1].isFainted? rescue false)
      end
      pk
    end

    # Speaks, queued, the effectiveness icon rewriteType just painted and, from full, the foe's shown types; nothing
    # while the icon is hidden or when the focus and the foe are unchanged.
    # param args rewriteType's (move type, foe index)
    def self.fight_effect(scene, args)
      icon = PokeAccess.sprite(scene, "effectivenessIcon")
      return unless icon && (icon.visible rescue false)
      key = EFFECT_ICONS[File.basename((icon.name rescue "").to_s, ".*")]
      return unless key
      pk = foe(PokeAccess.ivar(scene, :@battle), args[1] || 1)
      types = pk ? PokeAccess::Battle.shown_types(pk) : []
      idx = (PokeAccess.sprite(scene, "fightwindow").index rescue nil)
      return unless PokeAccess::Cursor.changed?(scene, :rem_effect, [idx, key, types, (pk.name rescue nil)])
      parts = [[PokeAccess::I18n.t(key), :brief]]
      unless types.empty?
        parts.push([PokeAccess::I18n.t(:rem_bt_foe_types, :name => (pk.name rescue ""), :t => types.join(" ")), :full])
      end
      PokeAccess.speak(PokeAccess::Verbosity.line(:battle_move, parts, ". "), false, :menu)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether the game's HP option shows hit points as a percentage.
    def self.percent?
      ($PokemonSystem.porcentaje == 1 rescue false) ? true : false
    end

    # Hit points as the percentage of the total the databox and the floating text over a hit paint, two decimals at most.
    # param points a battler's hit points, or the change in them
    def self.percent_text(points, total)
      return "0" if total.to_i <= 0
      v = (points.abs * 10000.0 / total.to_i).round / 100.0
      PokeAccess::I18n.number(v == v.to_i ? v.to_i : v)
    end

    # Keeps the effectiveness pbDamageAnimation was given for a hit on a battler (1 not very, 2 super), for that
    # battler's next loss alone.
    def self.note_hit(pkmn, effectiveness)
      (@hits ||= {})[(pkmn.index rescue nil)] = effectiveness
    end

    # Forgets the hits no loss followed, as a new turn's fight menu opens.
    def self.forget_hits
      @hits = {}
    end

    # The effectiveness word of the hit behind this loss, taken once; a loss with no hit before it (poison, recoil)
    # has none, though the game leaves its "not very effective" text painted.
    def self.effect_word(pkmn)
      key = { 1 => :mv_eff_weak, 2 => :mv_eff_super }[(@hits ||= {}).delete((pkmn.index rescue nil))]
      key ? PokeAccess::I18n.t(key) : nil
    end

    # The hit points line as the floating text over the target paints it: the change in hit points, or with the
    # percent option its share of the total, a loss led by its effectiveness word; then what is left, as the box. A hit
    # that leaves the hit points as they were (a Disguise, Endure) still takes its word, so no later loss borrows it.
    def self.hp_change(pkmn, oldhp)
      return unless pkmn && oldhp
      diff = (pkmn.hp - oldhp rescue 0)
      if diff == 0
        effect_word(pkmn)
        return
      end
      bt = PokeAccess::Battle
      verb = PokeAccess::I18n.t(diff < 0 ? :bt_lose : :bt_gain)
      rest = bt.shown_hp(pkmn, (pkmn.index.odd? rescue false))
      line = if percent?
               PokeAccess::I18n.t(:bt_hp_change_pct, :name => pkmn.name, :verb => verb,
                                  :n => percent_text(diff, pkmn.totalhp), :rest => rest)
             else
               PokeAccess::I18n.t(:bt_hp_change, :name => pkmn.name, :verb => verb, :n => diff.abs, :rest => rest)
             end
      PokeAccess.speak(PokeAccess.sentences([diff < 0 ? effect_word(pkmn) : nil, line]), false)
    end
  end
end

PokeAccess::Game.define("reminiscencia") do
  before("PokeBattle_Scene", :pbFightMenu, :optional => true) do |scene, _a|
    PokeAccess::Cursor.reset(scene, :rem_effect)
    PokeAccess::ReminBattle.forget_hits
  end
  after("PokeBattle_Scene", :pbDamageAnimation, :optional => true) do |_scene, _r, args|
    PokeAccess::ReminBattle.note_hit(args[0], args[1])
  end
  after("PokeBattle_Scene", :rewriteType, :optional => true) do |scene, _r, args|
    PokeAccess::ReminBattle.fight_effect(scene, args)
  end
end

# This game's fight buttons, and its hit points line as the floating text paints it, in place of the core's.
PokeAccess::Game.define("reminiscencia") do
  override("PokeAccess::Battle", :fight_type) do |_mod, original, args|
    PokeAccess::ReminBattle.button_type(args[0], args[1]) || original.call
  end
  override("PokeAccess::Battle", :fight_line) do |_mod, original, args|
    PokeAccess::ReminBattle.with_figures(original.call, args[1], args[2])
  end
  override("PokeAccess::Info", :move_info) do |_mod, original, args|
    PokeAccess::ReminBattle.hidden_power_info(args[0], args[1]) || original.call
  end
  override("PokeAccess::Battle", :announce_hp_change) do |_mod, _original, args|
    PokeAccess::ReminBattle.hp_change(args[0], args[1])
  end
end
