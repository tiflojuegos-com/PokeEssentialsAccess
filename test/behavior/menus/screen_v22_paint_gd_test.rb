# What the v22 screens write past the functions every other screen writes with: the text of their own sprites, which an
# armed capture takes with its place, and the questions the PC's visuals ask on their own.
class ScreenV22PaintGdTest < PokeAccessTest
  test "a v22 sprite's own text is captured as painted, with where it stands" do
    rows = PokeAccess::PaintCapture.sample do
      sprite = BitmapSprite.new
      sprite.draw_themed_text("Dex No.", 238, 86, :left, :white)
      sprite.draw_themed_text("025", 428, 86, :center, :black)
    end
    assert_equal [["Dex No.", :positions, 238, 86], ["025", :positions, 428, 86]], rows
    assert_equal "025", PokeAccess::Summary.painted_dex_number(rows)
  end

  test "the PC's questions of a box and a wallpaper are said" do
    vis = UI::PokemonStorageVisuals.new(TestStorage.new([TestBox.new("Alpha")]))
    vis.choose_box("Deposit in which Box?", 0)
    vis.choose_box_wallpaper("Pick the wallpaper.", {}, 0)
    assert_equal ["Deposit in which Box?", "Pick the wallpaper."], SpeakCapture.lines
  end
end
