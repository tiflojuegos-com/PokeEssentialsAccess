# Infinite Fusion's move tutor board (pbShowRareTutorFullList, games/infinitefusion_common/moves_list.rb), gamedata
# pass: the relearner opened with no Pokemon, a list to browse; each move reads its own data, its title leading once.
class IfMovesListGdTest < PokeAccessTest
  test "reads a move on the board, with no Pokemon to teach, from its own data" do
    PokeAccess::MoveList.detail(relearner(nil, [:TACKLE, :EMBER]))
    assert_equal [[move_line(:TACKLE, 1, 2), true]], SpeakCapture.log
  end

  test "leads the board's first move with its title, and says the next move alone" do
    board = relearner(nil, [:TACKLE, :EMBER])
    with_board_title do
      PokeAccess::MoveList.detail(board)
      board.instance_variable_get(:@sprites)["commands"].index = 1
      PokeAccess::MoveList.detail(board)
    end
    assert_equal ["Moves list. #{move_line(:TACKLE, 1, 2)}", move_line(:EMBER, 2, 2)], SpeakCapture.lines
  end

  test "says the board's title in the game's translation" do
    with_board_title { with_intl("Moves list" => "Lista de movimientos") { PokeAccess::MoveList.detail(relearner(nil, [:TACKLE])) } }
    assert_equal ["Lista de movimientos. #{move_line(:TACKLE)}"], SpeakCapture.lines
  end

  test "gives no board title to a relearner teaching a Pokemon, which its species leads" do
    with_board_title { PokeAccess::MoveList.detail(relearner(Poke.build(:name => "Chispa"), [:TACKLE])) }
    assert_equal ["Species1. #{move_line(:TACKLE)}"], SpeakCapture.lines
  end

  private

  # A move's line as the board says it from the stub's data: its name and place, type, category, power, accuracy and
  # description.
  def move_line(id, n = 1, tot = 1)
    t = PokeAccess::I18n
    [t.t(:list_entry, :name => "Move#{id}", :n => n, :tot => tot), t.t(:mv_type, :t => "TypeTYPE1"), t.t(:cat_physical), t.t(:mv_power, :p => "40"),
     t.t(:mv_acc, :a => 100), "desc#{id}"].join(". ")
  end

  # A relearner scene with its moves, its cursor on one of them, and the Pokemon it teaches (nil on the board).
  def relearner(pokemon, moves, index = 0)
    World.stub_scene(:@pokemon => pokemon, :@moves => moves, :@sprites => { "commands" => Struct.new(:index).new(index) })
  end

  # Runs the block with the profile's board title in place.
  def with_board_title(&blk); with_files("games/infinitefusion_common/moves_list.rb", &blk); end
end
