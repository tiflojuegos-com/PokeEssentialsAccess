# Rosewell Gallery flashback of Case Four (maps 187 to 189): three spotlights three tiles wide (map 188, events 2, 4, 6)
# sweep the gallery; one that reaches the player sends them back to (14, 8) on map 187. The office computer (map 189,
# EV1) takes "Rose" (said by assist_answers.rb) and turns them off (switch 88); the way out (EV9) waits for it. The first
# circles a diamond over the rows 6 to 14, the second heads for the player at a quarter of a run's pace, wherever there are
# walls, and the last sweeps the rows 29 to 31 across. The assist tells the run that passes them a stretch at a time, by
# where the player stands: the second one leaves only a couple of seconds at the second shelter.
module PokeAccess
  module AshenRosewell
    ENTRANCE = 187
    GALLERY = 188
    # The legs from the first shelter, at (6, 8), which no light reaches, to the second, at (6, 27), out of the last one's:
    # each a direction, run until the wall, or an offset in tiles. They draw the second light to the gap on the left.
    RUN = [:down, :left, :down, :up, :right, :down, :right, :down, [-1, 0], :down, :left, [1, 0], [0, 2]]
    LAST = [:down]
    # Each stretch and its line, those said as the player comes to it first; the others wait for the info key.
    SAID = { :door => :afa_gallery_door, :run => :afa_gallery_run, :last => :afa_gallery_last, :office => :afa_gallery_office }
    ASKED = { :under => :afa_gallery_under, :lit => :afa_gallery_lit }

    # The stretch the player is on: the rows by the door and the way from them to the first shelter, that one, the rows
    # above the last light, the second shelter, below that light, or where the lights sweep.
    def self.stretch
      x, y = $game_player.x, $game_player.y
      return :office if y >= 32
      return :last if x == 6 && y.between?(26, 28)
      return :under if y.between?(22, 28)
      return :run if x == 6 && y == 8
      y <= 5 || (x == 6 && y <= 7) ? :door : :lit
    end

    # The legs from the player's tile to the next place of a stretch; the door's own step to (9, 4) is taken as done.
    def self.way(stretch)
      x, y = $game_player.x, $game_player.y
      case stretch
      when :door then x == 6 ? [[0, 8 - y]] : [[0, 5 - [y, 4].max], [6 - x, 0], [0, 3]]
      when :run then RUN
      when :office then [[9 - x, 0], :down]
      when :under then under_way(x, y)
      else LAST
      end
    end

    # The legs to the second shelter from the rows above the last light: along the row 25, or straight from its column or
    # the gap beside it; the last column of the row 22 opens to the left alone.
    def self.under_way(x, y)
      return [[1, 0], [0, 27 - y]] if x == 5 && y > 25
      return [[0, 27 - y]] if x == 6
      return [[-1, 0]].concat(under_way(x - 1, y)) if x == 13 && y < 25
      [[0, 25 - y], [6 - x, 0], [0, 2]]
    end

    # Some legs in words, in order, less those of no tiles.
    def self.legs(list)
      words = list.map { |leg| leg.is_a?(Symbol) ? PokeAccess::I18n.t("dir_#{leg}") : PokeAccess::Puzzles.offset_phrase(leg[0], leg[1]) }
      words.reject { |word| word.empty? }.join(", ")
    end

    # The assist's line on a stretch.
    def self.hint(stretch)
      [SAID[stretch] || ASKED[stretch], { :legs => legs(way(stretch)), :last => legs(LAST) }]
    end

    # Whether the computer has turned the spotlights off.
    def self.lights_off?; $game_switches[88] ? true : false; end
  end
end

PokeAccess::Game.define("ashenfrost") do
  gallery = PokeAccess::AshenRosewell
  mechanic(:state, gallery::GALLERY, :part => :afa_spotlights) do
    auto
    obstacle(/\ASpotlight\z/, :moving => true, :label => :afa_spotlight)
    arrival_hint :afa_gallery_rule, :once => true
    gallery::SAID.keys.concat(gallery::ASKED.keys).each do |stretch|
      phase lambda { PokeAccess::Puzzles.assist? && !gallery.lights_off? && gallery.stretch == stretch },
            :hint => lambda { gallery.hint(stretch) }, :quiet => gallery::ASKED.key?(stretch)
    end
    solved(nil, :quiet => true) { gallery.lights_off? }
  end

  mechanic(:state, gallery::ENTRANCE, :part => :afa_spotlights) do
    auto
    sent_back :afa_gallery_caught, :maps => [gallery::GALLERY], :to => [14, 8], :from => [5, 14, 4, 36]
  end
end
