# The lasting effects the game adds to the field in battle ([001] Battle.rb), on the field key beside the screens and
# rooms core says, each by its move's name: Bunker Down, which halves the damage a side takes and keeps it from leaving,
# and Amity Wind, which leaves everyone without attacking moves.
module PokeAccess
  module SlldBattleField
    # PBEffects constant of a side's effect and of the whole field's => the move that sets it.
    SIDE = [:BunkerDown, :BUNKERDOWN]
    FIELD = [:AmityWind, :AMITYWIND]

    # Appends each side's Bunker Down, as core says a screen.
    def self.sides(out)
      sides = PokeAccess.ivar(PokeAccess::Battle.battle, :@sides) || []
      [:bt_side_yours, :bt_side_foe].each_with_index do |side, i|
        next unless on?(sides[i], SIDE[0])
        out.push(PokeAccess::I18n.t(:bt_side_effect, :effect => move(SIDE), :side => PokeAccess::I18n.t(side)))
      end
    end

    # Appends Amity Wind while it blows.
    def self.field(out)
      out.push(move(FIELD)) if on?(PokeAccess.ivar(PokeAccess::Battle.battle, :@field), FIELD[0])
    end

    # Whether an effect counts turns on a side or on the field.
    def self.on?(place, effect)
      !place.nil? && place.effects[PBEffects.const_get(effect)].to_i > 0
    end

    # The name the game gives an effect's move.
    def self.move(entry); PokeAccess::Data.move_name(entry[1]).to_s; end
  end
end

PokeAccess::Game.define("slld_anime") do
  # The first battle button reads "ATTACK" in its picture.
  names(:command_names, :bt_cmd_fight => :slld_cmd_attack)

  override("PokeAccess::Battle", :field_sides) do |_mod, original, args|
    original.call
    PokeAccess::SlldBattleField.sides(args[0])
  end
  override("PokeAccess::Battle", :field_terrain) do |_mod, original, args|
    original.call
    PokeAccess::SlldBattleField.field(args[0])
  end
end
