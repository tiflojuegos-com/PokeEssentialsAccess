# Circuito (map 70), off the Rancho Fresco (map 69): a TM lies at the far end (event 2, switch 134) past nineteen Tauros
# that go back and forth along five tiles each and send the player back to the ranch on touching them. No way keeps off
# every line, so with the puzzle assist it is told by stations, as Tunia's hacking levels are (RevivalHack::STATIONS).
PokeAccess::Game.define("revival") do
  mechanic(:state, 70) do
    obstacle(/\ATAUROS/, :moving => true)
    arrival_hint :rv_tauros_rule, :once => true
    hint :rv_tauros_walk
    solved { $game_switches[134] }
    PokeAccess::RevivalHack::STATIONS[70].select { |s| s[3] }.each_with_index do |s, k|
      spot :at => [s[0], s[1]], :label => [:rv_hack_wait_spot, { :n => k + 1 }], :assist => true, :onto => true
    end
  end

  mechanic(:state, 69, :part => :tauros) do
    auto
    sent_back lambda { $game_switches[134] ? nil : :rv_tauros_caught }, :maps => [70], :to => [30, 26]
  end
end
