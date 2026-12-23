# Tectonic's hints played out over the maps' real tiles, with the whole profile loaded in a process of its own: the
# Crumbling Canyon's boulders and times (maps 371, 373 and 370), the currents of Wave Lengths (407) and the Integration
# Chamber (382), and the Mirror Crevasse's crystals (380). With the puzzle assist on, each step takes the mod's own route
# to what the puzzles list, the boulder's goal or the right way, pressed one by one as the game moves the player, the
# boulders, the times and the water, until the puzzle is over. Gamedata pass.
class TectonicHintsGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    %w[world_builder side_world].each { |f| require File.join(Harness::ROOT, "test", "support", f) }

    MAP371 = [".................................................................",
              ".................................................................",
              ".................................................................",
              ".................................................................",
              "................................................##############...",
              "................##############................#################..",
              "..............#################...............########.########..",
              "..............######.##########...............#####..#.#...####..",
              "..............#####........####...............###....#.7#...####.",
              "..............###...........####..............###....#..#...#####",
              "..............###...........#####.............###E...#..#....####",
              "..............###E...EEE.....####.............#6##EEE#..7#...####",
              "..............#6##EEE#.#.....####..............7#66777#E.#....###",
              "...............7#66777#6#.....###.....###########.#......#....###",
              "......###########.#....##.....###.....################.#.#....###",
              "......##################7#....###....#################.#.#....###",
              ".....######.############.#....###....####.....#######..###....###",
              ".....####.....#######..###....###....####.........##..E##.....###",
              ".....####.....#...##..E##.....###....###..............#.#.....###",
              ".....###.......#....#.#.#.....###....###.........###..###....E###",
              ".....###..........#...###....E###....###E.........##...##..EE##6#",
              ".....###E.....##.......##..EE##6#....#6##....EEEEEEEEE#EEEE##66#.",
              ".....#6##....E##EEEE#EEEEEE##66#......###EEEE##66666666666666#...",
              "......###EEEE##66666666666666#........#66666666#.................",
              "......#66666666#................................................."]
    MAP373 = ["..............................................................................................",
              "..............................................................................................",
              "..............................................................................................",
              "..............................................................................................",
              "..............................................................................................",
              ".................########.......................................########......................",
              ".................################...............................################..............",
              "..............########################.......................########################.........",
              ".........############.#####..#.#########................###########..#####..#.#########.......",
              ".......#############.....#################............#############.....#################.....",
              "......###########...............#..#########.........###########................EE#########...",
              ".....#######.#............#..........########.......#######.#............#......##EE########..",
              ".....#####.............................#######......#####.......................#..#..#######.",
              ".....######.........#....................######.....######......................##.#....######",
              ".....###.##...............................#####.....###.##.......................#.#.....#####",
              ".....###EE....#...EE#EEEEEEEE...#..........####.....###EE....#...EE#EEEEEEEE...#.###......####",
              ".....#66##......EE##6666666##EEEEE..........###.....#66##......EE##6666666##EEEEE##........###",
              ".......###......##66#.....#66666##EEE.......###.......###......##66#.....#66666##EEE.......###",
              ".......###.....E###............#666##E......###.......###.....E###............#666##E......###",
              ".......#6#6###66#6#...............#6###########.......#6#677666#6#...............#6##......###",
              "........#E6666EEE#.................####EEEE####........#E6666EEE#.................###.....E###",
              "...................................###E....##6#...................................###E....##6#",
              "...................................#7##....###....................................#7##....###.",
              "...................................####....###....................................####....###.",
              "...................................####....###....................................####....###.",
              "...................................###.....###....................................###.....###.",
              "...................................##77###77##....................................##7777777##.",
              "...................................#666666666#....................................#666666666#."]
    MAP370 = [".......................................................................",
              ".......................................................................",
              ".......................................................................",
              ".......................................................................",
              ".......................................................................",
              ".......########........................########........................",
              "......##########......................##########.......................",
              ".....############....................############......................",
              ".....#####..#################........#####..#################..........",
              ".....####....####.############.......####....####.############.........",
              ".....###......#################......###......#################........",
              ".....###.......#####......######.....###.......#####......######.......",
              ".....###E......#.##........#####.....###E......#.##........#####.......",
              ".....#6##EEE...###......##..####.....#6##EEE...###......##..####.......",
              "......#666##E..##.......##...###......#666##E..##.......##...###.......",
              ".........#6###...............###.........#6###...............###.......",
              "..........#6##E...........EEE###..........#6##E...........EEE###.......",
              "...........#6##....EEEEEEE##666#...........#6##....EEEEEEE##666#.......",
              "............###EEEE##6666666#...............###EEEE##6666666#..........",
              "............#66666666#.....###########......#66666666#.....###########.",
              "..........................#############...................#############",
              "..........................#############...................#############",
              "..........................####.....####...................####.....####",
              "..........................####......###...................####......###",
              "..........................###.......###...................###.......###",
              "..........................###EE..EEE###...................###EE..EEE###",
              "..........................#66##EE##666#...................#66##EE##666#",
              "............................#666666#........................#666666#..."]
    MAP407 = ["...........................................................",
              "...........................................................",
              "...........................................................",
              "...........................................................",
              "..............................#############................",
              ".........................################.####....########.",
              ".......................#########...#....#######...#.######.",
              ".......................####################.###############",
              "......................######...lllllllllll######..##.######",
              "......................####....##########dull###############",
              "......................##.#EEE........###rruull######....###",
              ".....................####...#E#......#..rr.dlllll#.#....###",
              "...............#####.###.............#.###d.####.###....###",
              "..............#########.........######.###.d####.##....#E##",
              "..............###.#####......D.B#.......lllrrrr........##.#",
              ".........#######.............#..#...######.u###........###.",
              ".........#######.......########.#...######ul###.......#E##.",
              ".........###############.#####..........rr.ulll...###.##.#.",
              ".........###....rrrdll...#..##..##########ddlll###..#u###..",
              "........####...###rd####.##.#...##......##rrrrd###..#u###..",
              "........####...###d.####.#.##..#E#......#r####rrd####u###..",
              "........##.#....lllrrr...###...##.......#EE..r##drrrru###..",
              "........##.#...###u.###........########...#....#du####u##..",
              "........##..#..###uu###...l....#......#####....#du#..##.#..",
              "........##E.#...rrrull..###....##.#........#####..###...#..",
              ".........##E#..###dl####...#......#......###.....#.#.###...",
              "..........##E#.###dd#.....##...###.#.............#.##......",
              "..........#.##..##dd#..####..##....###...#.......#E##......",
              "..........#.##u.##dd##.#.....#.#####.#######....#.#.#......",
              "........###.##.......###udlll###.....#######....#E##.......",
              ".......##..##.#......rrr.dlll........#...#......###........",
              ".......#####..#.....####dl####.......#...#......###........",
              ".......########.....####dd####.....##....#..D.B.###........",
              ".......######........llllrrrr..####.......###.##.##........",
              ".......######........###.u###u#......#.....#.#..E##........",
              ".......###...........###ul###d###....EEEEEEEE...#.#........",
              ".......##.##.........rrr.ulll...##EEE#......#EEE#.#........",
              ".......##E..###.....####rrrrr....##.....#########..........",
              ".......#.#EEE..#.###EEEE#########.######...................",
              "........#...#...#EE#######EEEEE.#.##.......................",
              ".........####EEE####.....######EEE##.......................",
              "............#####.............#####........................"]
    MAP382 = ["...........................................................",
              "...........................................................",
              "...........................................................",
              "..............####.........................................",
              "..............#..#######...................................",
              "..............#........##..................................",
              ".............##.##########.................................",
              ".............#.#######.#.#.................................",
              ".............#.###...#.###.................................",
              "..............###....##########............................",
              "..............###......##.#######..........................",
              "..............##E#.....####..####..........................",
              ".............##.#.#....###.....##..........................",
              ".......#######.##.#......#.....##..........................",
              ".......############............####........................",
              ".......######..##........###...#..####.....................",
              ".......###..###......####E##D.B########....................",
              "......####....#......#######........###....................",
              "......#.##D.B#...####E##..##.........##....................",
              "......#.##D.B#..#######...##E.EEEE...##....................",
              "......#.##D.B#...##........##E#..#EEE##....................",
              "......#.#.#......##.........#####...##.....................",
              "......#.#E.###EEE##..............###.......................",
              "......#..#EEEE#...#........................................",
              ".......#.....#####.........................................",
              "........#####..............................................",
              "...........................................................",
              "...........................................................",
              "...........................................................",
              "...........................................................",
              "...........................................................",
              "...........................................................",
              "...........................................................",
              "...........................................................",
              "...........................................................",
              "...........................................................",
              "................#####......................................",
              ".........########...#####..................................",
              "........###############.######...............#####.........",
              "........###...###.....#.#.#####..............##############",
              "........##............#######.#.............#############.#",
              "........##...............#########..........###############",
              "........#E#..................#####........#########....#.##",
              "..........####..................##........#####........####",
              "............#.##................##........#####.........###",
              "............#EEE##..............##........###..........E###",
              "...............#..#.......###D.B##........###D.B.D.BEEE##E#",
              "...............#.##.......#.#...##........###.##...E##.#.#.",
              "...............#..........#.#..#.#........###E##..E#..#..#.",
              "..............##..#....###...##.E#........##..#E..#D.B#EE#.",
              "..............#....#...##########.........##...#E.....##...",
              "..............#E...#...##.....#E#.........#E#D.B#E#.##E#...",
              "...............#888#...##.udl.##...........##.......##.....",
              "...............#....##u##...r.##...........#E####...##.....",
              "...............#....##u##.....#####............#E###E#.....",
              "..............###.##.#u##.....#...#........................",
              "..............#.#..###u#.#####....#........................",
              ".............####...##u#..####.####........................",
              "...........###.#....##u####..#######.......................",
              "..........##.###....##u#.#....####.#.......................",
              "..........####......##u###.......###.......................",
              "..........##......rrrr.rrrr.......##.......................",
              "..........##..###.rrrrrulll.......##.......................",
              "..........##.#..#.llll.llll...####.#.......................",
              "..........#E#E##.####...######.EEEE#.......................",
              ".............###....#...#.#EEEE#...........................",
              ".............#EEEEE##...##E#...............................",
              "..................#########................................",
              "..................###...###......d.d.......................",
              "..................####..###......u.u.......................",
              "..................###E#####................................",
              "..................#E#####E#................................"]
    MAP380 = [".................................................................",
              ".................................................................",
              "#################################################################",
              "#################################################################",
              "#############################.......#############################",
              "#################################################################",
              "###############################...###############################",
              "#################################################################",
              ".........................#######.#######.........................",
              "............................###...###............................",
              "..............................#...#..............................",
              "..............................#...#..............................",
              "EEEEEEEEEEEEEEEEEEEEEEEEEEEEEE#...#EEEEEEEEEEEEEEEEEEEEEEEEEEEEEE",
              "66666666666666666666666666666#.....#66666666666666666666666666666",
              "666666666666666666666#......##.....##......#666666666666666666666",
              "....................##......#7#...#7#......##....................",
              "....................#6###6#.#.##.##.#.#6###6#....................",
              ".........................##.#EE...EE#.##.........................",
              ".........................##...#...#...##.........................",
              ".........................##...#...#...##.........................",
              ".......................####...#...#...####.......................",
              "###########################...#...#...###########################",
              "#########################.....#...#.....#########################",
              "###########.##...########.....#EEE#.....########...##.###########",
              "##########...#...#..##..###...#####...###..##..#...#...##########",
              ".........#...#####........#...#####...#.....#..#####...#.........",
              ".........#...............#7...#####...7#........#......#.........",
              ".........##......#.....#.######...######..............##.........",
              "..........#######..#..........#...#......#....#.#######..........",
              "................##............#...#........#....#................",
              "................#####......#####.#####......#####................",
              "....................########.##...##.########....................",
              "..............................#...#..............................",
              "..............................#...#..............................",
              "............................EE#...#EE............................",
              "............................#.......#............................",
              "EEEEEEEEEEEEEEEEEEEEEEEEEEEE#.......#EEEEEEEEEEEEEEEEEEEEEEEEEEEE",
              "7777777777777777777777777777777###7777777777777777777777777777777",
              "77777777777777777777777777777777777777777777777777777777777777777",
              ".................................................................",
              "77777777777777777777777777777777777777777777777777777777777777777",
              "77777777777777777777777777777777777777777777777777777777777777777"]

    # The terrain tags as the game's GameData::TerrainTag holds them, down to what the mod reads.
    module GameData
      class TerrainTag
        NAMES = { 0 => :None, 7 => :Water, 8 => :Waterfall, 9 => :WaterfallCrest, 12 => :Ice, 30 => :SouthConveyor, 35 => :PushingWaterNorth, 36 => :PushingWaterSouth, 37 => :PushingWaterEast,
                  38 => :PushingWaterWest }
        attr_reader :id, :id_number
        def initialize(n); @id_number = NAMES[n] ? n : 0; @id = NAMES[@id_number]; end
        def can_surf; ![0, 12, 30].include?(@id_number); end
        def ignore_passability; false; end
        def bridge; false; end
        def ice; @id_number == 12; end
        def self.get(id); try_get(NAMES.key(id) || id.to_i); end
        def self.try_get(n); (@all ||= {})[n.to_i] ||= new(n.to_i); end
      end
    end

    # A map drawn side by side whose letters u, d, l and r are water that pushes that way, V and W a waterfall's crest and
    # fall and c the conveyor south, with the wind that blows on its tiles, with the tiles the events shut
    # and those they grow a way up on.
    class DrawnMap < SideWorld
      CURRENTS = { "u" => 384, "d" => 385, "r" => 386, "l" => 387 }
      class Tiles < TileWorld::Data
        DRAWN = CURRENTS.merge("~" => 7, "W" => 8, "V" => 9, "i" => 12, "c" => 30)
        def [](x, y, layer)
          return @world.wind[[x, y]] || 0 if layer == 1
          layer == 0 ? DRAWN[@world.cell(x, y)] || 0 : 0
        end
      end
      attr_accessor :shut, :grown, :terrain_tags, :wind
      def initialize(rows, id)
        super
        @shut = @grown = lambda { |_x, _y| false }
        @wind = {}
        @terrain_tags = Hash.new(0).update(384 => 35, 385 => 36, 386 => 37, 387 => 38, 7 => 7, 8 => 8, 9 => 9, 12 => 12, 30 => 30,
                                           40 => 40, 41 => 41, 42 => 42, 43 => 43)
      end
      def data; @tiles ||= Tiles.new(self); end
      def sides(x, y)
        return 0 if @shut.call(x, y) || drawn_over?(x, y)
        CURRENTS[cell(x, y)] || @grown.call(x, y) ? 15 : super
      end
      # An event drawn with a tile nobody walks on shuts it, as Game_Map#passable? has it.
      def drawn_over?(x, y); @events.values.any? { |e| e.blocking && e.tile_id > 0 && e.at_coordinate?(x, y) }; end
      def terrain_tag(x, y, *_); GameData::TerrainTag.try_get(@terrain_tags[data[x, y, 0]]); end
    end

    # An event of the game's on a tile; one that stands in the way stops the others.
    class DrawnEvent < TestGameEvent
      attr_reader :original_x, :original_y
      def initialize(opts)
        super
        @original_x, @original_y = @x, @y
      end
      def at_coordinate?(x, y); [x, y] == [@x, @y]; end
      def blocking; @blocking && !through; end
      # Whether the page live now is the first one, or the empty one that follows it.
      def live=(first)
        @list = first ? @active.list : []
        @character_name = first ? @active.graphic.character_name : ""
        @blocking = first
      end
      def moveto(x, y); @x = x; @y = y; end
      def passable?(x, y, d, _strict = nil)
        dx, dy = PokeAccess::DIR_DELTA[d]
        nx, ny = x + dx, y + dy
        m = $game_map
        return false unless m.valid?(nx, ny) && m.passable?(x, y, d) && m.passable?(nx, ny, 10 - d)
        return false if $game_player.x == nx && $game_player.y == ny
        m.events.values.none? { |e| e != self && e.blocking && e.at_coordinate?(nx, ny) }
      end
    end

    # The bag with the Surfboard and the Climbing Gear.
    class GearBag
      def pbHasItem?(item); [:SURFBOARD, :CLIMBINGGEAR].include?(item); end
      def pbQuantity(item); pbHasItem?(item) ? 1 : 0; end
    end
  RUBY

  PLAY = <<-'RUBY'
    PokeAccess.define_singleton_method(:clock) { 100.0 }
    STEP = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }

    def here; [$game_player.x, $game_player.y]; end
    def place(at); $game_player.x, $game_player.y = at; end
    def on?(id, letter = "A"); $game_self_switches[[$game_map.map_id, id, letter]] ? true : false; end
    def turn(id, on = true, letter = "A"); $game_self_switches[[$game_map.map_id, id, letter]] = on; end

    def fresh
      PokeAccess::Caches.reset_all
      PokeAccess::Pathfinder.invalidate_cache(true)
      PokeAccess::World::Epoch.touch(:tiles)
      World.next_frame
    end

    # Puts the player on a map drawn as rows, with nothing on it.
    def enter(map, rows, at)
      $game_map = DrawnMap.new(rows, map)
      $game_player = TileWorldPlayer.new(*at)
      $PokemonBag = GearBag.new
      $PokemonGlobal = Struct.new(:dragonFlamesCount, :visitedMaps, :timeModifiedEvents, :bridge, :surfing)
                             .new(0, {}, [], 0, true)
      $game_self_switches = {}
      PokeAccess::Config.puzzle_assist = true
      PokeAccess::World::Epoch.touch(:map)
      PokeAccess::World::Mechanics.forget
    end

    def put(id, x, y, name, opts = {})
      told = [101, ["..."]]
      told = [355, [opts[:script]]] if opts[:script]
      told = [201, [0].concat(opts[:transfer]).concat([2, 0])] if opts[:transfer]
      page = TestPage.new(:trigger => opts[:trigger] || 0, :sprite => opts[:sprite] || "",
                          :list => [TestCmd.new(*told), TestCmd.new(0, [])])
      pages = [page].concat(opts[:pages] || [])
      tiles = opts[:tiles] || []
      pages.zip(tiles) { |pg, tile| pg.graphic.define_singleton_method(:tile_id) { tile.to_i } }
      ev = DrawnEvent.new(:id => id, :x => x, :y => y, :name => name, :pages => pages, :tile_id => tiles[0].to_i)
      ev.blocking = opts[:blocking] ? true : false
      $game_map.events[id] = ev
    end

    # What the puzzles category leads to: the boulder's goal, else the first right way the mod has a route to.
    def leading
      fresh
      PokeAccess::Puzzles.tick
      list = PokeAccess::Puzzles.category_targets
      goal = list.find { |tg| (tg.key rescue nil) == :puzzle_goal }
      goal || list.find { |tg| tg.name == PokeAccess::I18n.t(:puzzle_right_way) }
    end

    # Walks the mod's route to a target, doing what stops it, until it is there, moved elsewhere or shut out; what came
    # of it.
    def go(target, world)
      60.times do
        fresh
        plan = PokeAccess::Locator.route_plan(target)
        return plan ? plan.kind : :none unless plan && [:walk, :assisted].include?(plan.kind)
        plan.route.each { |d| r = world.press(d); return r if [:away, :blocked].include?(r) }
        return :there if plan.kind == :walk
        gate = plan.gate
        push = STEP.key([gate[:x] - here[0], gate[:y] - here[1]])
        done = gate[:kind] == :pull ? world.pull(gate[:face], gate[:tap]) : world.press(push)
        return done if [:away, :blocked].include?(done)
      end
      :long
    end

    # The Crumbling Canyon by the game's rules (TimeTravel.rb, pbPushThisEvent, pbPullTowardsPlayer): boulders pushed by
    # walking into them, pulled with the action button, gone into the holes; the teleporters take the player and what
    # stands on them to the other time; back in the present, a boulder follows its twin of the past.
    class Canyon
      SCRIPT = "pbPushThisEvent(true)"
      attr_reader :log

      # param teleporters id => [x, y, the pair's id]; rocks id => [x, y, the present's twin]; holes id => [x, y];
      #   gates opener => [x, y, facing]; doors id => [x, y]
      def initialize(split, parts)
        @split = split
        @parts = { :teleporters => {}, :rocks => {}, :holes => {}, :gates => {}, :doors => {} }.update(parts)
        @filled = {}
        @moved = []
        @log = []
        @parts[:teleporters].each do |id, (x, y, to)|
          put(id, x, y, "timeteleporter", :trigger => 1, :script => "timeTravelToEvent(#{to})")
        end
        @parts[:rocks].each do |id, (x, y, _twin)|
          put(id, x, y, "pushboulder", :trigger => 1, :sprite => "Object_Strength", :script => SCRIPT, :blocking => true)
        end
        @parts[:holes].each do |id, (x, y)|
          put(id, x, y, "boulderhole", :trigger => 2, :sprite => "Object_BoulderHole", :blocking => true)
        end
        @parts[:gates].each { |id, (x, y, _d)| put(id, x, y, "EV#{id}") }
        @parts[:doors].each { |id, (x, y)| put(id, x, y, "", :trigger => 1) }
        $game_map.shut = lambda { |x, y| @parts[:gates].any? { |id, g| gate_shuts?(id, x - g[0], y - g[1]) } }
      end

      # A gate shut stands on its opener's tile; open, its two leaves stand past it, above and below.
      def gate_shuts?(id, dx, dy); on?(id) ? dx == 1 && dy.abs == 1 : dx == 0 && dy == 0; end

      def rock(id); $game_map.events[id]; end
      def past?; here[0] >= @split; end

      # Puts a boulder in or out of the way as its self switch says, and each hole.
      def settle
        @parts[:rocks].each_key { |id| rock(id).live = !on?(id) }
        @parts[:holes].each_key { |id| rock(id).blocking = !on?(id) }
      end

      def press(d)
        dx, dy = STEP[d]
        x, y = here
        n = [x + dx, y + dy]
        id = @parts[:rocks].keys.find { |i| rock(i).blocking && [rock(i).x, rock(i).y] == n }
        return push(id, d) if id
        return :blocked unless $game_player.passable?(x, y, d) || @parts[:doors].values.include?(n)
        place(n)
        arrive
      end

      def push(id, d)
        ev = rock(id)
        dx, dy = STEP[d]
        to = [ev.x + dx, ev.y + dy]
        hole = @parts[:holes].keys.find { |i| !on?(i) && @parts[:holes][i] == to }
        if hole
          turn(id)
          turn(hole)
          @filled[id] = hole
        else
          return :blocked unless ev.passable?(ev.x, ev.y, d)
        end
        ev.moveto(*to)
        moved(id)
      end

      # The action button facing a boulder: the player steps back and it follows. Facing it with the way held would push
      # it wherever the way beyond is open, so the route has to ask for the short press there and nowhere else.
      def pull(d, tap)
        dx, dy = STEP[d]
        x, y = here
        ev = $game_map.events.values.find { |e| e.blocking && [e.x, e.y] == [x + dx, y + dy] }
        raise "the short press is asked for where it is needed" unless ev.passable?(ev.x, ev.y, d) == (tap ? true : false)
        return :blocked unless $game_player.passable?(x, y, 10 - d)
        place([x - dx, y - dy])
        ev.moveto(x, y) if ev.passable?(ev.x, ev.y, 10 - d)
        moved(ev.id)
        arrive
      end

      def moved(id)
        @moved.push(id) if @parts[:rocks][id][2]
        $PokemonGlobal.timeModifiedEvents = @moved
        settle
        fresh
        :moved
      end

      def arrive
        id = @parts[:teleporters].keys.find { |i| @parts[:teleporters][i][0, 2] == here }
        if id
          travel(@parts[:teleporters][id][2])
          return :away
        end
        @parts[:doors].values.include?(here) ? :away : :moved
      end

      # Off the teleporter underfoot and onto it again, as the hint asks there.
      def step_again
        told = PokeAccess::Info.map_text
        raise "the hint tells to step off and back: #{told}" unless told.include?(PokeAccess::I18n.t(:tec_canyon_step_hint))
        d = [2, 4, 6, 8].find { |way| press(way) == :moved }
        press(10 - d)
      end

      def travel(to)
        from_past = past?
        @parts[:teleporters].each_value do |x, y, pair|
          next unless (x >= @split) == from_past
          @parts[:rocks].each_key do |id|
            next unless [rock(id).x, rock(id).y] == [x, y] && !on?(id)
            turn(id, from_past, "D") if @parts[:rocks][id][2]
            rock(id).moveto(*@parts[:teleporters][pair][0, 2])
          end
        end
        place(@parts[:teleporters][to][0, 2])
        present if from_past
        settle
      end

      # Back in the present, each boulder whose twin of the past was moved on this trip stands as far from its place.
      def present
        @parts[:rocks].each do |id, (_x, _y, twin)|
          next unless twin && @parts[:rocks][twin] && @moved.include?(id) && !on?(id, "D") && !on?(twin, "D")
          turn(@filled[twin], false) if @filled[twin]
          turn(twin, on?(id))
          rock(twin).moveto(rock(twin).original_x + rock(id).x - rock(id).original_x,
                            rock(twin).original_y + rock(id).y - rock(id).original_y)
        end
        @moved = []
        $PokemonGlobal.timeModifiedEvents = @moved
        @filled = {}
      end

      # Follows what the puzzles list until nothing is left or a door is taken: each goal reached.
      def follow
        40.times do
          settle
          target = leading
          return @log unless target
          at = [target.x, target.y]
          got = at == here ? step_again : go(target, self)
          @log.push(at)
          return @log.push(got) if [:none, :cut, :blocked, :long].include?(got)
          return @log if @parts[:doors].values.include?(at)
          opener = @parts[:gates].keys.find { |id| @parts[:gates][id][0, 2] == at && !on?(id) }
          next unless opener
          d = @parts[:gates][opener][2]
          return @log.push(:wrong_side) unless [here[0] + STEP[d][0], here[1] + STEP[d][1]] == at
          turn(opener)
        end
        @log.push(:long)
      end
    end

    def b2c(at)
      enter(373, MAP373, at)
      Canyon.new(47, :teleporters => { 16 => [17, 11, 17], 17 => [64, 11, 16], 21 => [38, 15, 24], 24 => [85, 15, 21],
                                       23 => [39, 23, 25], 25 => [86, 23, 23] },
                     :rocks => { 6 => [17, 16], 19 => [64, 16, 6] },
                     :holes => { 3 => [20, 14], 4 => [26, 10], 5 => [32, 16] },
                     :gates => { 8 => [20, 11, 4], 11 => [26, 14, 4], 14 => [32, 13, 4] },
                     :doors => { 1 => [40, 26], 2 => [12, 19] })
    end

    def b2a(at)
      enter(371, MAP371, at)
      Canyon.new(32, :teleporters => { 1 => [9, 21, 9], 9 => [41, 20, 1] }, :rocks => { 3 => [24, 22], 2 => [56, 21, 3] },
                     :holes => { 5 => [15, 20] }, :doors => { 10 => [11, 16] })
    end

    def b3(at)
      enter(370, MAP370, at)
      Canyon.new(32, :teleporters => { 1 => [54, 12, 4], 2 => [54, 16, 3], 3 => [22, 16, 2], 4 => [22, 12, 1] },
                     :rocks => { 5 => [17, 14], 6 => [49, 14, 5] }, :holes => { 7 => [14, 15], 8 => [14, 14] })
    end

    # A chamber of the Oasis System by the game's rules (SlideMovement.rb, switchCurrent): water that pushes carries the
    # player on till it ends, some of it events that a control turns; a doorway takes the player elsewhere on the map.
    class Chamber
      UP, DOWN, RIGHT, LEFT = 384, 385, 386, 387
      WAYS = { UP => 8, DOWN => 2, RIGHT => 6, LEFT => 4 }

      # param currents id => [x, y, its tile, its tile once turned]; controls id => [x, y]; doorways [x, y] => [x, y]
      def initialize(map, rows, at, currents, controls, doorways = {})
        enter(map, rows, at)
        @currents = currents
        @controls = controls
        @doorways = doorways
        currents.each do |id, (x, y, *tiles)|
          turned = TestPage.new(:condition => { :self_switch_valid => true, :self_switch_ch => "A" })
          put(id, x, y, "EV#{id}", :trigger => 1, :tiles => tiles, :pages => [turned])
        end
        controls.each { |id, (x, y)| put(id, x, y, "EV#{id}", :tiles => [8260], :blocking => true) }
        doorways.each { |(x, y), to| put(900 + x, x, y, "", :trigger => 1, :transfer => [map].concat(to)) }
        $game_map.shut = lambda { |x, y| walled?(x, y) }
        settle
      end

      def settle
        @currents.each { |id, c| $game_map.events[id].tile_id = on?(id) ? c[3] : c[2] }
        fresh
      end

      def way
        ev = @currents.find { |_id, c| c[0, 2] == here }
        WAYS[ev ? $game_map.events[ev[0]].tile_id : $game_map.data[here[0], here[1], 0]]
      end

      def press(d)
        60.times do
          return :blocked unless $game_player.passable?(here[0], here[1], d)
          place([here[0] + STEP[d][0], here[1] + STEP[d][1]])
          return place(@doorways[here]) && :away if @doorways[here]
          d = way
          return :moved unless d
          raise "held for good at #{here.inspect}" unless $game_player.passable?(here[0], here[1], d)
        end
        raise "carried round for good from #{here.inspect}"
      end

      def flip(ids); ids.each { |i| turn(i, !on?(i)) }; end

      # Uses what the puzzles list as the right way, one after another, until nothing is left; what was used.
      def follow
        log = []
        60.times do
          target = leading
          return log unless target
          got = go(target, self)
          next if got == :away
          return log.push(got) unless got == :there
          id = @controls.keys.find { |i| @controls[i][0, 2] == [target.x, target.y] }
          raise "not beside #{id} at #{here.inspect}" unless (target.x - here[0]).abs + (target.y - here[1]).abs == 1
          log.push(id)
          use(id)
          settle
        end
        log.push(:long)
      end
    end

    # Wave Lengths: a lever turns its currents and itself, the reset puts the east's back, a box drops its fence.
    class Waves < Chamber
      LEVERS = { 35 => [1, 2, 36], 22 => [27], 12 => [17], 14 => [3], 13 => [4, 5], 16 => [6], 18 => [7, 8], 19 => [9, 10] }
      EAST = [6, 7, 8, 9, 10, 16, 18, 19]
      CURRENTS = { 1 => [19, 20, LEFT, DOWN], 2 => [19, 22, UP, DOWN], 3 => [24, 30, RIGHT, UP], 4 => [24, 36, DOWN, UP],
                   5 => [24, 34, UP, RIGHT], 6 => [42, 17, UP, DOWN], 7 => [42, 15, RIGHT, UP], 8 => [42, 13, DOWN, RIGHT],
                   9 => [42, 11, RIGHT, UP], 10 => [43, 12, LEFT, DOWN], 17 => [26, 22, LEFT, RIGHT],
                   27 => [15, 28, UP, DOWN], 36 => [19, 24, UP, DOWN] }
      CONTROLS = { 35 => [24, 17], 22 => [13, 33], 12 => [30, 17], 14 => [35, 30], 13 => [10, 35], 16 => [52, 16],
                   18 => [51, 13], 19 => [53, 10], 34 => [35, 11], 21 => [27, 13], 15 => [42, 31], 28 => [32, 37],
                   29 => [44, 29] }
      def initialize(at); super(407, MAP407, at, CURRENTS, CONTROLS); end

      def walled?(x, y); (y == 14 && x.between?(29, 31) && !on?(25)) || (y == 32 && x.between?(44, 46) && !on?(26)); end

      def use(id)
        return EAST.each { |i| turn(i, false) } if id == 34
        LEVERS[id] ? flip([id].concat(LEVERS[id])) : turn(id == 21 ? 25 : 26)
      end
    end

    # The Integration Chamber: the wave box says what the wave device turns, the tile puzzles open their ways, and each
    # box is left in the position the assist gives, the maze box in the one that drops the second fence.
    class Integration < Chamber
      CONTROLS = { 1 => [30, 60], 2 => [32, 60], 51 => [24, 41], 50 => [26, 45], 77 => [31, 43], 70 => [48, 45],
                   69 => [22, 11], 68 => [24, 15] }
      DOORWAYS = { [29, 19] => [18, 58], [18, 57] => [29, 18], [12, 40] => [54, 45], [54, 44] => [12, 39],
                   [50, 52] => [19, 9], [19, 10] => [50, 53] }
      # What stands in the way: [x0, x1, y0, y1, the self switch, whether it stands while that is on].
      WALLS = [[17, 21, 40, 44, 51], [26, 28, 52, 54, 50], [19, 20, 14, 15, 68], [10, 12, 18, 20, 41], [28, 30, 16, 16, 48],
               [29, 31, 46, 46, 49], [29, 30, 47, 48, 78], [45, 47, 46, 46, 79], [49, 51, 46, 46, 104],
               [45, 47, 51, 51, 82, true], [51, 53, 49, 49, 84, true]]

      def initialize(at)
        super(382, MAP382, at, { 3 => [22, 63, DOWN, UP], 4 => [22, 61, DOWN, UP] }, CONTROLS, DOORWAYS)
      end

      def walled?(x, y)
        WALLS.any? { |x0, x1, y0, y1, id, up| x.between?(x0, x1) && y.between?(y0, y1) && on?(id) == (up ? true : false) }
      end

      def use(id)
        case id
        when 1 then %w[A B C].each_with_index { |l, i| turn(2, PokeAccess::TecOasis.ic_wave_goal == i + 1, l) }
        when 2 then flip(on?(2) ? [4] : (on?(2, "B") ? [] : (on?(2, "C") ? [3] : [3, 4])))
        when 70 then [82, 84, 104].each { |i| turn(i) }
        when 69 then turn(68, true, "B") || turn(48)
        else turn(id)
        end
      end
    end

    # The Mirror Crevasse: a reservoir makes its crystals grow where the player then climbs, and each side door leads
    # through a maze of its own that comes out on the other side.
    class Crevasse < Chamber
      RESERVOIRS = { 17 => [32, 27, 7, 12], 18 => [35, 25, 13, 16], 21 => [29, 25, 4, 5] }
      CLIMBS = { 7 => [30, 29], 12 => [34, 29], 13 => [36, 27], 16 => [30, 22], 4 => [28, 27], 5 => [34, 22] }
      DOORS = { 14 => [53, 23, 41, 15], 11 => [11, 23, 23, 15] }
      def initialize(at)
        super(380, MAP380, at, {}, RESERVOIRS.merge(DOORS))
        $game_map.grown = lambda { |x, y| grown?(x, y) }
      end

      def walled?(_x, _y); false; end
      def grown?(x, y); CLIMBS.any? { |id, xy| xy == [x, y] && on?(id) }; end

      def use(id)
        return place(DOORS[id][2, 2]) if DOORS[id]
        ([id] + RESERVOIRS[id][2, 2]).each { |i| turn(i) }
      end
    end

    probe(:crevasse) do
      [[32, 36], [53, 24], [11, 24]].map do |at|
        c = Crevasse.new(at)
        c.use(17) unless at == [32, 36]
        c.settle
        c.follow
      end
    end
    probe(:waves) { [[12, 19], [17, 15]].map { |at| Waves.new(at).follow } }
    probe(:waves_turned) do
      [[14, 16, 18], [12, 13, 19, 22], [16, 18, 19, 35]].map do |levers|
        w = Waves.new([12, 19])
        levers.each { |id| w.use(id) }
        w.settle
        w.follow
      end
    end
    probe(:integration) do
      [[], [3], [3, 4], [4]].map do |turned|
        c = Integration.new([34, 18])
        c.flip(turned)
        c.settle
        c.follow
      end
    end
    probe(:integration_device) do
      c = Integration.new([31, 60])
      c.settle
      c.follow
    end
    # Where a step onto each tile of a strip ends, facing down, the wind blowing on the tiles given.
    def strip(map, rows, at, wind = {})
      enter(map, rows, at)
      $game_map.wind = wind
      fresh
      mode = PokeAccess::Pathfinder.replay_mode
      step = PokeAccess::Routes::Moves.step(at[0], at[1], 0, [0, 1, 2], mode)
      step && [step.x, step.y]
    end

    probe(:wind) do
      rows = ["###", "#.#", "#i#", "#i#", "#.#", "###"]
      side = ["####", "#..#", "#i.#", "#i.#", "#..#", "####"]
      [strip(404, rows, [1, 1]), strip(404, rows, [1, 1], [1, 2] => 40), strip(404, side, [1, 1], [1, 3] => 42),
       strip(381, rows, [1, 1], [1, 2] => 40)]
    end
    probe(:falls) do
      rows = ["###", "#~#", "#V#", "#W#", "#W#", "#~#", "#~#", "###"]
      ends = strip(131, rows, [1, 1])
      falls = [ends, PokeAccess::TecCurrents.descend(1, 2, 4), PokeAccess::TecCurrents.descend(1, 4, 8)]
      falls.push(strip(217, ["###", "#.#", "#c#", "#c#", "#.#", "###"], [1, 1]), PokeAccess::TecCurrents.descend(1, 3, 4))
    end
    probe(:unassisted) do
      [lambda { b2c([12, 18]) }, lambda { b2c([64, 11]) }, lambda { Waves.new([12, 19]) },
       lambda { Integration.new([34, 18]) }, lambda { Crevasse.new([32, 36]) }].map do |stage|
        stage.call
        PokeAccess::Config.puzzle_assist = false
        [leading, PokeAccess::Info.map_text.to_s =~ /Siguiente/]
      end
    end
    probe(:b2a) { b2a([26, 13]).follow }
    probe(:b2c) { c = b2c([12, 18]); [c.follow, here] }
    probe(:b2c_back) do
      c = b2c([12, 18])
      go(leading, c)
      c.travel(17)
      c.rock(19).moveto(64, 15)
      c.moved(19)
      c.travel(16)
      [on?(3), [c.rock(6).x, c.rock(6).y], c.follow.last, here]
    end
    probe(:b2c_stuck) do
      c = b2c([17, 13])
      c.rock(6).moveto(18, 17)
      c.settle
      fresh
      told = PokeAccess::Info.map_text
      to_past = PokeAccess::I18n.t(:tec_canyon_to_past)
      pad = PokeAccess::Puzzles.category_targets.find { |tg| tg.name == to_past && tg.x == 17 }
      [told, go(pad, c), here, c.follow.last]
    end
    probe(:b3) { b3([26, 15]).follow }
    probe(:b3_back) do
      c = b3([26, 15])
      turn(7)
      turn(5)
      c.settle
      c.travel(1)
      go(leading, c)
      c.travel(4)
      c.rock(6).moveto(49, 14)
      turn(6, true, "D")
      fresh
      [on?(6, "D"), c.follow]
    end
  RUBY

  profile "tectonic", WORLD, PLAY, "gamedata"

  test "the profile loads" do
    assert_equal [], played(:load_errors)
  end

  test "without the puzzle assist nothing leads anywhere" do
    assert_equal [[nil, nil]] * 5, played(:unassisted)
  end

  test "Wave Lengths, followed from either door, drops the exit's fence and then the prison's over its currents" do
    assert_equal [[35, 13, 14, 18, 19, 21, 34, 16, 15], [21, 16, 15]], played(:waves)
  end

  test "Wave Lengths is led to its end too with levers already turned" do
    assert_equal [21, 15], played(:waves_turned).map { |log| log.last(1) + (log & [21]) }.flatten.uniq.sort.reverse
    played(:waves_turned).each { |log| assert_operator log.index(21), :<, log.index(15) }
  end

  test "the Integration Chamber sets the wave box before the device where a current runs the wrong way, and no more" do
    rest = [51, 70, 69, 68]
    assert_equal [[1, 2].concat(rest), [2].concat(rest), rest, rest], played(:integration)
    assert_equal [1, 2].concat(rest), played(:integration_device), "from the device's own room, not shut in"
  end

  test "the Mirror Maze's wind takes a player who slides over its ice; elsewhere it comes and goes and only the ice counts" do
    assert_equal [[1, 4], [1, 1], [2, 3], [1, 4]], played(:wind)
  end

  test "a waterfall lets the player down to its foot from whichever side it is entered, and so does the conveyor south" do
    assert_equal [[1, 5], [1, 5], [1, 5], [1, 4], [1, 4]], played(:falls)
  end

  test "the Mirror Crevasse, from its foot or a side door, goes through its three reservoirs and the mazes between" do
    assert_equal [[17, 14, 18, 11, 21], [14, 18, 11, 21], [14, 18, 11, 21]], played(:crevasse)
  end

  test "B2-A's boulder follows the routes to its hole, pulled where a held press would push it" do
    assert_equal [[15, 20]], played(:b2a)
  end

  test "B2-C, followed from its west door, fills each hole, opens each gate from its far side and leaves by the south" do
    log, at = played(:b2c)
    assert_equal [[20, 14], [20, 11], [17, 11], [66, 14], [64, 11], [26, 10], [26, 14], [17, 11], [76, 11], [64, 11], [32, 16],
                  [32, 13], [38, 15], [86, 23], [40, 26]], log
    assert_equal [40, 25], at
  end

  test "B2-C is led on from a hole left open again by its twin, and from a boulder no push takes there any more" do
    filled, rock, last, _at = played(:b2c_back)
    assert_equal [false, [17, 15], [40, 26]], [filled, rock, last], "the twin moved before the first gate was open"
    told, went, at, last = played(:b2c_stuck)
    assert_includes told, t(:tec_canyon_replace_hint)
    assert_equal [:away, [64, 11], [40, 26]], [went, at, last]
  end

  test "B3 carries the past's boulder over, also again after leaving the map put it back in the past" do
    assert_equal [[14, 15], [22, 12], [54, 16], [54, 12], [14, 14]], played(:b3)
    assert_equal [true, [[22, 12], [54, 16], [54, 12], [14, 14]]], played(:b3_back)
  end
end
