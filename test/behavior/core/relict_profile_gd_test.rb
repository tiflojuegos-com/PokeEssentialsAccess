# The Relict profile loaded whole, over doubles with the shape of its scripts: every hook binds, the radial pause menu
# speaks its buttons, the battle's bag goes by the word its button draws, the tip cards name their keys as the player
# has them and leave the summary's page to be said again, and the load screen keeps its picture on the info key and says
# each stroke of the mouse. In a process of its own, since its overrides would reach every other test here.
class RelictProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The radial pause menu: update_button redraws the ring on every move.
    class PokemonPauseMenu_Scene
      def initialize(moves); @moves = moves; @index = 0; end
      def pbStartScene; update_button; end
      def update_button; :drawn; end

      def pickCommand
        @moves.each do |i|
          Input.update
          @index = i
          update_button
        end
        pbEndScene
      end

      def pbEndScene; :closed; end
    end

    class PickDifficulty
      def update; end
      def confirm_selection; end
      def run; end
    end

    class ArcyContest
      def updateHearts; end
      def pick_question; end
      def addTips; end
      def dispose; end
    end

    class NextFloor; def setup; end; end
    class GivePlateMessage; def setup(_plate); end; end
    class ElvesIntro; def setup; end; end
    class ArcyBye; def dialogue; end; end
    class Spriteset_Map; def changeBackgroundArceus; end; end
    def gameoverPic; end

    # The summary, which shows its tip card over the first page the first time it opens.
    class PokemonSummary_Scene
      attr_reader :drawn
      def initialize; @drawn = []; @page = 1; end
      def drawPage(page); @drawn.push(page); end

      def pbStartScene
        drawPage(@page)
        $tips_seen.push(:POKEMONTIP0) unless pbSeenTipCard?(:POKEMONTIP0)
        :started
      end
    end

    $tips_seen = []
    def pbSeenTipCard?(tip); $tips_seen.include?(tip); end

    # The load screen, whose frames stroke the figure beside the panels while the mouse holds it (@held, the sprites a
    # stroke shows, up until the mouse leaves), those of its fade out among them.
    class PokemonLoad_Scene
      Spot = Struct.new(:visible)
      attr_writer :held

      def initialize; @sprites = { "arcy_spot" => Spot.new(false), "arcy_spot_alt" => Spot.new(false) }; end
      def pbStartScene(*_args); end
      def pbUpdate; arcyAmie; end

      def arcyAmie
        @sprites.each_value { |spot| spot.visible = false } if @held.nil?
        @sprites[@held].visible = true if @held
      end

      def pbEndScene; pbUpdate; end
    end

    class ShowStarterPokemon
      def initialize(_pokemon); end
      def main_loop; end
    end

    class PokemonEntryScene; def pbStartScene_Dynamic(*_args); end; end

    # Deluxe Battle Kit's scene with the plates Relict adds to its prompts, and its command menu.
    class Battle::Scene
      class CommandMenu; def index; 0; end; def mode; 0; end; end
      def pbRefreshUIPrompt(_idx = nil, _window = nil); end
      def pbActivateArcyPlates; end
      def rewriteArcyPlates(_plates, _index); end
      def pbFightMenu_Extra(_battler, _action, _menu); end
    end

    def rewriteDungeonLayoutAll; end
    def refreshEventsDungeonLayout; end
    def getLevelCap; 15; end
  RUBY

  PLAY = <<-'RUBY'
    probe(:profile_name) { PokeAccess::Game.profile_name }
    probe(:own_functions) { PokeAccess::Hooks.fn_absent & %w[rewriteDungeonLayoutAll refreshEventsDungeonLayout] }

    probe(:menu) do
      scene = PokemonPauseMenu_Scene.new([1, 2, 5])
      scene.pbStartScene
      said { scene.pickCommand }.last(3)
    end

    probe(:tip_keys) do
      PokeAccess::Config.rebinds = { :l => 0x45, :c => 0x46 }
      begin
        ["Presiona la tecla Q para cambiar el tamaño del mapa.", "Presiona el botón USAR para ver información extra.",
         "Press the USE button to view extra info.", "Las teclas Q o ALT aceleran el juego.",
         "Ataque Especial: 65"].map { |tip| PokeAccess::KeyHints.localize(tip, nil, true) }
      ensure
        PokeAccess::Config.rebinds = {}
      end
    end

    probe(:commands) do
      menu = Battle::Scene::CommandMenu.new
      (0..3).map do |i|
        menu.define_singleton_method(:index) { i }
        PokeAccess::BattleScene.command_label(menu)
      end
    end

    probe(:summary_pages) do
      (0..1).map do
        scene = PokemonSummary_Scene.new
        [scene.pbStartScene, scene.drawn]
      end
    end

    probe(:strokes) do
      scene = PokemonLoad_Scene.new
      [nil, "arcy_spot", "arcy_spot", "arcy_spot_alt", nil, "arcy_spot"].map do |held|
        scene.held = held
        said { scene.pbUpdate }
      end
    end

    probe(:load_info) do
      scene = PokemonLoad_Scene.new
      scene.pbStartScene(["Continue", "New Game"], true, nil, nil, 0)
      scene.pbUpdate
      open = PokeAccess::Info.info_text
      PokeAccess::Info.clear_text
      scene.pbUpdate
      again = PokeAccess::Info.info_text
      scene.pbEndScene
      [open, again, PokeAccess::Info.info_text]
    end
  RUBY

  profile "relict", WORLD, PLAY, "gamedata"

  test "the profile loads with nothing to note, every hook of its bound" do
    assert_equal "relict", played(:profile_name)
    assert_equal [[], [], []], [played(:load_errors), played(:missing_hooks), played(:own_functions)]
  end

  test "the radial menu says each button the cursor moves to, cutting in" do
    assert_equal [:rel_radial_bag, :rel_radial_encounters, :rel_radial_exit].map { |key| [t(key), true] }, played(:menu)
  end

  test "a tip card names the map's key and the confirm button by the keys the player gave them, and nothing else" do
    assert_equal ["Presiona la tecla E para cambiar el tamaño del mapa.",
                  "Presiona el botón F para ver información extra.", "Press the F button to view extra info.", "Las teclas Q o ALT aceleran el juego.",
                  "Ataque Especial: 65"], played(:tip_keys)
  end

  test "the battle's command menu names the bag by the word its button draws" do
    assert_equal [:bt_cmd_fight, :rel_radial_bag, :bt_cmd_pokemon, :bt_cmd_run].map { |key| t(key) }, played(:commands)
  end

  test "the summary's first page is drawn again as the tip card over it closes, the first time alone" do
    assert_equal [[:started, [1, 1]], [:started, [1]]], played(:summary_pages)
  end

  test "a stroke is said as its sprite comes up, once until the mouse leaves" do
    hair = [[t(:rel_load_hair), true]]
    assert_equal [[], hair, [], [[t(:rel_load_shoulder), true]], [], hair], played(:strokes)
  end

  test "the load screen keeps its picture on the info key, back from its options too, until it closes" do
    assert_equal [t(:rel_load_scene), t(:rel_load_scene), nil], played(:load_info)
  end
end
