# The SV Summary Screen's Egg Move Learner reads its list's power by the display_damage it paints, whatever figure the
# game's other pages paint (Anil's display_power); the reader is loaded again over the scene stubbed here, as hooks
# bind at load.
class EggMoveLearner_Scene
  def pbStartScene(pokemon, moves)
    @pokemon = pokemon
    @moves = moves
    @sprites = { "commands" => Struct.new(:index).new(0) }
  end

  def pbDrawMoveList; end
  def pbChooseMove; end
end
egg_learner = File.join(Harness::ROOT, "plugins", "sv_summary_screen.rb")
eval(Harness.source(egg_learner), TOPLEVEL_BINDING, egg_learner)

class SvEggLearnerGdTest < PokeAccessTest
  def setup
    super
    @painted = PokeAccess::SummaryGameData.instance_variable_get(:@painted_power)
    PokeAccess::SummaryGameData.painted_power(:display_power)
    GameData::Move.send(:define_method, :display_power) { |_pk, _mv = nil| 102 }
    GameData::Move.send(:define_method, :display_damage) { |_pk, _mv = nil| 60 }
  end

  def teardown
    GameData::Move.send(:remove_method, :display_power)
    GameData::Move.send(:remove_method, :display_damage)
    PokeAccess::SummaryGameData.painted_power(@painted)
    super
  end

  test "its list says the display_damage it paints where the game's pages paint display_power" do
    scene = EggMoveLearner_Scene.new
    scene.pbStartScene(Poke.build(:name => "Chispa"), [:TACKLE])
    scene.pbDrawMoveList
    power = PokeAccess::I18n.t(:mv_power, :p => "60")
    assert SpeakCapture.lines.any? { |l| l.include?(power) }, SpeakCapture.lines.inspect
  end

  test "its focused move is said once as it opens, and again, queued and without its Pokemon, back from a declined question" do
    scene = EggMoveLearner_Scene.new
    scene.pbStartScene(Poke.build(:name => "Chispa"), [:TACKLE])
    scene.pbDrawMoveList
    opened = SpeakCapture.log.dup
    scene.pbChooseMove
    assert_equal opened, SpeakCapture.log
    scene.pbChooseMove
    again = opened[0][0].sub("Species1. ", "")
    assert_equal [1, [again, false]], [SpeakCapture.log.length - opened.length, SpeakCapture.log.last]
  end
end
