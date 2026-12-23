# Siga's gym (map 7): sap from the palms (events 2 to 18, variable 64) is spent at a vat for a potion of the vat's colour
# (variable 65, switches 233 green, 234 red, 235 brown, 236 blue; each vat gives one once, and none while one is
# carried), and only the right potion clears the thorns: red the first group (events 27 to 31 and 33, switch 237), brown
# the second (events 32 and 34 to 38, switch 238). What a group checks is that its vat has been used; a wrong potion is
# spent there with the sap and starts a wild fight, the one way to be rid of it. Each vat is two events side by side.
# Only four palms give sap, just enough for every vat; a wild Pokemon jumps out of the rest, all drawn alike, and the
# assist tells them apart. Both groups gone ends it: no rule on arriving, nothing on the info key.
module PokeAccess
  module AfricanusSiga
    SAP = [2, 8, 11, 14]

    # A palm's name: with the assist, what it holds until it is used.
    def self.palm_label(ev)
      return :af_sap_palm if !PokeAccess::Puzzles.assist? || $game_self_switches[[7, ev.id, "A"]]
      SAP.include?(ev.id) ? :af_sap_palm_full : :af_sap_palm_wild
    end
  end
end

PokeAccess::Game.define("africanus") do
  mechanic(:state, 7) do
    auto
    name 2..18, lambda { |ev| PokeAccess::AfricanusSiga.palm_label(ev) }
    name 19, :af_vat_green
    name 21, :af_vat_red
    name 23, :af_vat_brown
    name 25, :af_vat_blue
    hide [20, 22, 24, 26]
    obstacle({ :events => [27, 28, 29, 30, 31, 33] }, :label => :af_thorns_first)
    obstacle({ :events => [32, 34, 35, 36, 37, 38] }, :label => :af_thorns_second)
    watch :var => 64, :label => :af_sap, :on => :af_yes, :off => :af_no
    watch :var => 65, :label => :af_potion, :on => :af_yes, :off => :af_no
    count :af_thorns_cleared, :switches => [237, 238]
    arrival_hint :af_siga_rule
    solved { $game_switches[237] && $game_switches[238] }
    held = lambda { PokeAccess::Puzzles.assist? && $game_variables[65].to_i > 0 }
    groups = [[:af_siga_first, 234, lambda { !$game_switches[237] }],
              [:af_siga_second, 235, lambda { $game_switches[237] && !$game_switches[238] }]]
    groups.each do |title, vat, live|
      phase(lambda { live.call && held.call && !$game_switches[vat] }, :title => title,
            :hint => :af_siga_wrong_hint)
      phase(lambda { live.call && held.call }, :title => title, :hint => :af_siga_use_hint)
      phase(live, :title => title, :hint => "#{title}_hint".to_sym)
    end
  end
end
