# Rejuvenation's move relearner (games/rejuvenation/move_relearner.rb, over core's MoveRelearnerGen6): the page's label
# it paints above the list after the Pokemon's line, with its place among the pages the arrows turn, said again on a page
# change; a page with no moves said by the message it paints in the description's place; and the page said again when
# the portable relearner's questions leave it as it was.

# The relearner as Rejuvenation runs it: confirming on a page the portable relearner serves asks its questions and answers
# -1, back to the same page or, all relearnt, over the list drawn anew; on any other it picks the focused move.
class RejuvenationRelearnerScene
  attr_writer :answer

  def initialize(ivars)
    ivars.each { |name, value| instance_variable_set(name, value) }
    @answer = :pick
  end

  def pbDrawMoveList; PokeAccess::MoveRelearnerGen6.detail(self); end

  def handleRelearnerSelection
    pbDrawMoveList if @answer == :relearn_all
    [@pokemon, @answer == :pick ? @moves[@sprites["commands"].index] : -1]
  end
end

# The relearner's screen: it opens the scene, which publishes the focused move, and runs it until it closes.
class RejuvenationRelearnerScreen
  def pbStartScreen(_party, _pkmnid, _relearner)
    PokeAccess::Info.set_info(:text, "Tackle")
    :learnt
  end
end

class RejuvenationRelearnerTest < PokeAccessTest
  Relearner = PokeAccess::MoveRelearnerGen6

  test "the page's label follows the Pokemon's line, and a page change says it again" do
    scene = page([], "No moves available.", "TM & HM moves")
    with_profile do
      Relearner.detail(scene)
      scene.instance_variable_set(:@label, "Egg moves")
      Relearner.detail(scene)
    end
    assert_equal [["TM & HM moves. No moves available.", true], ["Egg moves. No moves available.", true]], SpeakCapture.log
  end

  test "a page with no moves says its painted message, once the Pokemon's line was said only the message" do
    scene = page([], "Cannot relearn moves here.", "Natural moves")
    with_profile do
      Relearner.detail(scene)
      Relearner.detail(scene)
    end
    assert_equal "Cannot relearn moves here.", SpeakCapture.log.last[0]
  end

  test "a page with no moves keeps its message for the info key, not the move of the page before" do
    info = with_profile do
      PokeAccess::Info.set_info(:text, "Tackle")
      Relearner.detail(page([], "No moves available.", "Egg moves"))
      PokeAccess::Info.info_text
    end
    assert_equal "No moves available.", info
  end

  test "the relearner gives the info key back to the party as it closes" do
    with_files("games/rejuvenation/move_relearner.rb", named: { :MoveRelearnerScreen => RejuvenationRelearnerScreen }) do
      PokeAccess::Info.set_info(:text, "Vee, level 5", "Vee")
      assert_equal :learnt, RejuvenationRelearnerScreen.new.pbStartScreen([], 0, false)
      assert_equal ["Vee, level 5", "Vee"], [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
    end
  end

  test "a page the arrows turn says its place among them, from medium, and the relearner's single page none" do
    party = page([], "No moves available.", "Move Tutor moves", 0, :@pages => [:tms, :tutors, :relearn, :egg], :@page => :tutors)
    heads = vb_levels { with_profile { PokeAccess::MoveList.pokemon_head(party) } }
    placed = "Move Tutor moves, #{PokeAccess::I18n.t(:pdx_list_page, :n => 2, :tot => 4)}"
    assert_equal ["Move Tutor moves", placed, placed], heads
    single = page([33], nil, "Natural moves", 0, :@pages => [:relearn], :@page => :relearn)
    assert_equal "Natural moves", with_profile { PokeAccess::MoveList.pokemon_head(single) }
  end

  test "back from the portable relearner's questions the page is said again, queued; once drawn anew, only then" do
    error = "This Pokémon can't remember its moves on its own yet..."
    { :no => [[error, false]], :relearn_all => [[error, true]], :pick => [] }.each do |answer, said|
      scene = nil
      with_files("games/rejuvenation/move_relearner.rb", named: { :MoveRelearnerScene => RejuvenationRelearnerScene }) do
        scene = RejuvenationRelearnerScene.new(:@moves => [], :@error => error, :@label => "Natural moves",
                                               :@sprites => { "commands" => Struct.new(:index).new(0) }, :@pokemon => nil)
        scene.pbDrawMoveList
        SpeakCapture.clear
        scene.answer = answer
        scene.handleRelearnerSelection
      end
      assert_equal said, SpeakCapture.log, "after #{answer}"
    end
  end

  test "a page with moves is left to the move's own line" do
    with_profile { assert_nil Relearner.detail(page([33], nil, "Natural moves", -1)) }
    assert_nothing_spoken
  end

  private

  # A relearner page: its moves, its message, its label, the list's cursor and what else is given.
  def page(moves, error, label, index = 0, more = {})
    list = Struct.new(:index).new(index)
    World.stub_scene({ :@moves => moves, :@error => error, :@label => label, :@sprites => { "commands" => list },
                       :@pokemon => nil }.merge(more))
  end

  # Runs the block with the profile's overrides in.
  def with_profile(&blk); with_files("games/rejuvenation/move_relearner.rb", &blk); end
end
