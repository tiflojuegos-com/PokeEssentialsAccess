# World Frontier's summary ("Cambios en LBDS" 038_UI_Summary, WF Estadisticas): page one paints the G-Max Factor, the
# Dynamax level and the mechanic the Pokemon uses in battle where others paint its trainer, ID and experience, and no
# friendship; the stats page has no Dynamax meter; the columns page writes each stat's value and effort points alone.
module PokeAccess
  module WfSummary
    # What page one paints after the item: "No" where there is no G-Max Factor (the header names the one it has), the
    # Dynamax level its bar shows and the mechanic.
    def self.facts(pk)
      out = []
      out.push("#{_INTL('Gigamax')}: #{_INTL('No')}.") unless (pk.gmax_factor? rescue false)
      out.push(PokeAccess::I18n.t(:dmax_level, :n => dynamax_level(pk)))
      mechanic = (pk.current_mechanic_name rescue nil)
      out.push("#{_INTL('Mecánica')}: #{mechanic}.") if mechanic
      out
    end

    # The Dynamax level the page's bar fills: none for a Pokemon that cannot Dynamax or while the game's switch bars it.
    def self.dynamax_level(pk)
      off = (::Settings::NO_DYNAMAX rescue nil)
      return 0 if off && ($game_switches[off] rescue false)
      (pk.dynamax_able? rescue false) ? [[pk.dynamax_lvl.to_i, 0].max, 10].min : 0
    end

    # The columns page: each stat's value and effort points, the points spent of the most a Pokemon takes and what the
    # nature raises and lowers, which its labels are tinted for.
    def self.columns(pk)
      rows = []
      used = 0
      GameData::Stat.each_main do |s|
        ev = pk.ev[s.id].to_i
        used += ev
        value = PokeAccess::SummaryGameData.stat_value(pk, s.id)
        rows.push(PokeAccess::I18n.t(:wf_sm_row, :stat => s.name, :tot => value, :ev => ev))
      end
      rows.push(_INTL("EVs: {1} / {2}", used, ::Pokemon::EV_LIMIT))
      PokeAccess.sentences([PokeAccess::I18n.t(:sm_stats)] + rows + [PokeAccess::Summary.nature_effect_line(pk)])
    end
  end

  # World Frontier's party panels draw the icon of the item each Pokemon holds, not the stock one that only tells there
  # is one, and no level (Cambios en LBDS 037_UI_Party); the bag's panels keep the stock icon and the level.
  module WfPartyPanel
    # The words for the item icon of the party panel being read, or nil off the party screen or with no item.
    def self.item(pk)
      names = PokeAccess::Party.panel ? PokeAccess::Party.items_shown(pk) : []
      names.empty? ? nil : PokeAccess::I18n.t(:wf_pty_item, :item => names.join(", "))
    end
  end
end

PokeAccess::Game.define("worldfrontier") do
  override("PokeAccess::Summary", :trainer_facts) { |_m, _original, args| PokeAccess::WfSummary.facts(args[0]) }
  override("PokeAccess::SummaryGameData", :allstats_text) { |_m, _original, args| PokeAccess::WfSummary.columns(args[0]) }
  override("PokeAccess::Dynamax", :meter) { |_m, _original, _args| nil }
  override("PokeAccess::EnhancedPokemonUI", :happiness) { |_m, _original, _args| nil }
  override("PokeAccess::Party", :panel_level?) { |_m, original, _args| PokeAccess::Party.panel ? false : original.call }
  override("PokeAccess::Party", :held_icon) { |_m, original, args| PokeAccess::WfPartyPanel.item(args[0]) || original.call }
end
