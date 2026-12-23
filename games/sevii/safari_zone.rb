# Sevii's Safari Zone: the HUD a game opens paints the balls and the steps left beside a key and a bicycle, that key
# mounting it there with no menu. Said as it opens; the field key says the balls and the steps after that.
module PokeAccess
  module SeviiSafari
    # The key safari.png paints by the bicycle, for the button that mounts it (Scene_Map#update).
    PAINTED_KEY = 0x46

    # Says the HUD as it opens, queued, then the bicycle's key while key hints are said.
    def self.opened
      counts = PokeAccess::Battle.field_event_text
      return unless counts
      hint = PokeAccess::I18n.t(:sv_safari_bike, :key => PokeAccess::SeviiDex.key_names(:F5, nil, PAINTED_KEY))
      PokeAccess.speak(PokeAccess::Verbosity.with_hint(counts, hint), false)
    end
  end
end

PokeAccess::Game.define("sevii") do
  after("SafariHUD", :initialize) { |_hud, _r, _a| PokeAccess::SeviiSafari.opened }
end
