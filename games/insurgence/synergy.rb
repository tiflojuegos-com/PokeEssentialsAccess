module PokeAccess
  # Insurgence's synergy gauge (PokemonDataBox#refresh, 068_PokeBattle_ActualScene.rb): beside the box of its armoured
  # Gardevoir, Lucario and Mewtwo and of Mega Machamp, five steps that fill as it takes damage and, once Burst Mode is
  # on, empty as the burst runs out.
  module InsurgenceSynergy
    # The species that wear the gauge and the forms they wear it in.
    FORMS = { :GARDEVOIR => [2, 3], :LUCARIO => [2, 3], :MACHAMP => [1], :MEWTWO => [4, 5] }
    # The gauge's steps, and how many of them the whole of the Pokemon's HP in damage would fill.
    STEPS = 5
    STEPS_PER_BAR = 10

    # Whether a battler's box paints the gauge: by its Pokemon's own species, whatever it is disguised as.
    def self.worn?(b)
      species = (b.pokemon.species rescue nil)
      return false if species.nil?
      sym = FORMS.keys.find { |k| (PBSpecies.const_get(k) rescue nil) == species }
      sym && FORMS[sym].include?((b.form rescue 0)) ? true : false
    end

    # The steps the gauge paints full, 0 for a battler that knows no burst attack.
    def self.level(b)
      return 0 unless (b.moves || []).any? { |m| m && m.isBurstAttack? }
      raw = if burst?(b)
              b.effects[PBEffects::SynergyBurst].to_i
            else
              (b.effects[PBEffects::SynergyBurstDamage].to_f * STEPS_PER_BAR).floor
            end
      [[raw, 0].max, STEPS].min
    end

    # Whether the gauge is painted as Burst Mode's.
    def self.burst?(b)
      b.effects[PBEffects::BurstMode] ? true : false
    end

    # The gauge in words, or nil for a battler whose box paints none.
    def self.text(b)
      return nil unless worn?(b)
      PokeAccess::I18n.t(burst?(b) ? :ins_burst : :ins_synergy, :n => level(b), :total => STEPS)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("insurgence") do
  override("PokeAccess::Battle", :shown_marks) do |_m, original, args|
    gauge = PokeAccess::InsurgenceSynergy.text(args[0])
    gauge ? original.call.dup.push(gauge) : original.call
  end
end
