module PokeAccess
  # Hidden Power (Introforza), whose button the fight menu (0177) and the summary (0223) paint with the type its
  # Pokemon's IVs give it, and the summary's details with that power, where the move's own data says Normal and 60.
  module XenoverseHiddenPower
    ID = 333

    # The [type, power] a Pokemon's Hidden Power is painted with, remembered for the move's sheet; nil for another move.
    def self.of(move, pokemon)
      return nil unless pokemon && PokeAccess::MoveInfo.id_of(move) == ID
      @shown = [move, pbHiddenPower(pokemon.iv)]
      @shown[1]
    end

    # The [type, power] a move was last painted with, or nil.
    def self.shown(move)
      @shown && @shown[0].equal?(move) ? @shown[1] : nil
    end

    # The move's sheet with the type and power it is painted with.
    def self.sheet(move, reading, type, power)
      data = PokeAccess::Data
      category = PokeAccess::MoveInfo.category_word(PokeAccess::MoveInfo.category_of(move))
      PokeAccess::MoveInfo.leveled(reading, move.name.to_s, data.type_name(type), power, data.move_accuracy(ID),
                                   :cat => category, :pp => move.pp, :total_pp => move.totalpp, :desc => data.move_description(ID))
    end
  end
end

PokeAccess::Game.define("xenoverse") do
  hidden = PokeAccess::XenoverseHiddenPower
  override("PokeAccess::Battle", :fight_type) do |_mod, original, args|
    found = hidden.of(args[0], (args[1].pokemon rescue nil))
    found ? found[0] : original.call
  end
  override("PokeAccess::Summary", :shown_type) do |_mod, original, args|
    found = hidden.of(args[0], args[1])
    found ? found[0] : original.call
  end
  override("PokeAccess::Info", :move_info) do |_mod, original, args|
    found = hidden.shown(args[0])
    found ? hidden.sheet(args[0], args[1], found[0], found[1]) : original.call
  end
end
