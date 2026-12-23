# The Rosewell Gallery's crossing (games/ashenfrost/puzzles/rosewell_gallery.rb), walked as the assist's line of each
# stretch tells it over the gallery's own passages, under its three spotlights, which move as the game moves them.
class AshenfrostGalleryGdTest < PokeAccessTest
  # The ways out of each tile from the row 4 and the column 4 on, a digit a tile: 1 down, 2 left, 4 right and 8 up.
  WAYS = %w[
      00057f730000 047fffff7300 00dffffeeb00 00dfffb00900 05ffffb05b00 0cffffb0db00 00dfffb0db00 00dfffb0ca00
      05ffffb00000 0dfeefe67300 0db00900db00 0df77f77fb00 0deefffffb00 0900dffffb00 0d30dffffb00 0db0dffffa00
      0db0dfffb000 0ca0dfffb000 0000dffff200 0577ffffb000 0dffffffb000 0cfffffee300 00dfffb00900 05feffb00900
      0db0dfb00900 0df7fff77b00 0dfffffffb00 0cfffffffa00 00dfffffb000 05fffffff300 0dfffffffb00 0cfffffffa00
      00ceeeeea000
  ]
  STEPS = { :down => [0, 1, 1], :left => [-1, 0, 2], :right => [1, 0, 4], :up => [0, -1, 8] }
  LANGS = [:es, :en, :de, :fr, :pl, :pt]
  # Where the door leaves the player, and the tile below which the office's door is.
  DOOR = [9, 4]
  OFFICE = [9, 36]
  # Frames, of forty a second, a tile takes to run.
  RUN = 5

  # A spotlight over three tiles by three, from (x, y), its lower left corner.
  class Light
    attr_reader :x, :y

    def initialize(x, y, per, route, dice)
      @x, @y, @per, @route, @dice = x, y, per, route, dice
      @left = @turn = 0
      @facing = :down
    end

    def on?(x, y); x.between?(@x, @x + 2) && y.between?(@y - 2, @y); end

    # One frame, as Game_Event#update: nothing far from the screen, whose top follows the player.
    def frame(px, py)
      top = [[(py * 32) - 176, 0].max, 28 * 32].min
      return unless ((@y + 1) * 32) - top - 96 <= 448 && ((@y + 1) * 32) - top >= -64
      @left -= 1 if @left > 0
      return if @left > 0
      @route ? follow_route : seek(px, py)
    end

    private

    # The page's own route, over and over, with the frame its end takes.
    def follow_route
      if @turn == @route.length
        @turn = 0
      else
        go(*@route[@turn])
        @turn += 1
      end
    end

    # Game_Character#move_type_toward_player.
    def seek(px, py)
      sx = @x + 1 - px
      sy = @y - 1 - py
      sides = STEPS.keys
      return head(sides[@dice.rand(4)], false) if sx.abs + sy.abs >= 20
      case @dice.rand(6)
      when 0..3 then towards(sx, sy)
      when 4 then head(sides[@dice.rand(4)], false)
      else head(@facing, false)
      end
    end

    def towards(sx, sy)
      return if sx == 0 && sy == 0
      across = sx.abs == sy.abs ? @dice.rand(2) == 0 : sx.abs > sy.abs
      head(across ? (sx > 0 ? :left : :right) : (sy > 0 ? :up : :down), true)
    end

    def head(side, turns)
      @facing = side if turns
      go(STEPS[side][0], STEPS[side][1])
    end

    def go(dx, dy)
      @x += dx
      @y += dy
      @left = @per
    end
  end

  # Frames a line of the assist takes to be heard, a letter: fifteen letters a second.
  LETTER = 40 / 15.0

  def setup
    super
    Harness.load_puzzles("ashenfrost")
    @steps = {}
    $game_map.map_id = PokeAccess::AshenRosewell::GALLERY
    PokeAccess::Config.puzzle_assist = true
  end

  test "each stretch has a line of its own, the same steps in every language, and short enough" do
    [[9, 4], [6, 8], [6, 27], [6, 36], [10, 24]].each do |x, y|
      told = LANGS.map { |lang| steps_at(x, y, lang) }
      assert_equal [told[0]] * LANGS.length, told, "#{x}, #{y}"
      refute_empty told[0]
    end
    assert_empty steps_at(8, 18, :en)
    assert_operator LANGS.map { |lang| line_at(6, 27, lang).length }.max, :<=, 45, "the one said with a light drawing near"
    LANGS.each { |lang| assert_includes line_at(6, 8, lang), "2 #{PokeAccess::I18n.t(:dir_down)}. ", "the steps before the rest" }
  end

  test "the line of each tile leads to the next place, with nothing in the way" do
    ends = { :door => [6, 8], :under => [6, 27], :office => OFFICE }
    met = tiles.map do |x, y|
      side = stretch_at(x, y)
      next unless ends[side]
      @x, @y = x, y
      steps_at(x, y, :en).each { |way, n| assert(walk(way, n) == n || n.nil?, "#{x}, #{y}: #{n} #{way}") unless [@x, @y] == OFFICE }
      assert_equal ends[side], [@x, @y], "#{side} from #{x}, #{y}"
      side
    end
    assert_equal ends.keys.sort_by { |k| k.to_s }, met.compact.uniq.sort_by { |k| k.to_s }
  end

  test "running each stretch as it is told gets to the office, now and then after a second try" do
    dice = Random.new(188)
    tries = Array.new(150) { crossings(dice, false) }
    assert_operator tries.count(1), :>=, 110, "most of the crossings go well at once"
    assert_operator tries.max, :<=, 8, "and starting over from the door ends them all"
  end

  test "hearing the second shelter's line whole before leaving it still leaves the time for most" do
    dice = Random.new(188)
    assert_operator Array.new(150) { crossings(dice, true) }.count(1), :>=, 90
  end

  test "walking the same steps never gets there, which is why the hint says to run" do
    dice = Random.new(188)
    assert_equal 0, Array.new(40) { cross(dice, RUN * 2, false) }.count(:office)
  end

  private

  # Every tile of the gallery the player can stand on.
  def tiles
    (0...WAYS.length).map { |r| (0...12).map { |c| [c + 4, r + 4] } }.flatten(1).select { |x, y| ways_at(x, y) != 0 }
  end

  def ways_at(x, y); WAYS[y - 4][x - 4, 1].to_i(16); end

  def stretch_at(x, y)
    $game_player.x, $game_player.y = x, y
    PokeAccess::AshenRosewell.stretch
  end

  # What the assist says on a tile, in a language.
  def line_at(x, y, lang)
    PokeAccess::Config.language = lang
    PokeAccess::Puzzles.label_of(PokeAccess::AshenRosewell.hint(stretch_at(x, y)))
  end

  # The steps of the line's first sentence with any: [side, tiles], or [side, nil] up to the wall.
  def steps_at(x, y, lang)
    @steps[[x, y, lang]] ||= begin
      text = line_at(x, y, lang)
      words = Hash[STEPS.keys.map { |side| [PokeAccess::I18n.t("dir_#{side}"), side] }]
      leg = /(?:(\d+) )?(?<![[:alpha:]])(#{words.keys.map { |w| Regexp.escape(w) }.join("|")})(?![[:alpha:]])/
      text.split(". ").map { |s| s.scan(leg).map { |n, word| [words[word], n && n.to_i] } }.find { |legs| !legs.empty? } || []
    end
  end

  # How many times the crossing is begun before the office is reached.
  def crossings(dice, listens)
    n = 1
    n += 1 until n > 20 || cross(dice, RUN, listens) == :office
    n
  end

  # One crossing, by the line of each place the player comes to. The first shelter's is heard whole, and left once the first
  # light has gone past in front; the second's, told ahead by it, is heard whole only by a player who listens, and left once
  # the last light goes away. Each turn and each wait takes a moment of its own.
  def cross(dice, pace, listens)
    lights = gallery_lights(dice)
    first, _second, last = lights
    waits = { :run => lambda { first.on?(6, 9) }, :last => lambda { last.on?(6, 31) } }
    @x, @y = DOOR
    4.times do
      side = stretch_at(@x, @y)
      if side == :run || (listens && side == :last)
        pause(lights, (line_at(@x, @y, :es).length * LETTER).round) or return :caught
      end
      return :caught unless waits[side].nil? || past?(lights, waits[side])
      pause(lights, 4 + dice.rand(12)) or return :caught
      steps_at(@x, @y, :en).each do |way, n|
        return :office if [@x, @y] == OFFICE && way == :down
        run_leg(lights, way, n, pace) && pause(lights, dice.rand(6)) or return :caught
      end
    end
    :lost
  end

  def gallery_lights(dice)
    diamond = [[-1, 1]] * 3 + [[1, 1]] * 3 + [[1, -1]] * 3 + [[-1, -1]] * 3
    [Light.new(9, 8, 5, diamond, dice), Light.new(11, 19, 20, nil, dice), Light.new(5, 31, 4, [[1, 0]] * 8 + [[-1, 0]] * 8, dice)]
  end

  # Waits for a light to come by and go; false if one reaches the player.
  def past?(lights, by)
    [true, false].all? do |there|
      frames = 0
      until by.call == there
        return false unless tick(lights) && (frames += 1) < 400
      end
      true
    end
  end

  def pause(lights, frames); frames.times.all? { tick(lights) }; end

  # Runs one way, n tiles or up to the wall; false if a light reaches the player.
  def run_leg(lights, side, n, pace)
    !walk(side, n) { pace.times.all? { tick(lights) } }.nil?
  end

  # Goes one way, n tiles or up to the wall, as long as the block, asked at each tile, holds: the tiles gone, or nil.
  def walk(side, n)
    dx, dy, bit = STEPS[side]
    gone = 0
    while gone != n && (ways_at(@x, @y) & bit) != 0
      @x += dx
      @y += dy
      gone += 1
      return nil if block_given? && !yield
    end
    gone
  end

  # One frame of the lights; false if one is on the player.
  def tick(lights)
    lights.each { |light| light.frame(@x, @y) }
    lights.none? { |light| light.on?(@x, @y) }
  end
end
