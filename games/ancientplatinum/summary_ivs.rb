# Ancient Platinum's summary adds a page of its own to the v22 screen (PAGE_HANDLERS :stats, "IVs", 006_UI_Summary.rb):
# the HP individual value where the HP stands, each other stat's value under its "IV" label, coloured by the nature,
# and the ability with its description. Core's v22 reader says no body for a page it does not know.
module PokeAccess
  module APSummary
    # The IV page's body: each stat's individual value, the nature's effect its colours show, then the ability.
    def self.ivs_text(pk)
      rows = []
      GameData::Stat.each_main { |s| rows.push(PokeAccess::I18n.t(:ap_sum_iv, :stat => s.name, :iv => pk.iv[s.id].to_i)) }
      parts = [rows.join(", "), PokeAccess::Summary.nature_effect_line(pk), PokeAccess::Summary.ability_line(pk)]
      PokeAccess.sentences(parts)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("ancientplatinum") do
  override("PokeAccess::SummaryV22", :body_for) do |_mod, original, args|
    args[1] == :stats ? PokeAccess::APSummary.ivs_text(args[0]) : original.call
  end
end
