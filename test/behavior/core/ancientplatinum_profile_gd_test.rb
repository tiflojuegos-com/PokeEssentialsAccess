# The Pokemon Ancient Platinum profile loaded whole, over doubles with the shape of its scripts: its keys and Surf, the
# Rock Climb of its HM Catalogue, the events its editor misnames, the IVs page of its summary, the moves page of its
# Pokedex entry, its edited New DexNav and badge case, and the DiegoWT's Starter Selection reader it brings along. In a
# process of its own, since its overrides would reach every other test here and Dark Horizon's and Grueling Gold's
# tests define the same classes.
class AncientplatinumProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The six main stats as GameData::Stat walks them, and a species' form with the moves its data lists by level.
    module GameData
      class Stat
        MAIN = [:HP, :ATTACK, :DEFENSE, :SPECIAL_ATTACK, :SPECIAL_DEFENSE, :SPEED]
        def self.each_main; MAIN.each { |s| yield new(s) }; end
        def id; @i; end
      end

      class Species
        def self.get_species_form(i, _form); new(i); end
        def moves; [[1, :TACKLE], [5, :GROWL], [5, :LEER]]; end
      end
    end

    # The HM Catalogue, whose reader then declares a Surf that asks nothing of who walks along.
    class HM_Catalogue; end

    # The summary's pages by name, the game's own IVs page among them.
    module UI
      class PokemonSummaryVisuals
        PAGE_HANDLERS = { :stats => { :name => proc { "IVs" } }, :skills => { :name => proc { "SKILLS" } } }
      end
    end

    # The starter selection down to what its reader hooks: the text box, pbStartChoosing waiting for a first key,
    # pbAnimation every frame of the choosing loop, pbChoiceBoxes painting the answers, pbConfirm the question's loop
    # (the block ticks the pollers each frame) and pbChooseBall running both.
    class DiegoWTsStarterSelection
      def initialize(pokemon)
        @sprites = { "textbox" => Window_AdvancedTextPokemon.new("<ac>Choose a Pokémon.</ac>") }
        @pokemon = pokemon
        @endscene = 0
        @select = nil
      end

      def pbStartChoosing; :waiting; end
      def pbAnimation; :frame; end
      def pbBallAnimation; nil; end
      def pbCloseScene; nil; end

      def pbChoiceBoxes(switch)
        if switch == 0
          pbDrawTextPositions(nil, [["YES", 442, 202], ["NO", 442, 248]])
          @choicesel = 1
        end
        :boxes
      end

      def pbConfirm
        yield self if block_given?
        @answer
      end

      def pbChooseBall(answer, &frames)
        @sprites["textbox"].text = "<ac>Will you choose Turtwig, <br>the Grass-type Pokémon?</ac>"
        pbChoiceBoxes(0)
        @answer = answer
        pbConfirm(&frames)
        @endscene = 1 if answer == 1
        :chose
      end
    end

    # One of the DexNav's text windows: its text as set, and whether it was disposed.
    class NewDexNavWindow
      attr_accessor :text, :gone
      def initialize(text); @text = text; end
      def disposed?; @gone ? true : false; end
    end

    # The DexNav, down to what its hooks see: main makes the name window and runs one frame for each place in frames
    # (:gone disposes the window and moves the arrow to the last place), keeping what the info key holds after each,
    # then main2 when a search found one, found being [whether the ability is the hidden one, the item it may hold].
    class NewDexNav
      NAMES = { :STARLY => "Starly", :BIDOOF => "Bidoof", :KRICKETOT => "Kricketot" }
      ItemIcon = Struct.new(:item)
      attr_reader :infos

      def initialize(area, species, frames, found = false)
        @encarray = species
        @sprites = { "locwindow" => NewDexNavWindow.new(area) }
        @frames = frames
        @found = found
        @navChoice = 0
        @infos = []
      end

      def main
        return :closed if @encarray.empty?
        @sprites["navMon"] = NewDexNavWindow.new("<c2=FFCADE00>#{NAMES[@encarray[0]]}</c2>")
        PokeAccess::Frame.run_pollers
        @frames.each do |i|
          if i == :gone
            @sprites["navMon"].gone = true
            @navChoice = @encarray.length - 1
          else
            @navChoice = i
            @sprites["navMon"].text = "<c2={FFCADE00}>#{NAMES[@encarray[i]]}</c2>"
          end
          PokeAccess::Frame.run_pollers
          @infos.push(PokeAccess::Info.info_text)
        end
        main2 if @found
        :closed
      end

      def main2
        hidden, item = @found
        ability = hidden ? "<c2=463F0000>Simple</c2>" : "Simple"
        @sprites["search"] = NewDexNavWindow.new("Bidoof\n#{ability}\n-")
        @sprites["item"] = ItemIcon.new(item) if item
      end
    end

    # The game's Badges table, its case's entries hashes, and its badge case down to what its reader hooks and reads.
    module Badges
      DATA = {}
      COLLECTION = {}
      def self.register(badge, hash); DATA[badge] = hash; end
      def self.has?(badge); COLLECTION[badge] == true; end
      def self.type(badge); DATA[badge][:Type]; end
      def self.get_badge_from_data(data, idx = 0); DATA.keys.find { |k| DATA[k][:Name] == data[idx][:Name] }; end
    end
    Badges.register(:COALBADGE, { :Name => "Coal Badge", :Type => :ROCK, :LeaderName => "Roark",
                                  :Location => "Oreburgh City", :Ace => "Cranidos" })
    Badges.register(:FORESTBADGE, { :Name => "Forest Badge", :Type => :GRASS, :LeaderName => "Gardenia",
                                    :Location => "Eterna City", :Ace => "Roserade" })

    class BadgeCase_Scene
      def initialize
        @badges = Badges::DATA.values
        @badgeindex = 0
        @badgepage = false
        @badges_showed = @badges.length
      end

      def pbUpdate; nil; end
      def pbEndScene; nil; end
      def move(i); @badgeindex = i; end

      def turn
        @badgepage = !@badgepage
        drawBadgePage(Badges.get_badge_from_data(@badges, @badgeindex)) if @badgepage
      end

      def drawBadgePage(badge)
        b = Badges::DATA[badge]
        held = Badges.has?(badge)
        rows = [["BADGE INFO", 26, 22], ["Obtained At", 238, 86], ["Main Type", 238, 118], ["Location", 238, 150],
                ["Leader", 238, 182], ["ACE", 78, 304], ["POKEMON", 78, 324], [b[:Name], 26, 68], [b[:Location], 425, 150],
                [held ? b[:LeaderName] : "???", 425, 182], [held ? b[:Ace] : "???", 16, 358]]
        rows.push(["Not Obtained", 425, 86], ["???", 425, 118]) unless held
        pbDrawTextPositions(nil, rows)
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    probe(:profile_name) { PokeAccess::Game.profile_name }
    probe(:plain) { PokeAccess::World::Probe.plain? }
    probe(:keys) do
      [PokeAccess::Config.rebind_labels[:l], PokeAccess::Config.rebind_labels[:r],
       PokeAccess::Remap.extras.find { |row| row[0] == :ap_save }]
    end
    probe(:surf) { PokeAccess::Pathfinder.instance_variable_get(:@surf_company)[0] }
    probe(:surf_follower) do
      pl = $game_player
      answers = [true, false].map do |free|
        pl.define_singleton_method(:can_ride_vehicle_with_follower?) { free }
        PokeAccess::Pathfinder.surf_with_company?
      end
      pl.singleton_class.send(:remove_method, :can_ride_vehicle_with_follower?)
      answers
    end

    # Where a Rock Climb from (5, 10) lands facing each way, over the rock tiles given; the assisted route's step facing
    # up and facing a plain tile; and what the free camera says of a rock tile and of the plain one beside it.
    def ap_climbs(rocks)
      terrain = PokeAccess::World::Terrain
      was = terrain.method(:flag?)
      terrain.define_singleton_method(:flag?) { |x, y, name| name == :rock_climb && rocks.include?([x, y]) }
      moves = PokeAccess::Routes::Moves
      steps = [moves.assisted(5, 10, [0, -1, 8], 0), moves.assisted(5, 10, [1, 0, 6], 0)]
      plain = moves.assisted(3, 10, [0, -1, 8], 0)
      [8, 2, 6, 4].map { |d| PokeAccess::APRockClimb.landing(5, 10, d) } +
        [PokeAccess::APRockClimb.landing(2, 10, 8), PokeAccess::APRockClimb.landing(10, 15, 6),
         PokeAccess::APRockClimb.landing(12, 15, 4), steps.map { |st| [st.x, st.y, st.presses, st.gate] }, plain,
         PokeAccess::Camera.tile_lines(5, 9), PokeAccess::Camera.tile_lines(3, 10)]
    ensure
      terrain.define_singleton_method(:flag?, was)
    end

    probe(:climbs) { ap_climbs([[5, 9], [5, 8], [5, 7], [5, 11], [6, 10], [7, 9], [8, 8], [4, 10], [3, 11], [11, 15]]) }

    # Where a Rock Climb from (x, y) facing d lands over the rock tiles given.
    def ap_landing(rocks, x, y, d)
      terrain = PokeAccess::World::Terrain
      was = terrain.method(:flag?)
      terrain.define_singleton_method(:flag?) { |tx, ty, name| name == :rock_climb && rocks.include?([tx, ty]) }
      PokeAccess::APRockClimb.landing(x, y, d)
    ensure
      terrain.define_singleton_method(:flag?, was)
    end

    probe(:climb_turns) do
      up_right = (4..15).map { |i| [i, 18 - i] }
      up_left = (5..16).map { |i| [i, i - 2] }
      [ap_landing([[6, 10], [7, 11], [8, 12], [8, 10]], 5, 10, 6), ap_landing([[3, 15]] + up_right, 2, 15, 6),
       ap_landing([[17, 15]] + up_left, 18, 15, 4)]
    end

    def ap_named(map, id, editor, sprite)
      ev = Struct.new(:id, :name, :character_name).new(id, editor, sprite)
      ev.instance_variable_set(:@map_id, map)
      PokeAccess::Locator.ruled_name(ev)
    end

    probe(:names) do
      [ap_named(250, 2, "Maylene", "dp_gym_08"), ap_named(248, 27, "Maylene", "dp_gym_06"),
       ap_named(285, 2, "Not volo", "dp_gym_08"), ap_named(244, 2, "Controls", ""), ap_named(244, 4, "Wall middle", "elevatorwall"),
       ap_named(173, 20, "My dude", "dp_man_10"), ap_named(250, 2, "Maylene", ""), ap_named(250, 3, "Maylene", "dp_gym_08")]
    end

    probe(:summary) do
      pk = Poke.build(:iv => { :HP => 31, :ATTACK => 20, :DEFENSE => 5, :SPECIAL_ATTACK => 31, :SPECIAL_DEFENSE => 12,
                               :SPEED => 0 })
      vis = UI::PokemonSummaryVisuals.new([pk])
      [said { vis.go_to_next_page(:stats) }, said { vis.go_to_next_page(:skills) }, PokeAccess::Summary.ability_line(pk)]
    end

    probe(:dex_moves) do
      scene = PokemonPokedexInfo_Scene.new
      [said { scene.drawPage(2) }, said { scene.drawPage(1) }]
    end

    probe(:starter) do
      s = DiegoWTsStarterSelection.new(Poke.build(:name => "Turtwig"))
      opened = said { s.pbStartChoosing }
      moves = said do
        s.instance_variable_set(:@select, 2)
        2.times { s.pbAnimation }
        s.instance_variable_set(:@select, 3)
        s.pbAnimation
      end
      asked = said do
        s.pbChooseBall(nil) do |q|
          PokeAccess::Frame.run_pollers
          q.instance_variable_set(:@choicesel, 2)
          PokeAccess::Frame.run_pollers
        end
      end
      info = PokeAccess::Info
      kept = [info.instance_variable_get(:@kind), (info.instance_variable_get(:@data).name rescue nil)]
      again = said { s.pbAnimation }
      [opened, moves, asked, again, s.pbChoiceBoxes(1), kept]
    end

    # What the DexNav says over the area given with Starly caught and Bidoof seen, at the verbosity given.
    def ap_dexnav_marks(area, species, verbosity)
      pl = PokeAccess::Engine.player
      pl.define_singleton_method(:seen?) { |sp| [:STARLY, :BIDOOF].include?(sp) }
      pl.define_singleton_method(:owned?) { |sp| sp == :STARLY }
      was = PokeAccess::Config.verbosity
      PokeAccess::Config.verbosity = verbosity
      said { NewDexNav.new(area, species, [1, 2]).main }.map { |l| l[0] }
    ensure
      PokeAccess::Config.verbosity = was
      [:seen?, :owned?].each { |m| pl.singleton_class.send(:remove_method, m) }
    end

    probe(:dexnav) do
      area = "<ac><c2=43F022E8>Route 201</c2></ac><al><c2=FFCADE00>Total encounters for area: 3</c2></al>" \
             "<c2=63184210>-----------------------------------------</c2>"
      species = [:STARLY, :BIDOOF, :KRICKETOT]
      nav = NewDexNav.new(area, species, [2, 2, 1], [true, :ORANBERRY])
      browsed = said { nav.main }
      closed_info = PokeAccess::Info.info_text
      nav.instance_variable_set(:@navChoice, 0)
      [browsed, said { PokeAccess::Frame.run_pollers }, said { NewDexNav.new(area, species, [:gone]).main },
       ap_dexnav_marks(area, species, :full), ap_dexnav_marks(area, species, :brief),
       said { NewDexNav.new(area, species, [], [false, nil]).main }.last, nav.infos, closed_info]
    end

    probe(:badge_case) do
      Badges::COLLECTION[:COALBADGE] = true
      scene = BadgeCase_Scene.new
      first = said { scene.pbUpdate }
      scene.move(1)
      second = said { scene.pbUpdate }
      scene.move(0)
      scene.turn
      page = said { scene.pbUpdate }
      again = said { scene.pbUpdate }
      scene.turn
      scene.move(1)
      scene.turn
      missing = said { scene.pbUpdate }
      [first, second, page, again, missing]
    end
  RUBY

  profile "ancientplatinum", WORLD, PLAY, "gamedata"

  test "loads whole and binds what it declares" do
    assert_equal [[], []], [played(:load_errors), played(:missing_hooks)]
    assert_equal "ancientplatinum", played(:profile_name)
    assert played(:plain)
  end

  test "names its L, R and V on the remap screen, the V movable, and surfs alone as its HM Catalogue asks" do
    assert_equal [:ap_btn_l, :ap_btn_r, [:ap_save, :V, :ap_key_v]], played(:keys)
    assert_equal :dependents, played(:surf)
    assert_equal [true, false], played(:surf_follower), "the routes surf only with no follower, as the game's pbSurf, " \
                                                        "not with anyone as the HM Catalogue reader declares"
  end

  test "a Rock Climb lands past the rock up and down, and sideways along its diagonal, upper first; none without one" do
    up, down, right, left, no_rock, stays, hangs, steps, no_step, rock, plain = played(:climbs)
    assert_equal [[5, 6], [5, 12], [9, 7], [2, 12], nil], [up, down, right, left, no_rock]
    assert_equal [[11, 15], nil], [stays, hangs], "with no diagonal the climb right stays on the rock, the left one hangs"
    gate = { :kind => :field, :label => :loc_rock_climb, :move => :ROCKCLIMB }
    assert_equal [[5, 6, 1, gate.merge(:x => 5, :y => 9)], [9, 7, 1, gate.merge(:x => 6, :y => 10)]], steps
    assert_nil no_step
    assert_equal [[t(:loc_rock_climb)], []], [rock, plain]
  end

  test "a sideways climb tries the upper diagonal first at each step, and the one right stops after ten" do
    turned, capped, long_left = played(:climb_turns)
    assert_equal [9, 9], turned, "going down, an upper diagonal turns the climb up"
    assert_equal [13, 5], capped, "right: ten diagonal steps, then it stays on the rock"
    assert_equal [4, 2], long_left, "left: no limit"
  end

  test "the leaders, Volkner and the elevator's parts and workers are named for what they are, by place and sheet" do
    volkner, byron, lighthouse, panel, wall, worker, no_sheet, other = played(:names)
    assert_equal [t(:ap_ev_volkner), t(:ap_ev_byron), t(:ap_ev_volkner), t(:ap_ev_elevator_panel),
                  t(:ap_ev_elevator_wall), t(:ap_ev_worker)], [volkner, byron, lighthouse, panel, wall, worker]
    assert_equal [nil, nil], [no_sheet, other]
  end

  test "the IVs page says each stat's individual value and the ability; a stock page keeps core's body" do
    ivs, skills, ability = played(:summary)
    rows = { "HP" => 31, "ATTACK" => 20, "DEFENSE" => 5, "SPECIAL_ATTACK" => 31, "SPECIAL_DEFENSE" => 12, "SPEED" => 0 }
    list = rows.map { |s, v| t(:ap_sum_iv, :stat => "Stat#{s}", :iv => v) }.join(", ")
    assert_equal [["IVs. #{list}. #{ability}", true]], ivs
    assert_equal 1, skills.length
    assert_match(/\ASKILLS. #{Regexp.escape(t(:sm_stats))}/, skills[0][0])
  end

  test "the Pokedex entry's moves page lists each move with its level; the info page is core's" do
    moves, info = played(:dex_moves)
    list = [[1, "MoveTACKLE"], [5, "MoveGROWL"], [5, "MoveLEER"]].map { |l, m| t(:ap_dex_move, :level => l, :move => m) }
    assert_equal [[t(:ap_dex_moves, :name => "Species25", :list => list.join("; ")), true]], moves
    refute_match(/MoveTACKLE/, info.map { |l| l[0] }.join)
  end

  test "the starter selection says its request, the ball under the cursor, the question and its own Yes and No" do
    opened, moves, asked, again, ret, kept = played(:starter)
    assert_equal [["Choose a Pokémon. #{t(:dh_starter_keys, :key => 'C')}", false]], opened
    assert_equal [["#{t(:dh_starter_ball_middle)}, #{list_place(2, 3)}", false],
                  ["#{t(:dh_starter_ball_right)}, #{list_place(3, 3)}", true]], moves
    assert_equal [["Will you choose Turtwig, the Grass-type Pokémon?", false], ["YES", false], ["NO", true]], asked
    assert_equal 1, again.length
    assert_match(/\A#{Regexp.escape(t(:dh_starter_ball_right))}/, again[0][0])
    assert_equal :boxes, ret
    assert_equal [:pokemon, "Turtwig"], kept, "the info key keeps the starter asked about"
  end

  test "the DexNav says the area, the species under the arrow as it moves, and the panel a search leaves" do
    browsed, after_close, gone = played(:dexnav)
    panel = "Bidoof. #{t(:dexnav_hidden, :ability => 'Simple')}. #{t(:dexnav_item, :item => 'ItemORANBERRY')}"
    assert_equal [["Route 201. Total encounters for area: 3", false], [list_place_entry("Starly", 1), false],
                  [list_place_entry("Kricketot", 3), true], [list_place_entry("Bidoof", 2), true],
                  [panel, false]], browsed
    assert_equal [], after_close
    assert_equal 2, gone.length, "a disposed name window says nothing"
  end

  test "the search panel says a plain ability as painted and no item where the panel shows none" do
    assert_equal ["Bidoof. Simple", false], played(:dexnav)[5]
  end

  test "the info key keeps the species under the arrow while the DexNav is open, and forgets it on closing" do
    infos, closed = played(:dexnav)[6, 2]
    assert_equal [list_place_entry("Kricketot", 3), list_place_entry("Kricketot", 3), list_place_entry("Bidoof", 2)], infos
    assert_nil closed
  end

  test "the DexNav marks a species caught or seen as the Pokedex reading does, and not at brief" do
    full, brief = played(:dexnav)[3, 2]
    marks = ["Starly, #{t(:dex_caught)}", "Bidoof, #{t(:dex_seen)}", "Kricketot"]
    assert_equal marks.each_with_index.map { |m, i| PokeAccess::Verbosity.list_entry(m, i + 1, 3) }, full[1..-1]
    assert_equal "Starly", brief[1], "brief drops the mark and the place"
  end

  test "the badge case names each badge, held or not, with its place, and reads its page with the type" do
    first, second, page, again, missing = played(:badge_case)
    assert_equal [["Coal Badge, #{t(:case_held)}, #{t(:loc_count, :n => 1, :total => 2)}", false]], first
    assert_equal [["Forest Badge, #{t(:case_missing)}, #{t(:loc_count, :n => 2, :total => 2)}", true]], second
    assert_equal [["BADGE INFO. Coal Badge. Obtained At. Main Type TypeROCK. Location Oreburgh City. Leader Roark. " \
                   "ACE POKEMON Cranidos", true]], page
    assert_equal [], again
    assert_equal [["BADGE INFO. Forest Badge. Obtained At Not Obtained. Main Type ??? Location Eterna City. " \
                   "Leader ??? ACE POKEMON ???", true]], missing
  end

  private

  # "name, caught, n of 3" as the DexNav's list says a species the stand-in Pokedex has caught.
  def list_place_entry(name, n)
    PokeAccess::Verbosity.list_entry("#{name}, #{t(:dex_caught)}", n, 3)
  end
end
