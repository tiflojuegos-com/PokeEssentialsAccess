# The modern summary's move details and its move-to-forget scene, which draws the move being learned as a fifth row
# under the four; the cases are in forget_move_cases.rb.
require File.expand_path("forget_move_cases", File.dirname(__FILE__))

class ForgetMoveGdTest < PokeAccessTest
  Move = Struct.new(:id, :name, :pp, :total_pp, :type)
  MOVES = [[:TACKLE, "Placaje", 35, 35, :NORMAL], [:GROWL, "Gruñido", 40, 40, :NORMAL], [:EMBER, "Ascuas", 20, 25, :FIRE],
           [:BITE, "Mordisco", 25, 25, :DARK]].freeze

  ForgetMoveCases.define(self, PokemonSummary_Scene, PokemonSummaryScreen, :THUNDERBOLT, nil)

  test "says the prompt and the moves alone when the data names the move to learn with nothing" do
    blank = Object.new
    def blank.move_name(_id); ""; end
    pk = pika
    Harness.with_provider(blank, 30) do
      PokemonSummaryScreen.new(PokemonSummary_Scene.new).pbStartForgetScreen([pk], 0, :NAMELESS)
      assert_equal [prompt(pk, nil), false], SpeakCapture.log.last
    end
  end

  test "a loop that starts on the move to learn, as its painted cursor does, says that move when it starts again" do
    pk = pika
    scene = scene_with_picks([[1, 1], [4, -1]])
    scene.forget_from = 4
    screen = PokemonSummaryScreen.new(scene)
    screen.hm_slots = [1]
    screen.pbStartForgetScreen([pk], 0, :THUNDERBOLT)
    name = PokeAccess::Data.move_name(:THUNDERBOLT)
    assert_equal [PokeAccess.sentences([prompt(pk, :THUNDERBOLT), name]), false], SpeakCapture.log.last
  end

  test "the key Anil's page paints for the whole sheet ends the prompt as the player has it, while key hints are said" do
    PokeAccess::Config.rebinds = { :a => 0x4B }
    said = vb_levels do
      ask(:THUNDERBOLT) { |scene| scene.forget_hint = "[Z] Ver Datos" }
      SpeakCapture.lines.last
    end
    prompts = vb_levels { prompt(pika, :THUNDERBOLT) }
    assert_equal [prompts[0], "#{prompts[1]}. [K] Ver Datos", "#{prompts[2]}. [K] Ver Datos"], said
  end

  test "the move deleter's page paints no key for the sheet, and none is said" do
    ask(nil) { |scene| scene.forget_hint = "[Z] Ver Datos" }
    assert_equal prompt(pika, nil), SpeakCapture.lines.last
  end

  test "the whole sheet closed over the choice, the move it is on is said again, cutting in, and is the info key's again" do
    { 0 => [0, 0], 1 => [1, 1] }.each do |slot, pick|
      ask(:THUNDERBOLT) do |scene|
        scene.forget_picks = [pick]
        scene.forget_sheet = true
      end
      assert_equal [on_move(slot), true], SpeakCapture.log.last, "slot #{slot}"
      assert_equal PokeAccess::Info.move_info(pika.moves[slot]), PokeAccess::Info.info_text, "slot #{slot}"
    end
  end

  test "the sheet closed over the move being learned says that move" do
    ask(:THUNDERBOLT) do |scene|
      scene.forget_from = 4
      scene.forget_picks = [[4, -1]]
      scene.forget_sheet = true
    end
    assert_equal [PokeAccess::Data.move_name(:THUNDERBOLT), true], SpeakCapture.log.last
  end

  test "the sheet closed over a choice asked again says the move it starts from, wherever the cursor was left painted" do
    ask(:THUNDERBOLT, [1]) do |scene|
      scene.forget_picks = [[1, 1], [0, 0]]
      scene.forget_sheet = true
    end
    assert_equal [on_move(0), true], SpeakCapture.log.last
  end

  test "the sheet opened by itself says no move as it closes, even after a choice of one to forget" do
    ask(:THUNDERBOLT)
    sheet = lambda { PokemonSummaryScreen.new(PokemonSummary_Scene.new).pbStartScreen([pika], 0, 3) }
    SpeakCapture.clear
    sheet.call
    refute SpeakCapture.lines.any? { |line| line.include?(on_move(0)) }, SpeakCapture.lines.inspect
  end

  private

  # Asks pika which move to forget for learn, on a scene the block readies; hm_slots are the moves refused.
  def ask(learn, hm_slots = [])
    SpeakCapture.clear
    scene = PokemonSummary_Scene.new
    yield scene if block_given?
    screen = PokemonSummaryScreen.new(scene)
    screen.hm_slots = hm_slots
    screen.pbStartForgetScreen([pika], 0, learn)
  end

  # A move of pika's by its slot, as the choice says the one it is on.
  def on_move(slot)
    "#{PokeAccess::I18n.t(:sm_position, :n => slot + 1)}, #{PokeAccess::Summary.move_slot_name(pika, slot)}"
  end

  # A Fire and Dark Pokemon knowing the four MOVES.
  def pika
    pk = typeless
    def pk.types; [:FIRE, :DARK]; end
    pk
  end

  # The same Pokemon with no types.
  def typeless
    Poke.build(:name => "Pika", :moves => MOVES.map { |m| Move.new(*m) })
  end

  # A move's detail as the summary's move cursor reads it.
  def detail(pk, slot)
    PokeAccess::SummaryGameData.move_detail(pk, pk.moves[slot])
  end

  # Redraws the detail of a slot, as the cursor reaching it does.
  def draw(scene, pk, slot)
    scene.drawSelectedMove(nil, pk.moves[slot])
  end
end
