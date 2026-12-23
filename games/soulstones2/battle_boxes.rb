# Soulstones 2's own databoxes, a boss's (Rejuvenation-Style Boss Battles) and that of raids and sides of three (Raid
# Battles): their icons are read as the stock box's, a foe's in the boss's is told as a boss, and the shields it keeps drawn
# are said as it comes up and when they rise, and on the HP and foe keys.
module PokeAccess
  module SS2BattleBoxes
    # The shields a boss's box draws, on the foe's side only, or 0.
    def self.shields(battler)
      boss?(battler) ? [battler.shieldCount.to_i, 0].max : 0
    end

    # A count of shields as said.
    def self.words(left)
      PokeAccess::I18n.t(:ss2_shields, :n => left)
    end

    # Whether a battler shows in the boss's picture: a boss of the foe's side, as the player's side takes the stock one.
    def self.boss?(battler)
      (battler.isbossmon rescue false) && battler.index.to_i.odd? ? true : false
    end

    # Says a boss's shields the first time its box is painted and when they are more than it last drew; after its marks,
    # which name it as it comes up, without its name.
    def self.painted(box)
      battler = PokeAccess.ivar(box, :@battler)
      pk = battler ? (battler.pokemon rescue nil) : nil
      return unless pk
      left = shields(battler)
      last = PokeAccess.ivar(battler, :@pa_shields)
      battler.instance_variable_set(:@pa_shields, [pk, left])
      before = last && last[0].equal?(pk) ? last[1] : 0
      return unless left > before
      named = !(last && last[0].equal?(pk)) && PokeAccess::Verbosity.keep?(:battle_marks, :medium)
      PokeAccess.speak(named ? words(left) : "#{battler.name}, #{words(left)}", false)
    end

    # A battler's marks with the shields drawn on its box after them.
    def self.marks(battler, marks)
      left = shields(battler)
      left > 0 ? [marks, words(left)].flatten : marks
    end

    # A battler's HP line, with its shields at the end where the marks that carry them are left out.
    def self.state(battler, line)
      return line if line.nil? || PokeAccess::Verbosity.keep?(:battle_marks, :medium)
      left = shields(battler)
      left > 0 ? "#{line}, #{words(left)}" : line
    end
  end
end

PokeAccess::Game.define("soulstones2") do
  after("Battle::Scene::BossPokemonDataBox", :refresh) { |box, _r, _a| PokeAccess::SS2BattleBoxes.painted(box) }

  ["Battle::Scene::BossPokemonDataBox", "Battle::Scene::RaidPokemonDataBox"].each do |cname|
    around(cname, :refresh) do |box, nxt, _a|
      PokeAccess::Battle.marks_around(box) { nxt.call }
    end
  end

  override("PokeAccess::Battle", :boss_box?) { |_mod, _original, args| PokeAccess::SS2BattleBoxes.boss?(args[0]) }

  override("PokeAccess::Battle", :shown_marks) do |_mod, original, args|
    PokeAccess::SS2BattleBoxes.marks(args[0], original.call)
  end

  override("PokeAccess::Battle", :battler_state) do |_mod, original, args|
    PokeAccess::SS2BattleBoxes.state(args[0], original.call)
  end
end
