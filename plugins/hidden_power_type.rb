# Independent Hidden Power Type: each Pokemon's own Hidden Power type (hptype), which the memo page paints as an icon, said
# after the page's paragraph, and which the fight menu paints for the move.
module PokeAccess
  module HiddenPowerType
    # The name the plugin knows the move by.
    MOVE = "Hidden Power"

    # The type the fight menu paints for a battler's Hidden Power, or nil for another move.
    def self.of(move, battler)
      battler && move.name == MOVE ? battler.hptype : nil
    end

    def self.text(pk)
      t = (pk.hptype rescue nil)
      name = t ? (GameData::Type.get(t).name rescue nil) : nil
      name ? PokeAccess::I18n.t(:sm_hidden_power, :t => name) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Hooks.override("PokeAccess::SummaryGameData", :memo_extras, :tag => "hidden_power_type", :optional => true) do |_mod, original, args|
  (original.call || []) + [PokeAccess::HiddenPowerType.text(args[0])].compact
end

PokeAccess::Hooks.override(PokeAccess::BattleScene, :fight_type, :tag => "hidden_power_type") do |_mod, original, args|
  PokeAccess::HiddenPowerType.of(args[0], args[1]) || original.call
end
