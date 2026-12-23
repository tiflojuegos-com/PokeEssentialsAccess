# Revival's scenes staged on the same map (games/revival/scenes.rb), its palace's second fountains and the words its
# battle buttons paint, with the profile loaded whole in a process of its own.
class RevivalScenesGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The battle's command buttons as the game and the Deluxe Battle Kit number their rows of the picture, by mode.
    class RevivalCommandMenu
      MODES = [[0, 2, 1, 3], [0, 2, 1, 9], [0, 2, 1, 4], [5, 7, 6, 3], [0, 8, 1, 3], [0, 2, 1, 10], [0, 11, 1, 3]]
      attr_reader :mode, :index
      def initialize(mode, index); @mode = mode; @index = index; end
    end

    # An unseen event on map, started by trigger, whose page runs these commands, given as [code, parameters].
    def unseen(map, id, trigger, *cmds)
      $game_map.map_id = map
      list = cmds.map { |code, params| TestCmd.new(code, params) }.push(TestCmd.new(0, []))
      page = TestPage.new(:trigger => trigger, :sprite => "", :list => list)
      ev = TestGameEvent.new(:id => id, :x => 4, :y => 3, :name => "size(4,1)", :pages => [page], :active_page => page)
      $game_map.events.clear
      $game_map.events[id] = ev
      World.next_frame
      ev
    end

    # The lists, of the ways out and the scenes, an event is in, the scenes asked for or not.
    def listed(ev, scenes)
      PokeAccess::Config.scene_triggers = scenes
      World.next_frame
      [:exits, :scenes].select { |cat| PokeAccess::Locator.in_category?(ev, cat) }
    end

    def scene_on; [121, [119, 119, 0]]; end
    def moved_to(map); [201, [0, map, 7, 7, 0, 0]]; end
    def line; [101, ["Gregor: ¿Quién va?"]]; end
    def button(mode, index); PokeAccess::BattleScene.command_label(RevivalCommandMenu.new(mode, index)); end
  RUBY

  PLAY = <<-'RUBY'
    probe(:detail_types) do
      pk = TestPoke.build(:name => "Tester")
      def pk.types; [:FIRE]; end
      [PokeAccess::Data.pokemon_types(pk).length, PokeAccess::Summary.detail_types(pk)]
    end
    probe(:staged) { [false, true].map { |on| listed(unseen(234, 98, 1, scene_on, moved_to(234), line), on) } }
    probe(:warp) { listed(unseen(234, 98, 1, moved_to(234)), true) }
    probe(:switched_off) { listed(unseen(234, 98, 1, [121, [119, 119, 1]], moved_to(234), line), false) }
    probe(:switched_after) { listed(unseen(234, 98, 1, moved_to(234), scene_on, line), false) }
    probe(:going_on) do
      [[107, 12, 60], [126, 42, 125], [127, 10, 125]].map do |map, id, beyond|
        ev = unseen(map, id, 1, scene_on, moved_to(map), line, moved_to(beyond))
        said = PokeAccess::Locator.target_name(ev)
        [listed(ev, false), listed(ev, true), said.index(PokeAccess::I18n.t(:loc_passage))]
      end
    end
    probe(:elsewhere) { listed(unseen(234, 98, 1, scene_on, moved_to(60), moved_to(234)), false) }
    probe(:fountain) do
      ask = [[101, ["¿Mirar en el reflejo?"]], [102, [["Sí", "No"], 2]], moved_to(155)]
      [4, 1].map do |id|
        ev = unseen(155, id, 0, *ask)
        [listed(ev, false), PokeAccess::Locator.target_name(ev) == PokeAccess::I18n.t(:rv_palace_fountain)]
      end
    end
    probe(:buttons) { [[0, 0], [0, 1], [0, 2], [0, 3], [1, 3], [2, 3], [5, 3], [6, 1]].map { |mode, i| button(mode, i) } }
    probe(:panel_types) { PokeAccess::DBKBattlerInfo.hides_types?(Object.new) }
    probe(:safari) { [button(3, 0), PokeAccess::I18n.t(:bt_cmd_ball)] }
    probe(:english) do
      $PokemonSystem = Struct.new(:language).new(1)
      [button(0, 1), button(2, 3)]
    end
  RUBY

  profile("revival", WORLD, PLAY, "gamedata")

  test "the summary's move cursor says no types of the Pokemon's own, which its page leaves out" do
    assert_equal [1, []], played(:detail_types)
  end

  test "the battler panel, whose copy paints every species' types, hides none" do
    assert_equal false, played(:panel_types)
  end

  test "a scene that moves the player on the map to stage itself is no way out, and is a scene for who asks for them" do
    assert_equal [[], [:scenes]], played(:staged)
  end

  test "a scene across the way on a map draws, which ends on another map, stays a way out called a passage" do
    assert_equal [[[:exits], [:exits], 0]] * 3, played(:going_on)
  end

  test "a move on the map with the scene switch not on before it, or straight to another map, stays a way out" do
    assert_equal [[:exits]] * 4, [:warp, :switched_off, :switched_after, :elsewhere].map { |name| played(name) }
  end

  test "the palace's fountain whose scene moves the player is told as the fountain and is no way out" do
    assert_equal [[], true], played(:fountain)[0]
    assert_equal [[:exits], false], played(:fountain)[1]
  end

  test "a battle button is said by the word its picture paints, the bag's among them, in the game's language" do
    assert_equal %w[Luchar Bolsa Pokémon Huir Cancelar Llamar Animar Lanzar], played(:buttons)
    assert_equal %w[Bag Call], played(:english)
  end

  test "a button whose row the picture leaves unfinished keeps the core's word" do
    said, ball = played(:safari)
    assert_equal ball, said
  end
end
