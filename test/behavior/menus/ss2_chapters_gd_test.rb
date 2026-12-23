# Soulstones 2's chapters (games/soulstones2/chapters.rb): the trainer card's numbered badge icons, one per completed
# chapter, and the info key's trainer line say chapters where the stock readers say badges.
class Ss2ChaptersGdTest < PokeAccessTest
  # The card's badge icons, numbered 1 to 18: one per chapter completed, as the load and save screens count them.
  ICONS = "Graphics/Pictures/Trainer Card/icon_badges"

  test "says the card's badge icons as the chapters they number" do
    with_chapters { read_front }
    assert_equal [["Name Tester. #{PokeAccess::I18n.t(:ss2_chapters, :n => 2)}", false]], SpeakCapture.log
  end

  test "the stock card says the same icons as badges" do
    read_front
    assert_equal [["Name Tester. #{PokeAccess::I18n.t(:tr_badges, :n => 2)}", false]], SpeakCapture.log
  end

  test "puts the chapters where the badges stood in the info key's trainer line" do
    stock = PokeAccess::Info.trainer_info
    badges = PokeAccess::I18n.t(:tr_badges, :n => 3)
    assert_includes stock, badges, "the stock line counts the player's three badges"
    with_chapters do
      assert_equal stock.sub(badges, PokeAccess::I18n.t(:ss2_chapters, :n => 3)), PokeAccess::Info.trainer_info
    end
  end

  test "leaves the chapters out of the trainer line for a player whose count it cannot tell" do
    with_chapters { assert_nil PokeAccess::Info.trainer_part(:badges, Object.new) }
  end

  private

  # Reads the card's front as it paints the name row and two chapter icons, on a card not read before.
  def read_front
    PokeAccess::TrainerCard.read_face(Object.new, true) do
      pbDrawTextPositions(nil, [["Name", 34, 70], ["Tester", 302, 70]])
      pbDrawImagePositions(nil, [[ICONS, 31, 292, 0, 0, 32, 32], [ICONS, 81, 292, 32, 0, 32, 32]])
    end
  end

  # Runs the block with Soulstones 2's badge line and badges part in place of the stock ones.
  def with_chapters(&blk); with_files("games/soulstones2/chapters.rb", &blk); end
end
