# The move relearner of v19 to v21.1 (MoveRelearner_Scene, core/menus/v21/move_relearner_v21.rb): the focused move on
# opening and on each move of the cursor, and again when the list comes back from a declined question, which draws nothing.
class MoveRelearnerV21GdTest < PokeAccessTest
  MOVES = [:TACKLE, :EMBER]
  HEAD = "Species1"

  test "opening says the first move once, and choosing starts in silence" do
    scene = opened
    scene.pbChooseMove
    assert_equal [["#{HEAD}. #{detail(:TACKLE)}", true]], SpeakCapture.log
  end

  test "opening leads with the species its icon shows and its types, once" do
    pokemon = Poke.build(:name => "Pika")
    def pokemon.types; [:GRASS, :POISON]; end
    scene = MoveRelearner_Scene.new
    scene.pbStartScene(pokemon, MOVES)
    scene.pbChooseMove([1])
    head = "#{HEAD}, #{PokeAccess::I18n.t(:pc_types, :t => "TypeGRASS TypePOISON")}"
    assert_equal ["#{head}. #{detail(:TACKLE)}", detail(:EMBER)], SpeakCapture.lines
  end

  test "back in the list from a declined question the focused move is said again, queued, and a move after it cuts in" do
    scene = opened
    scene.pbChooseMove([1])
    PokeAccess.speak("Teach MoveEMBER?", false)
    SpeakCapture.clear
    scene.pbChooseMove([0])
    assert_equal [[detail(:EMBER), false], [detail(:TACKLE), true]], SpeakCapture.log
  end

  test "a machine's move is said behind the tag its row paints from medium, and the info key keeps the tag; any other has none" do
    said = vb_levels do
      SpeakCapture.clear
      scene = opened([[:TACKLE, nil], [:EMBER, "MT"]])
      scene.pbChooseMove([1])
      [SpeakCapture.lines, PokeAccess::Info.info_text.to_s[0, 4]]
    end
    plain = vb_levels { [:TACKLE, :EMBER].map { |id| detail(id) } }
    brief, medium, full = plain
    lines = [brief, [medium[0], "MT. #{medium[1]}"], [full[0], "MT. #{full[1]}"]]
    assert_equal lines.map { |first, second| [["#{HEAD}. #{first}", second], "MT. "] }, said
  end

  private

  def opened(moves = MOVES)
    scene = MoveRelearner_Scene.new
    scene.pbStartScene(Poke.build(:name => "Pika"), moves)
    scene
  end

  # A move's line as the list says it, at its place in MOVES, from the stub's data.
  def detail(id)
    data = GameData::Move.get(id)
    opts = { :cat => PokeAccess::I18n.t(:cat_physical), :desc => data.description }
    line = PokeAccess::MoveInfo.leveled(:learn_move, data.name, "TypeTYPE1", data.power, data.accuracy, opts)
    PokeAccess::Verbosity.list_entry(data.name, MOVES.index(id) + 1, MOVES.length) + line[data.name.length..-1]
  end
end
