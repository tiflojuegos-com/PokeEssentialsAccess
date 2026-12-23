# The Pokedex search grid, read through its own redraws and the cursor sprite's moves: each filter with its value and
# each button, a filter's sub-screen option by option, nothing once the search closes. Gamedata pass.
class DexSearchGdTest < PokeAccessTest
  test "opening the search says the first row with its value, then each row the cursor moves to" do
    scene = PokemonPokedex_Scene.new
    assert_equal :searched, scene.pbDexSearch([1]), "the search keeps its own return"
    assert_equal [["#{t(:dxs_order)}, Numerical", true], ["#{t(:dxs_name)}, B", true]], SpeakCapture.log
  end

  test "the buttons below the filters are said by their names" do
    PokemonPokedex_Scene.new.pbDexSearch([7, 8, 9])
    assert_equal ["#{t(:dxs_order)}, Numerical", t(:dxs_clear), t(:dxs_search), t(:dxs_cancel)], SpeakCapture.lines
  end

  test "a cursor on no row of the grid says nothing" do
    scene = PokemonPokedex_Scene.new
    scene.pbDexSearch([10])
    assert_equal ["#{t(:dxs_order)}, Numerical"], SpeakCapture.lines
  end

  test "opening the search again on the same row says it again" do
    scene = PokemonPokedex_Scene.new
    2.times { scene.pbDexSearch }
    assert_equal ["#{t(:dxs_order)}, Numerical"] * 2, SpeakCapture.lines
  end

  test "once the search closes, neither the grid's cursor nor a filter's says anything" do
    scene = PokemonPokedex_Scene.new
    scene.pbRefreshDexSearchParam(1, ["A", "B"], [0], 0)
    scene.pbDexSearch
    SpeakCapture.clear
    cursor = PokedexSearchSelectionSprite.new
    cursor.index = 3
    cursor.mode = 1
    cursor.index = 1
    assert_nothing_spoken
  end

  test "a repaint under the same cursor says the row again only when its value changed" do
    scene = searching_scene
    searching do
      scene.pbRefreshDexSearch([0, 0, -1, -1, -1, -1, -1, -1, -1, -1], 1)
      scene.pbRefreshDexSearch([0, 0, -1, -1, -1, -1, -1, -1, -1, -1], 1)
      scene.pbRefreshDexSearch([0, 1, -1, -1, -1, -1, -1, -1, -1, -1], 1)
      assert_equal ["#{t(:dxs_name)}, A", "#{t(:dxs_name)}, B"], SpeakCapture.lines
    end
  end

  test "a filter's sub-screen says its option on the repaint, then each cell its cursor moves to" do
    scene = PokemonPokedex_Scene.new
    cursor = PokedexSearchSelectionSprite.new
    searching do
      assert_equal [1, 0], scene.pbRefreshDexSearchParam(1, ["A", "B", "C"], [1], 0), "the repaint keeps its return"
      cursor.mode = 1
      [2, -2, -1].each { |i| cursor.index = i }
      assert_equal ["A", "C", t(:dxs_ok), t(:dxs_unset)].map { |v| "#{t(:dxs_name)}, #{v}" }, SpeakCapture.lines
    end
  end

  test "a cursor in another filter's sub-screen than the one painted says nothing" do
    scene = PokemonPokedex_Scene.new
    cursor = PokedexSearchSelectionSprite.new
    searching do
      scene.pbRefreshDexSearchParam(1, ["A", "B", "C"], [0], 0)
      SpeakCapture.clear
      cursor.mode = 2
      cursor.index = 1
      assert_nothing_spoken
    end
  end

  test "back from a filter left as it was, the main page's row is said again, queued" do
    scene = PokemonPokedex_Scene.new
    scene.pbDexSearch([1])
    searching do
      params = [0, 1, -1, -1, -1, -1, -1, -1, -1, -1]
      scene.pbRefreshDexSearch(params, 1)
      SpeakCapture.clear
      scene.pbDexSearchCommands(1, [1], 1)
      scene.pbRefreshDexSearch(params, 1)
      row = "#{t(:dxs_name)}, B"
      assert_equal [["#{row}, #{t(:dxs_chosen)}", true], [row, false]], SpeakCapture.log
    end
  end

  test "a main page that paints its heights in feet has heights and weights said in feet and pounds" do
    scene = searching_scene
    scene.instance_variable_set(:@heightCommands, [3, 12])
    scene.instance_variable_set(:@weightCommands, [5, 100])
    scene.search_rows = [["1'00''", 166, 222], ["99'00''", 294, 222]]
    searching do
      scene.pbRefreshDexSearch([0, -1, -1, -1, 0, -1, 1, -1, -1, -1], 3)
      scene.pbRefreshDexSearch([0, -1, -1, -1, 0, -1, 1, -1, -1, -1], 4)
      assert_equal ["#{t(:dxs_height)}, 1 pie y 0 pulgadas - 99 pies y 0 pulgadas",
                    "#{t(:dxs_weight)}, 39.4 libras - 9999.0 libras"], SpeakCapture.lines
    end
  ensure
    PokeAccess::DexSearch.note_units([])
  end

  test "feet and inches each agree with their own number in every language" do
    { :es => ["1 pie y 0 pulgadas", "18 pies y 1 pulgada"], :en => ["1 foot 0 inches", "18 feet 1 inch"],
      :de => ["1 Fuß 0 Zoll", "18 Fuß 1 Zoll"], :fr => ["1 pied 0 pouce", "18 pieds 1 pouce"],
      :pt => ["1 pé e 0 polegada", "18 pés e 1 polegada"], :pl => ["1 stopa 0 cali", "18 stóp 1 cal"] }.each do |code, want|
      PokeAccess::Config.language = code
      assert_equal want, [3, 55].map { |tenths| PokeAccess::DexSearch.measure(3, tenths, true) }, code.to_s
    end
  end

  test "a filter whose list keeps the engine's data objects says each by its name" do
    scene = searching_scene
    types = [GameData::Type.get(:NORMAL), GameData::Type.get(:FIRE)]
    scene.instance_variable_set(:@typeCommands, types)
    searching do
      assert_equal "TypeFIRE", PokeAccess::DexSearch.field_value(scene, 2, [0, -1, 1, -1, -1, -1, -1, -1, -1, -1])
      scene.pbRefreshDexSearchParam(2, types, [-1, -1], 1)
      assert_equal ["#{t(:dxs_type)}, TypeFIRE"], SpeakCapture.lines
    end
  end

  test "the chosen option is said as such, when the cursor is on it and as it is accepted" do
    scene = PokemonPokedex_Scene.new
    cursor = PokedexSearchSelectionSprite.new
    chosen = [0]
    searching do
      scene.pbRefreshDexSearchParam(1, ["A", "B"], chosen, 0)
      cursor.mode = 1
      cursor.index = 1
      chosen[0] = 1
      scene.pbRefreshDexSearchParam(1, ["A", "B"], chosen, 1)
      cursor.index = -1
      chosen[0] = -1
      scene.pbRefreshDexSearchParam(1, ["A", "B"], chosen, -1)
      mark = t(:dxs_chosen)
      assert_equal ["A, #{mark}", "B", "B, #{mark}", t(:dxs_unset), "#{t(:dxs_unset)}, #{mark}"].map { |v| "#{t(:dxs_name)}, #{v}" },
                   SpeakCapture.lines
    end
  end

  test "a height's cursor says which limit it sets, also when both stand on the same value" do
    scene = PokemonPokedex_Scene.new
    cursor = slider(1)
    scene.instance_variable_set(:@sprites, { "searchcursor" => cursor })
    limits = [-1, -1]
    searching do
      PokeAccess::DexSearch.sub_list_opened(scene)
      scene.pbRefreshDexSearchParam(3, [3, 12], limits, -1)
      [[0, -1], [0, 0], [0, 2], [1, 2], [-1, -2]].each do |minmax, i|
        scene.pbRefreshDexSearchParam(3, [3, 12], limits, i)
        cursor.instance_variable_set(:@minmax, minmax)
        cursor.index = i
      end
      free = t(:dxs_no_limit)
      low, high = t(:dxs_min), t(:dxs_max)
      assert_equal ["#{high}, #{free}", "#{low}, #{free}", "#{low}, 0.3", "#{low}, 99.9", "#{high}, 0.0", t(:dxs_ok)].map { |v| "#{t(:dxs_height)}, #{v}" },
                   SpeakCapture.lines
    end
  end

  private

  # The search's cursor on the height sliders, on one of its two limits (@minmax, as the game keeps it).
  def slider(minmax)
    cursor = PokedexSearchSelectionSprite.new
    cursor.mode = 3
    cursor.instance_variable_set(:@minmax, minmax)
    cursor
  end

  def t(key)
    PokeAccess::I18n.t(key)
  end


  # A search screen with the lists its opening builds, as the repaints find them.
  def searching_scene
    scene = PokemonPokedex_Scene.new
    scene.instance_variable_set(:@orderCommands, ["Numerical", "A to Z"])
    scene.instance_variable_set(:@nameCommands, ["A", "B"])
    scene
  end

  # Runs the block with the search forgotten afterwards, as its closing does.
  def searching
    yield
  ensure
    PokeAccess::DexSearch.close
  end
end
