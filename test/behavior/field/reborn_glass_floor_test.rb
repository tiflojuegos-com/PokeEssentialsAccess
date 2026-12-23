# Pokemon Reborn's Glass Workstation (map 732), walked by the assist's steps alone: a player who does only what each one
# says, over the game's own floor and blocks (test/fixtures/reborn_glass_floor.txt), gets to the glass floor, the reader
# and the atrium's doors, from the story's start and from what wrong moves leave.
class RebornGlassFloorTest < PokeAccessTest
  # The floor with its blocks, the two partners and the player, by the game's rules: a waiting partner is solid, the one
  # that follows is a tile behind, and talking to one leaves the other where it stood.
  class Floor
    WAYS = { 2 => [0, 1, 1], 4 => [-1, 0, 2], 6 => [1, 0, 4], 8 => [0, -1, 8] }
    LIFTS = [[70, 24], [6, 24]]
    # What the blocks' pages ask of another block, by [block, key, value before, after].
    ASKS = { [9, 8, 1, 0] => [10, [0, 1]], [10, 6, 0, 2] => [9, [1]], [10, 6, 1, 2] => [9, [1]],
             [10, 6, 1, 0] => [9, [0]], [11, 2, 0, 1] => [12, [0]], [12, 6, 0, 1] => [11, [0]],
             [12, 6, 0, 2] => [11, [1]], [13, 6, 0, 2] => [14, [1]] }
    # The values each block goes from and to with a key.
    MOVES = { 1 => { 2 => [[0, 1]], 8 => [[1, 0]] }, 5 => { 2 => [[0, 1]], 8 => [[1, 0]] },
              6 => { 8 => [[0, 1]], 2 => [[1, 0]] }, 7 => { 8 => [[0, 1]], 2 => [[1, 0]] },
              9 => { 2 => [[0, 1]], 8 => [[1, 0]] }, 10 => { 4 => [[0, 1], [2, 1]], 6 => [[0, 2], [1, 2], [1, 0]] },
              11 => { 2 => [[0, 1]], 8 => [[1, 0]] }, 12 => { 4 => [[1, 0], [2, 0]], 6 => [[0, 1], [0, 2]] },
              13 => { 4 => [[0, 1], [2, 1]], 6 => [[0, 2], [1, 2]] }, 14 => { 6 => [[0, 1]] } }

    attr_reader :at, :waits, :with, :blocks, :frozen

    def self.data
      @data ||= File.read(File.join(File.dirname(__FILE__), "../../fixtures/reborn_glass_floor.txt"))
                    .split(/^== /).drop(1).inject({}) do |all, part|
        name, *lines = part.split("\n")
        all.merge(name => lines)
      end
    end

    def self.tiles(words); words.map { |w| w.split(",").map { |n| n.to_i } }; end

    def self.keyed_tiles(name)
      data[name].inject({}) { |all, l| all.merge(l.split(" ")[0] => tiles(l.split(" ").drop(1))) }
    end

    def self.blocks; @blocks ||= keyed_tiles("blocks"); end
    def self.channels; @channels ||= keyed_tiles("channels"); end
    def self.rails; @rails ||= tiles(data["rails"][0].split(" ")); end
    def self.doors; @doors ||= tiles(data["doors"][0].split(" ")); end

    def self.beside_channel
      @beside ||= data["frozen"].inject({}) { |all, l| all.merge(tiles([l.split(" ")[0]])[0] => l.split(" ")[1].hex) }
    end

    # param with the partner that follows, :e or :g; waits where each one waits
    def initialize(at, with, waits, blocks = {}, frozen = [])
      @at = at
      @with = with
      @waits = waits
      @blocks = Hash.new(0).merge!(blocks)
      @frozen = frozen
      @behind = nil
    end

    # Puts the game's variables, switches and player where the floor stands, with the lifts on once they work.
    def show(lifts, doors)
      $game_map.map_id = 732
      $game_player.x, $game_player.y = @at
      (1..14).each { |b| $game_variables[407 + b] = @blocks[b] }
      [397, 402, 403].each { |c| $game_variables[c] = @frozen.include?(c) ? 60 : 0 }
      $game_variables[404], $game_variables[405] = @waits[:g] || [0, 0]
      $game_variables[406], $game_variables[407] = @waits[:e] || [0, 0]
      { 410 => true, 946 => @with == :g, 947 => @with == :e, 957 => lifts, 958 => doors }
        .each { |s, on| $game_switches[s] = on }
      $game_variables[391] = 23
      @lifts = lifts
    end

    def solid?(tile)
      key = [@waits.values, @blocks.dup, @frozen.length]
      unless @solid && @solid[0] == key
        taken = {}
        (@waits.values + self.class.doors).each { |t| taken[t] = true }
        (1..14).each { |b| self.class.blocks["#{b}:#{@blocks[b]}"].to_a.each { |t| taken[t] = true } }
        self.class.channels.each { |c, tiles| tiles.each { |t| taken[t] = true } unless @frozen.include?(c.to_i) }
        @solid = [key, taken]
      end
      @solid[1][tile]
    end

    def self.channel_tiles; @channel_tiles ||= channels.values.flatten(1); end

    # The tile a press leads to from one, or nil.
    def press(way, from)
      dx, dy, bit = WAYS[way]
      to = [from[0] + dx, from[1] + dy]
      if self.class.rails.include?(to)
        far = [to[0] + dx, to[1] + dy]
        return solid?(to) || solid?(far) ? nil : far
      end
      channels = self.class.channel_tiles
      open = if channels.include?(to) || channels.include?(from)
               self.class.beside_channel[from].to_i
             else
               row = self.class.data["floor"][from[1] - 9]
               from[1] < 9 || from[0] < 6 || row.nil? ? 0 : row[from[0] - 6, 1].to_s.hex
             end
      open[WAYS.keys.index(way)] == 1 && !solid?(to) ? to : nil
    end

    # Every tile walked to, with the one it is come to from.
    def walked(from = @at)
      came = { from => nil }
      queue = [from]
      until queue.empty?
        at = queue.shift
        WAYS.keys.each do |way|
          to = press(way, at)
          next if to.nil? || came.key?(to)
          came[to] = at
          queue << to
        end
      end
      came
    end

    # Walks to a tile, by the lifts too once they work; true once there.
    def walk(goal)
      return true if goal == @at
      came = walked
      if came.key?(goal)
        @behind = behind(came[goal], goal)
        @at = goal
        return true
      end
      LIFTS.each_with_index do |lift, i|
        next unless @lifts && came.keys.any? { |x, y| (x - lift[0]).abs + (y - lift[1]).abs <= 1 }
        came = walked(LIFTS[1 - i])
        next unless came.key?(goal)
        @behind = behind(came[goal], goal)
        @at = goal
        return true
      end
      false
    end

    # Where the one that follows stands after a step: the tile left, or the rail gone over.
    def behind(from, to)
      return from if from.nil? || (from[0] - to[0]).abs + (from[1] - to[1]).abs == 1
      [(from[0] + to[0]) / 2, (from[1] + to[1]) / 2]
    end

    # Goes to a partner and talks to it: it follows, and the other stays where it stood behind.
    def fetch(who)
      tile = @waits[who]
      beside = WAYS.values.map { |dx, dy, _b| [tile[0] + dx, tile[1] + dy] }.find { |t| walk(t) }
      return false unless beside
      @waits[@with] = @behind || beside if @with
      @waits.delete(who)
      @with = who
      @behind = tile
      true
    end

    # Leaves the partner that follows on a tile: onto it, a step off, and Wait here.
    def leave(who, tile)
      return false unless @with == who && walk(tile)
      off = WAYS.keys.map { |way| press(way, tile) }.compact.first
      return false unless off
      @waits[who] = tile
      @with = nil
      @at = off
      true
    end

    # Uses a block's piece from a tile with a key held, as its page answers it.
    def move(block, tile, facing, key)
      return "Espeon does not follow" unless @with == :e
      return "no way to #{tile.inspect}" unless walk(tile)
      ahead = [tile[0] + WAYS[facing][0], tile[1] + WAYS[facing][1]]
      return "no piece of #{block} ahead" unless self.class.blocks["#{block}:#{@blocks[block]}"].include?(ahead)
      return "towards the player" if key == { 2 => 8, 8 => 2, 4 => 6, 6 => 4 }[facing]
      from, to = (MOVES[block][key] || []).find do |was, now|
        other, values = ASKS[[block, key, was, now]]
        was == @blocks[block] && (other.nil? || values.include?(@blocks[other]))
      end
      return "block #{block} stays" unless from
      @blocks[block] = to
      under = self.class.blocks["#{block}:#{to}"].any? { |t| t == @at || @waits.values.include?(t) }
      under ? "someone under block #{block}" : nil
    end

    def freeze(channel, tile, facing)
      return "Glaceon does not follow" unless @with == :g
      return "no way to #{tile.inspect}" unless walk(tile)
      ahead = [tile[0] + WAYS[facing][0], tile[1] + WAYS[facing][1]]
      return "no channel ahead" unless self.class.channels[channel.to_s].include?(ahead)
      @frozen << channel
      nil
    end

    # Out by a door of the room and in by the west lift.
    def out_and_in(door)
      return false unless walk(door)
      @behind = nil
      @at = LIFTS[1]
      true
    end
  end

  GOALS = { :glass => [[48, 28], false, false], :reader => [[40, 9], true, false], :doors => [[39, 9], true, true] }

  def setup
    super
    Harness.load_puzzles("reborn")
    @bags = [$bag, $PokemonBag]
    card = Object.new
    def card.pbQuantity(_item); 1; end
    def card.quantity(_item); 1; end
    $bag = $PokemonBag = card
    PokeAccess::Config.puzzle_assist = true
  end

  def teardown
    $bag, $PokemonBag = @bags
    super
  end

  # Does each step as told until none is left; what went wrong, or nil with the player on the goal's tile.
  def arrives(floor, phase)
    goal, lifts, doors = GOALS[phase]
    done = []
    40.times do
      floor.show(lifts, doors)
      _line, tile, _spot = PokeAccess::RebornGlassBlocks.advice
      step = (PokeAccess::RebornGlassBlocks.steps || [[:lost]])[0]
      return (floor.walk(goal) ? nil : "no way to the goal after #{done.inspect}") unless step
      done << step
      wrong = case step[0]
              when :e then floor.move(*step.drop(1))
              when :g then floor.freeze(*step.drop(1))
              when :fetch then floor.fetch(step[1]) ? nil : "#{step[1]} not reached"
              when :leave then floor.leave(step[1], tile) ? nil : "#{step[1]} not left at #{tile.inspect}"
              when :out then floor.out_and_in(tile) ? nil : "no way out"
              else "nothing told"
              end
      return "#{wrong}, after #{done.inspect}" if wrong
    end
    "no end to #{done.inspect}"
  end

  test "from Espeon freed to the atrium's doors, each step told is one the floor lets be taken" do
    floor = Floor.new([29, 28], :e, { :g => [24, 28] })
    assert_nil arrives(floor, :glass)
    floor = Floor.new([6, 24], floor.with, floor.waits, floor.blocks, floor.frozen)
    assert_nil arrives(floor, :reader)
    assert_nil arrives(floor, :doors)
  end

  test "the glass floor is reached with Glaceon shut in the north, a partner in the way or a block wrongly moved" do
    [[[20, 31], :e, { :g => [24, 28] }, {}], [[24, 29], :g, { :e => [25, 29] }, {}],
     [[23, 29], :g, { :e => [25, 29] }, {}], [[38, 28], nil, { :g => [37, 28], :e => [33, 29] }, {}],
     [[20, 31], :e, { :g => [20, 30] }, { 1 => 1 }],
     [[30, 38], :e, { :g => [16, 30] }, { 6 => 1 }], [[20, 31], :e, { :g => [24, 28] }, { 1 => 1, 2 => 1, 3 => 1 }]]
      .each do |at, with, waits, blocks|
      assert_nil arrives(Floor.new(at, with, waits.dup, blocks), :glass), [at, with, waits, blocks].inspect
    end
  end

  test "the reader and the doors are reached from the room block 7 shuts, and with a partner cut off by the blocks" do
    [[:reader, [43, 46], nil, { :g => [67, 27], :e => [44, 46] }, { 7 => 1, 10 => 1 }, [397]],
     [:reader, [42, 23], :e, { :g => [16, 30] }, { 1 => 1, 9 => 1, 10 => 2 }, [397]],
     [:reader, [20, 31], :e, { :g => [12, 36] }, { 10 => 1 }, [397]],
     [:reader, [43, 23], :e, { :g => [41, 22] }, { 1 => 1, 9 => 1, 10 => 2, 11 => 1 }, [397]],
     [:doors, [40, 9], :e, { :g => [42, 16] }, { 1 => 1, 9 => 1, 10 => 2, 11 => 1, 13 => 1, 14 => 1 }, [397, 403]],
     [:doors, [42, 15], :e, { :g => [43, 15] }, { 1 => 1, 9 => 1, 10 => 2, 11 => 1, 13 => 1, 14 => 1 }, [397, 403]],
     [:doors, [45, 18], :e, { :g => [45, 19] }, { 1 => 1, 9 => 1, 10 => 2, 11 => 1, 13 => 1, 14 => 1 }, [397, 403]],
     [:doors, [42, 11], nil, { :g => [45, 23], :e => [42, 12] },
      { 1 => 1, 9 => 1, 10 => 2, 11 => 1, 13 => 1, 14 => 1 }, [397, 403]],
     [:doors, [8, 36], nil, { :g => [8, 35], :e => [42, 23] },
      { 1 => 1, 9 => 1, 10 => 2, 12 => 1, 13 => 1, 14 => 1 }, [397, 403]]]
      .each do |phase, at, with, waits, blocks, frozen|
      floor = Floor.new(at, with, waits.dup, blocks, frozen)
      assert_nil arrives(floor, phase), [phase, at, with, waits, blocks].inspect
    end
  end

  test "the steps told are kept while nobody moves, and worked out again from another tile" do
    gb = PokeAccess::RebornGlassBlocks
    Floor.new([23, 29], :g, { :e => [25, 29] }).show(false, false)
    kept = gb.steps
    assert_same kept, gb.steps
    Floor.new([27, 29], :g, { :e => [25, 29] }).show(false, false)
    refute_same kept, gb.steps
  end

  test "a partner upstairs is told to be brought down, and one that waits nowhere here is said" do
    floor = Floor.new([48, 36], :e, {})
    floor.show(true, false)
    name = PokeAccess::I18n.t(:rbb_glass_glaceon)
    assert_equal PokeAccess::I18n.t(:rbri_fetch_lost, :who => name), PokeAccess::RebornGlassBlocks.step_line
    $game_switches[964] = true
    assert(PokeAccess::RebornGlassBlocks.steps.any? { |s| s == [:fetch, :g] })
  ensure
    $game_switches[964] = false
  end
end
