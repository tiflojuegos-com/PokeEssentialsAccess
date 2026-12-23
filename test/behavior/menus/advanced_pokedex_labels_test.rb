# FL's Advanced Pokedex grid (plugins/advanced_pokedex.rb) as its v17 copies paint it (Soulstones, Awakening): a label
# left with no value stays a line of its own unless the row on the line right under it, in its column and with no
# label of its own, finishes it.
class AdvancedPokedexLabelsTest < PokeAccessTest
  test "keeps an empty label apart from a row with a label of its own" do
    grid = [["HOLD ITEMS: ", 32, 64], ["EVO: Ivysaur at level 16", 32, 160]]
    assert_equal ["HOLD ITEMS:", "EVO: Ivysaur at level 16", page(3)].join(", "), read(grid, "3/9")
  end

  test "keeps an empty label apart from a row lines below it in its column" do
    grid = [["HOLD ITEMS: ", 32, 64], ["Ivysaur at level 16", 32, 160],
            ["BASE EXP: 64", 256, 64], ["COLOR: Green", 256, 96]]
    assert_equal ["HOLD ITEMS:", "Ivysaur at level 16", "BASE EXP: 64", "COLOR: Green", page(3)].join(", "),
                 read(grid, "3/9")
  end

  test "joins a label heading a list to the entry right under it, and the rest of the list stays apart" do
    grid = [["BASE EXP: 64", 32, 64], ["COLOR: Green", 32, 96],
            ["LEVEL MOVES:", 256, 64], ["01 Tackle", 256, 96], ["03 Growl", 256, 128]]
    assert_equal ["BASE EXP: 64", "COLOR: Green", "LEVEL MOVES: 01 Tackle", "03 Growl", page(4)].join(", "),
                 read(grid, "4/9")
  end

  test "says each figure of the stats table after its column's word, an unnamed total last" do
    rows = [["BASE STATS:       045 049 049 045 065 065 318", 32, 96],
            ["EFFORT POINTS: 000 000 000 000 001 000 001", 32, 128], ["ABILITIES: Overgrow", 32, 160]]
    { "HP ATK DEF SPD SAT SDF TOT" => " TOT", "HP ATK DEF SPD SATK SDEF" => "" }.each do |words, total|
      sat, sdf = words.split[4, 2]
      assert_equal ["BASE STATS: HP 45, ATK 49, DEF 49, SPD 45, #{sat} 65, #{sdf} 65,#{total} 318",
                    "EFFORT POINTS: HP 0, ATK 0, DEF 0, SPD 0, #{sat} 1, #{sdf} 0,#{total} 1", "ABILITIES: Overgrow",
                    page(1)].join(", "), read([["                   #{words}", 32, 64]] + rows, "1/9")
    end
  end

  test "leaves a row of words over no figures, and figures under no words, as painted" do
    grid = [["Overgrow Chlorophyll", 32, 64], ["COLOR: Green", 32, 96], ["LEVELS: 01 02 03", 32, 128]]
    assert_equal ["Overgrow Chlorophyll", "COLOR: Green", "LEVELS: 01 02 03", page(2)].join(", "), read(grid, "2/9")
  end

  test "keeps an empty label that ends a column apart from the first row of the next" do
    grid = [["BASE EXP: 64", 32, 64], ["EGG MOVES:", 32, 96], ["Tackle", 256, 64], ["Growl", 256, 96]]
    assert_equal ["BASE EXP: 64", "EGG MOVES:", "Tackle", "Growl", page(5)].join(", "), read(grid, "5/9")
  end

  test "says each figure of the stats table after its column's word, and the sum no word heads bare" do
    grid = [["                             HP ATK DEF SPD SATK SDEF", 32, 64],
            ["BASE STATS:       045 049 050 046 065 066 321", 32, 96],
            ["EFFORT POINTS: 000 000 000 000 001 000 001", 32, 128], ["ABILITIES: Overgrow", 32, 160]]
    assert_equal ["BASE STATS: HP 45, ATK 49, DEF 50, SPD 46, SATK 65, SDEF 66, 321",
                  "EFFORT POINTS: HP 0, ATK 0, DEF 0, SPD 0, SATK 1, SDEF 0, 1", "ABILITIES: Overgrow", page(2)].join(", "),
                 read(grid, "2/9")
  end

  test "says the sum after its word where the header names it (Relict, Soulstones 2, Awakening)" do
    grid = [["     HP ATK DEF SPD SAT SDF TOT", 32, 64], ["BASE STATS: 045 049 050 046 065 066 321", 32, 96]]
    assert_equal ["BASE STATS: HP 45, ATK 49, DEF 50, SPD 46, SAT 65, SDF 66, TOT 321", page(1)].join(", "), read(grid, "1/9")
  end

  test "leaves a line of words over anything else as it is" do
    grid = [["LEVEL UP MOVES:", 32, 64], ["01 Tackle", 32, 96], ["COLOR: Green", 256, 64], ["BASE EXP: 64", 256, 96]]
    assert_equal ["LEVEL UP MOVES: 01 Tackle", "COLOR: Green", "BASE EXP: 64", page(2)].join(", "), read(grid, "2/9")
  end

  private

  # The page's text for a sub-page painted with these grid rows ([text, x, y]) above its name and its count.
  def read(grid, count)
    pairs = (grid + [["Bulbasaur", 292, 298], [count, 460, 330]]).map { |t, x, y| [t, :positions, x, y] }
    PokeAccess::AdvancedPokedex.text(Object.new, pairs, false)
  end

  # The spoken page count of sub-page n of nine.
  def page(n)
    PokeAccess::I18n.t(:adv_dex_page, :n => n.to_s, :m => "9")
  end
end
