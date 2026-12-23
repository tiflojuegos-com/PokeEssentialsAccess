# Abandoned Subway (map 396): fourteen control panels, each turning the junction beside it through two or three positions
# (variables 251 to 264, from 0); Cara (event 2) checks the nine true ones and boards the train with switch 177 once they
# stand at 0, 0, 1, 0, 1, 2, 1, 1, 2, the way from the train in the south to the cracked wall at the north end, and "Reset
# Tracks" puts them all back at 0, said in her own words. The five "Fake" panels turn junctions off that way. The panels
# are numbered in reading order, and each is named with its lever's position and the rails its junction draws there.
module PokeAccess
  module SoulstonesSubway
    # Panels in reading order: [event, variable, right position or nil for a fake one, the junction drawn at each
    # position]. A junction is two pairs of sides (the letters of the :dir_ keys): its straight rail, then its curve.
    PANELS = [[98, 258, 1, %w[nsne oese]], [109, 259, 2, %w[nsno nsne oeno]], [131, 261, nil, %w[oeno nsno nsne]],
              [149, 263, nil, %w[nsso oeso]], [87, 257, 1, %w[oeso nsno oene]], [74, 256, 2, %w[oeno oene nsne]],
              [118, 260, nil, %w[oeno oene]], [140, 262, nil, %w[oene nsne]], [64, 255, 1, %w[oese oene]],
              [160, 264, nil, %w[nsno nsne oeno]], [48, 254, 0, %w[oeso oese]], [32, 253, 1, %w[oeso nsne oeno]],
              [12, 251, 0, %w[oeso oese]], [22, 252, 0, %w[oene oeno]]]
    BOARDED = 177
    # The cracked wall the last track runs into, until the train breaks it (switch 178).
    WALL = 170
    BROKEN = 178

    # A panel's row by its event, with its number from 1.
    def self.panel(ev_id)
      i = PANELS.index { |p| p[0] == ev_id }
      [PANELS[i], i + 1]
    end

    # A panel with its lever at position pos: its number, the position and how its junction lies.
    def self.at(ev_id, pos)
      row, n = panel(ev_id)
      a, b, c, d = row[3][pos].split(//).map { |side| PokeAccess::I18n.t("dir_#{side}".to_sym) }
      track = PokeAccess::I18n.t(:ss1_subway_track, :a => a, :b => b, :c => c, :d => d)
      [:ss1_subway_panel, { :n => n, :pos => pos, :track => track }]
    end

    # The name of a panel: as it stands now or, with the assist, that it is a fake one.
    def self.label(ev)
      row, n = panel(ev.id)
      return [:ss1_subway_fake, { :n => n }] if row[2].nil? && PokeAccess::Puzzles.assist?
      at(ev.id, $game_variables[row[1]].to_i)
    end

    # What pressing a panel shows, said as its page starts: how it is left; nothing once aboard, as the panels no longer
    # move.
    def self.press_line(ev)
      return nil if $game_switches[BOARDED]
      row = panel(ev.id)[0]
      at(ev.id, ($game_variables[row[1]].to_i + 1) % row[3].length)
    end

    # The presses each true panel still needs, as [[number, presses], ...].
    def self.presses
      out = []
      PANELS.each_with_index do |(_ev, var, right, tracks), i|
        next if right.nil?
        n = (right - $game_variables[var].to_i) % tracks.length
        out.push([i + 1, n]) if n > 0
      end
      out
    end

    # The assist's line: the presses left, panel by panel, or to ask Cara.
    def self.hint
      left = presses
      return :ss1_subway_ready if left.empty?
      parts = left.map { |n, k| PokeAccess::I18n.t(:ss1_subway_press, :panel => n, :n => k) }
      [:ss1_subway_hint, { :list => PokeAccess::Routes::Text.and_list(parts) }]
    end
  end
end

PokeAccess::Game.define("soulstones1") do
  sub = PokeAccess::SoulstonesSubway

  mechanic(:state, 396) do
    auto
    on_use sub::PANELS.map { |p| p[0] }, lambda { |ev| sub.press_line(ev) }

    name sub::PANELS.map { |p| p[0] }, lambda { |ev| sub.label(ev) },
         :when => lambda { |_ev| !$game_switches[sub::BOARDED] }
    spot(:event => sub::WALL, :label => :ss1_subway_wall, :when => lambda { !$game_switches[sub::BROKEN] })
    info { PokeAccess::I18n.t(:ss1_subway_goal) }
    arrival_hint :ss1_subway_rule, :once => true
    hint lambda { sub.hint }
    solved { $game_switches[sub::BOARDED] }
  end
end
