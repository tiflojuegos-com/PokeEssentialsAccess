module PokeAccess
  # A Max Raid battle of ZUD's: in place of its level and sex the boss's databox paints the turns and the knock outs left
  # and, while it is up, the barrier's bars; said, queued, as the box repaints one that changed, and on the boss's HP key
  # line. The databoxes of the release for v19.1 (its own and the Elite Battle DX patch's) and of the port to v20 alike.
  module ZudRaidBattle
    # Whether a battler is the raid's boss.
    def self.boss?(battler)
      (battler.effects[PBEffects::MaxRaidBoss] rescue false) ? true : false
    end

    # What the boss's box paints, as [key, value, line]; none for any other battler.
    def self.counters(battler)
      return [] unless boss?(battler)
      effects = battler.effects
      kos = [effects[PBEffects::KnockOutCount].to_i, 0].max
      out = [[:ss2_raid_turns, turns(effects), nil], [:ss2_raid_kos, kos, nil]]
      out = out.map { |key, n, _line| [key, n, PokeAccess::I18n.t(key, :n => n)] }
      bars = effects[PBEffects::RaidShield].to_i
      if bars > 0
        max = effects[PBEffects::MaxShieldHP].to_i
        out.push([:ss2_raid_shield, bars, PokeAccess::I18n.t(:ss2_raid_shield, :n => bars, :max => max)])
      end
      out
    end

    # The turns left as painted: the Dynamax count itself in the port to v20, one less in the release for v19.1.
    def self.turns(effects)
      n = effects[PBEffects.const_get("Dynamax")].to_i
      PokeAccess::Engine.has?("Battle::Scene::PokemonDataBox#draw_raid_counters") ? n : [n - 1, 0].max
    end

    # A repaint of a databox: says the counters that changed since the battle's last paint, every one on its first.
    def self.box_painted(box)
      battler = PokeAccess.ivar(box, :@battler)
      battle = (battler.battle rescue nil)
      return unless battle && boss?(battler)
      shown = counters(battler)
      PokeAccess::Cursor.reset(battle, :ss2_raid_shield) unless shown.any? { |key, _n, _line| key == :ss2_raid_shield }
      fresh = shown.select { |key, n, _line| PokeAccess::Cursor.changed?(battle, key, n) }
      PokeAccess.speak(fresh.map { |c| c[2] }.join(", "), false) unless fresh.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A battler's HP line with the boss's counters ahead of the stat changes that close it.
    def self.state(battler, line)
      raid = line ? counters(battler).map { |c| c[2] } : []
      return line if raid.empty?
      changes = PokeAccess::Battle.stat_changes(battler).to_s
      cut = !changes.empty? && line[-changes.length..-1] == changes ? line.length - changes.length : line.length
      "#{line[0, cut]}, #{raid.join(', ')}#{line[cut..-1]}"
    end
  end
end

PokeAccess::Hooks.override(PokeAccess::Battle, :note_marks, :tag => "zud_raid_battle") do |_mod, original, args|
  marks = original.call
  PokeAccess::ZudRaidBattle.box_painted(args[0])
  marks
end
PokeAccess::Hooks.override(PokeAccess::Battle, :battler_state, :tag => "zud_raid_battle") do |_mod, original, args|
  PokeAccess::ZudRaidBattle.state(args[0], original.call)
end
PokeAccess::Hooks.override(PokeAccess::Battle, :shown_level, :tag => "zud_raid_battle") do |_mod, original, args|
  PokeAccess::ZudRaidBattle.boss?(args[0]) ? nil : original.call
end
PokeAccess::Hooks.override(PokeAccess::Battle, :shown_sex, :tag => "zud_raid_battle") do |_mod, original, args|
  PokeAccess::ZudRaidBattle.boss?(args[0]) ? "" : original.call
end
