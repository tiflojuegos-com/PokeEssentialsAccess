# Anil's edits to the SV Summary: the happiness written as figures beside its meter (value over maximum), the individual
# values' page, which paints each stat's effort and individual values and no stat, and the key the page that asks which
# move to forget paints for the Pokemon's whole sheet ("[Z] Ver Datos").
module PokeAccess
  module AnilSummary
    # The individual values' page as painted: each stat's EV and IV, the EVs spent out of the limit, the Hidden Power's
    # type and the nature's effect its tinted labels show.
    def self.values_text(pk)
      data = PokeAccess::SummaryGameData
      spent = 0
      rows = []
      GameData::Stat.each_main do |s|
        ev = pk.ev[s.id].to_i
        spent += ev
        rows.push(PokeAccess::I18n.t(:sm_eviv_row, :stat => s.name, :ev => ev, :iv => pk.iv[s.id].to_i))
      end
      rows.push(PokeAccess::I18n.t(:sm_ev_total, :n => "#{spent}/510"))
      type = data.type_name((pbHiddenPower(pk)[0] rescue nil))
      rows.push(PokeAccess::I18n.t(:sm_hidden_power, :t => type)) if type
      nature = PokeAccess::Summary.nature_effect_line(pk)
      rows.push(nature) if nature
      "#{PokeAccess::I18n.t(:sm_stats)}. #{rows.join('. ')}"
    end

    # Keeps the bracketed key the page of the move to forget has just painted, or that it painted none.
    def self.forget_painted(scene, rows)
      scene.instance_variable_set(:@access_forget_hint, rows.map { |r| r[0] }.find { |t| t =~ PokeAccess::KeyHints::KEY_TOKEN })
    end

    # That key as the player has it now, or nil; none while key hints are left out.
    def self.forget_hint(scene)
      hint = PokeAccess.ivar(scene, :@access_forget_hint)
      hint && PokeAccess::Verbosity.hints? ? PokeAccess::KeyHints.localize(hint) : nil
    end
  end
end

PokeAccess::Game.define("anil") do
  override("PokeAccess::EnhancedPokemonUI", :happiness_figures?) { |_mod, _original, _args| true }
  override("PokeAccess::SummaryGameData", :allstats_text) do |_mod, _original, args|
    PokeAccess::AnilSummary.values_text(args[0])
  end

  on_paint("PokemonSummary_Scene", :drawSelectedMove) do |scene, rows, _args|
    PokeAccess::AnilSummary.forget_painted(scene, rows)
  end
  override("PokeAccess::Summary", :forget_prompt) do |_mod, original, args|
    PokeAccess.sentences([original.call, PokeAccess::AnilSummary.forget_hint(args[0])])
  end
end
