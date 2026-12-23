# The MUI Data Page: the page at the reading's levels, each section's name with what its box paints, a species
# sub-list's cell with its page and box (Return as the way back); an ability or item entry with mark and description.
class PokedexDataListsGdTest < PokeAccessTest
  PDX = PokeAccess::PokedexInfoV21
  # A family list of 14 species, two pages of 12, ending in the Return cell.
  FAMILY = (1..14).map { |n| "SP#{n}".to_sym } + [:RETURN]
  # The box beneath a family member: its evolution method.
  METHOD_BOX = [["<c2=043c3aff>Evolution Method\nLevel 16</c2>", 34, 294]]
  # The stats box as the page paints it: three columns of names, each with its values beside it, under the total.
  STATS_BOX = [["HP\nSpeed", 34, 324], [" 45\n 45", 128, 324], ["Attack\nDefense", 192, 324], [" 49\n 49", 286, 324],
               ["Sp. Atk\nSp. Def", 350, 324], [" 65\n 65", 444, 324], ["Base Stats - Total: 318", 34, 294]]
  # Pikachu's base stats.
  STATS = { :HP => 35, :ATTACK => 55, :DEFENSE => 40, :SPECIAL_ATTACK => 50, :SPECIAL_DEFENSE => 50, :SPEED => 90 }
  # A species' data as the data page reads it.
  DATA = Struct.new(:types, :abilities, :hidden_abilities, :base_stats)
  # The ability sub-list: Static in slot 1, Plus special, Lightning Rod hidden, then the way back.
  ABILITIES = [:STATIC, :PLUS, :LIGHTNINGROD, "Return"]
  # The item sub-list: one berry of each rarity, then the way back.
  ITEMS = [:ORANBERRY, :SITRUSBERRY, :LEPPABERRY, "Return"]
  # The marks the game paints in the first column of each list's rows, the way back's row blank.
  ABILITY_MARKS = ["Habil. 1", "H. Especial", "H. Oculta", nil]
  ITEM_MARKS = ["Común", "Poco común", "Raro", nil]

  test "the data page at the reading's levels: the name, then its types and abilities, then its base stats" do
    data = DATA.new([:ELECTRIC], [:STATIC], [], STATS)
    assert_equal pikachu_data_lines, vb_levels { PDX.data_text("Pikachu", data, true) }
  end

  test "the info key keeps the whole data page whatever the level" do
    PokeAccess::Config.verbosity = :brief
    PDX.data_text("Pikachu", DATA.new([:ELECTRIC], [:STATIC], [], STATS), true)
    assert_equal pikachu_data_lines[2], PokeAccess::Info.info_text
  end

  test "the data page drawn is said with what its species' data has" do
    scene = PokemonPokedexInfo_Scene.new
    scene.instance_variable_set(:@page_id, :page_data)
    scene.drawPage(1)
    assert_equal [["Species25. #{t(:pdx_type, :t => 'TypeTYPE1')}", true]], SpeakCapture.log
  end

  test "the data page says the counts its box paints as it opens, once, at the full level" do
    scene = PokemonPokedexInfo_Scene.new
    scene.instance_variable_set(:@page_id, :page_data)
    box = "Encounters\nNumber Defeated: 3\nNumber Captured: 1"
    scene.instance_variable_set(:@paint, lambda { drawFormattedTextEx(nil, 34, 294, 446, box) })
    scene.drawPage(1)
    assert_equal [["Species25. #{t(:pdx_type, :t => 'TypeTYPE1')}. Encounters Number Defeated: 3 Number Captured: 1",
                   true]], SpeakCapture.log
  end

  test "the data page names the hidden abilities apart, leaving out one that is also regular" do
    data = DATA.new([], [:STATIC, :PLUS], [:LIGHTNINGROD, :PLUS], nil)
    assert_equal "Pikachu. #{t(:pdx_ability, :a => 'AbilitySTATIC, AbilityPLUS')}. " \
                 "#{t(:pdx_hidden_ability, :a => 'AbilityLIGHTNINGROD')}",
                 PDX.data_text("Pikachu", data, true)
  end

  test "the data page of a species only seen says its data is unknown" do
    data = DATA.new([:ELECTRIC], [:STATIC], [], STATS)
    assert_equal "Pikachu. #{t(:pdx_unknown_value)}", PDX.data_text("Pikachu", data, false)
  end

  test "a section is said by its name, then what its box paints" do
    assert_equal [["#{t(:pdx_sec_general)}. General Statistics Capture Success Rate: 45%", true]],
                 notes_said(:general, [["General Statistics\nCapture Success Rate: 45%", 34, 294]])
  end

  test "the stats box says the total, then each name beside its value" do
    assert_equal [["#{t(:pdx_sec_stats)}. Base Stats - Total: 318. HP 45, Speed 45. Attack 49, Defense 49. " \
                   "Sp. Atk 65, Sp. Def 65", true]],
                 notes_said(:stats, STATS_BOX)
  end

  test "the box is read left to right whatever order it was painted in" do
    painted = [[" 45\n 45", 128, 324], ["HP\nSpeed", 34, 324]]
    assert_equal [["#{t(:pdx_sec_stats)}. HP 45, Speed 45", true]], notes_said(:stats, painted)
  end

  test "a blank paragraph between names and their values does not part them" do
    painted = [["HP\nSpeed", 34, 324], ["  ", 80, 324], [" 45\n 45", 128, 324]]
    assert_equal [["#{t(:pdx_sec_stats)}. HP 45, Speed 45", true]], notes_said(:stats, painted)
  end

  test "paragraphs side by side are paired only line for line, two lines or more" do
    { [["Capture Rate", 34, 294], ["45%", 200, 294]] => "Capture Rate. 45%",
      [["HP\nSpeed\nAttack", 34, 324], [" 45\n 45", 128, 324]] => "HP Speed Attack. 45 45",
      [["HP\nSpeed", 34, 300], [" 45\n 45", 128, 324]] => "HP Speed. 45 45" }.each do |painted, box|
      assert_equal [["#{t(:pdx_sec_stats)}. #{box}", true]], notes_said(:stats, painted), painted.inspect
      SpeakCapture.clear
    end
  end

  test "with no section passed, the page's own cursor names it" do
    scene = PokemonPokedexInfo_Scene.new
    scene.pbDrawDataNotes
    assert_equal [["#{t(:pdx_sec_general)}. Texto de general.", true]], SpeakCapture.log
  end

  test "a section the page has no name for says its box alone" do
    PokemonPokedexInfo_Scene.new.pbDrawDataNotes(:mystery)
    assert_equal [["Texto de mystery.", true]], SpeakCapture.log
  end

  test "a section with no name and nothing in its box says nothing" do
    assert_equal [], notes_said(:mystery, [])
  end

  test "a section drawn again unchanged is not said again" do
    scene = PokemonPokedexInfo_Scene.new
    scene.pbDrawDataNotes(:general)
    SpeakCapture.clear
    scene.pbDrawDataNotes(:general)
    assert_equal [], SpeakCapture.log
  end

  test "a species cell says the species, the page of several, then the box beneath" do
    assert_equal [["SpeciesSP1. #{t(:pdx_list_page, :n => 1, :tot => 2)}. Evolution Method Level 16", true]],
                 cell_said(opened_list, 0, 0)
  end

  test "the list's draw returns what the game's returns" do
    assert_equal :list_drawn, opened_list.pbDrawSpeciesDataList(FAMILY, 0, 0, 1, :family)
  end

  test "the info key keeps the focused species and its box" do
    cell_said(opened_list, 0, 0)
    assert_equal "SpeciesSP1. Evolution Method Level 16", PokeAccess::Info.info_text
  end

  test "the next cell on the same page leaves the page out" do
    scene = opened_list
    cell_said(scene, 0, 0)
    assert_equal [["SpeciesSP2. Evolution Method Level 16", true]], cell_said(scene, 1, 0)
  end

  test "turning the page says it" do
    scene = opened_list
    cell_said(scene, 0, 0)
    assert_equal [["SpeciesSP13. #{t(:pdx_list_page, :n => 2, :tot => 2)}. Evolution Method Level 16", true]],
                 cell_said(scene, 0, 1)
  end

  test "a list of a single page never says its page" do
    assert_equal [["SpeciesSP1. Evolution Method Level 16", true]], cell_said(opened_list, 0, 0, 0)
  end

  test "a species cell at the reading's levels: the species, then a turned page, then the box" do
    scene = PokemonPokedexInfo_Scene.new
    scene.instance_variable_set(:@list_paint, METHOD_BOX)
    said = vb_levels do
      scene.pbChooseSpeciesDataList
      cell_said(scene, 0, 0)
    end
    page = t(:pdx_list_page, :n => 1, :tot => 2)
    assert_equal [[["SpeciesSP1", true]], [["SpeciesSP1. #{page}", true]],
                  [["SpeciesSP1. #{page}. Evolution Method Level 16", true]]], said
  end

  test "the Return cell that ends a list, and a cell past its end, say the way back" do
    list = [:BULBASAUR, :IVYSAUR, :RETURN]
    { 2 => "the Return cell", 3 => "past the end" }.each do |index, what|
      scene = PokemonPokedexInfo_Scene.new
      assert_equal [[t(:back), true]], with_return_cell { cell_said(scene, index, 0, 0, list) }, what
      SpeakCapture.clear
    end
  end

  test "a species cell of a list that ends in Return names the species" do
    list = [:BULBASAUR, :IVYSAUR, :RETURN]
    assert_equal [["SpeciesIVYSAUR", true]],
                 with_return_cell { cell_said(PokemonPokedexInfo_Scene.new, 1, 0, 0, list) }
  end

  test "an ability entry says the mark painted beside it and its place in the list" do
    assert_equal ["AbilitySTATIC", "Habil. 1", t(:list_pos, :i => 1, :n => 3)].join(". "),
                 PDX.data_list_text(Object.new, ABILITIES, 0, :ability, painted(ABILITIES, ABILITY_MARKS, 0))
  end

  test "a hidden or special ability says the mark its tinted row paints" do
    { 2 => ["AbilityLIGHTNINGROD", "H. Oculta", t(:list_pos, :i => 3, :n => 3)],
      1 => ["AbilityPLUS", "H. Especial", t(:list_pos, :i => 2, :n => 3)] }.each do |index, parts|
      rows = painted(ABILITIES, ABILITY_MARKS, index)
      assert_equal parts.join(". "), PDX.data_list_text(Object.new, ABILITIES, index, :ability, rows), "row #{index}"
    end
  end

  test "the last row is the way back" do
    assert_equal t(:dbk_back), PDX.data_list_text(Object.new, ABILITIES, 3, :ability, painted(ABILITIES, ABILITY_MARKS, 3))
  end

  test "an item entry says its painted rarity and its description" do
    { 0 => ["ItemORANBERRY", "Común", t(:list_pos, :i => 1, :n => 3), "idescORANBERRY"],
      1 => ["ItemSITRUSBERRY", "Poco común", t(:list_pos, :i => 2, :n => 3), "idescSITRUSBERRY"],
      2 => ["ItemLEPPABERRY", "Raro", t(:list_pos, :i => 3, :n => 3), "idescLEPPABERRY"] }.each do |i, parts|
      assert_equal parts.join(". "), PDX.data_list_text(Object.new, ITEMS, i, :item, painted(ITEMS, ITEM_MARKS, i)), "row #{i}"
    end
  end

  test "with no list passed, the page's own cursor says which list it is" do
    scene = Object.new
    scene.instance_variable_set(:@cursor, :item)
    assert_equal ["ItemORANBERRY", "Común", t(:list_pos, :i => 1, :n => 3), "idescORANBERRY"].join(". "),
                 PDX.data_list_text(scene, ITEMS, 0, nil, painted(ITEMS, ITEM_MARKS, 0))
  end

  test "an entry whose row paints no mark carries none" do
    assert_equal "ItemORANBERRY. #{t(:list_pos, :i => 1, :n => 3)}. idescORANBERRY",
                 PDX.data_list_text(Object.new, ITEMS, 0, :item, [])
  end

  test "an entry at the reading's levels: name and mark, then its place, then its description" do
    said = vb_levels { PDX.data_list_text(Object.new, ITEMS, 0, :item, painted(ITEMS, ITEM_MARKS, 0)) }
    assert_equal ["ItemORANBERRY. Común",
                  "ItemORANBERRY. Común. #{t(:list_pos, :i => 1, :n => 3)}",
                  "ItemORANBERRY. Común. #{t(:list_pos, :i => 1, :n => 3)}. idescORANBERRY"], said
  end

  test "the info key keeps an entry's name, mark and description" do
    PDX.data_list_text(Object.new, ITEMS, 0, :item, painted(ITEMS, ITEM_MARKS, 0))
    assert_equal "ItemORANBERRY. Común. idescORANBERRY", PokeAccess::Info.info_text
  end

  test "an ability entry says the ability's description" do
    with_ability_descriptions do
      assert_equal ["AbilitySTATIC", "Habil. 1", t(:list_pos, :i => 1, :n => 3), "fullSTATIC"].join(". "),
                   PDX.data_list_text(Object.new, ABILITIES, 0, :ability, painted(ABILITIES, ABILITY_MARKS, 0))
    end
  end

  test "drawing the ability or item list reads the mark from what it paints" do
    scene = PokemonPokedexInfo_Scene.new
    scene.instance_variable_set(:@list_marks, ITEM_MARKS)
    scene.pbDrawDataList(ITEMS, 1, :item)
    assert_equal [[["ItemSITRUSBERRY", "Poco común", t(:list_pos, :i => 2, :n => 3), "idescSITRUSBERRY"].join(". "), true]],
                 SpeakCapture.log
  end

  test "a section says the hints its box paints after the box" do
    paint = [["Ver relacionados", 478, 292]]
    assert_equal [["#{t(:pdx_sec_general)}. General Statistics. Ver relacionados", true]],
                 notes_said(:general, [["General Statistics", 34, 294]], paint)
  end

  test "a hint split over two painted lines is said as one sentence" do
    paint = [["Pulsa [C] y muévete con", 452, 302], ["las flechas de dirección.", 458, 336]]
    PokeAccess::Config.verbosity = :full
    assert_equal [["#{t(:pdx_sec_encounter)}. Encuentros: Derrotados: 5. Pulsa [C] y muévete con las flechas de dirección.", true]],
                 notes_said(:encounter, [["Encuentros:\nDerrotados: 5", 34, 294]], paint)
  end

  test "a hint that asks for a key is left out while the verbosity leaves key hints out" do
    PokeAccess::Config.verbosity = :brief
    paint = [["Pulsa [C] y muévete con", 452, 302], ["las flechas de dirección.", 458, 336]]
    assert_equal [["#{t(:pdx_sec_encounter)}. Encuentros: Derrotados: 5", true]],
                 notes_said(:encounter, [["Encuentros:\nDerrotados: 5", 34, 294]], paint)
  end

  test "the stats list marks each value painted in the page's blue as shared, once per pair" do
    scene = opened_list
    blue = PokemonPokedexInfo_Scene::DATA_TEXT_TAGS[2]
    black = PokemonPokedexInfo_Scene::DATA_TEXT_TAGS[0]
    scene.instance_variable_set(:@list_paint, [["#{black}Stats - #{blue}Total: 318", 34, 294],
                                               ["#{blue}HP\n#{black}Speed", 34, 324], ["#{blue} 45\n#{black} 90", 128, 324]])
    said = cell_said(scene, 0, 0, 1, FAMILY, :stats).first.first
    assert_equal "SpeciesSP1. #{t(:pdx_list_page, :n => 1, :tot => 2)}. Stats - Total: 318 (#{t(:pdx_shared)}). " \
                 "HP 45 (#{t(:pdx_shared)}), Speed 90", said
  end

  test "the stats box says which figures its colour puts over or under the official ones, the red total apart" do
    black, red, _blue, green = PokemonPokedexInfo_Scene::DATA_TEXT_TAGS
    box = [["#{red}Total: 318", 34, 294], ["#{black}HP\n#{black}Speed", 34, 324], ["#{green} 45\n#{red}120", 128, 324]]
    plain = "#{t(:pdx_sec_stats)}. Total: 318. HP 45, Speed 120"
    assert_equal [[plain, true]], notes_said(:stats, box), "with nothing to compare with"
    SpeakCapture.clear
    scene = PokemonPokedexInfo_Scene.new
    scene.instance_variable_set(:@api_data, { "stats" => {} })
    scene.instance_variable_set(:@notes_paint, box)
    scene.pbDrawDataNotes(:stats)
    assert_equal [["#{t(:pdx_sec_stats)}. Total: 318. HP 45 (#{t(:pdx_stat_up)}), Speed 120 (#{t(:pdx_stat_down)})", true]],
                 SpeakCapture.log
  end

  test "the total is marked too where the game colours it by the same rule" do
    dex = PokeAccess::PokedexInfoV21
    held = dex.method(:total_compared?)
    black, red, _blue, green = PokemonPokedexInfo_Scene::DATA_TEXT_TAGS
    marks = { green => :pdx_stat_up, red => :pdx_stat_down }
    row = "#{green}Total BST: 600\n#{black}HP"
    plain = dex.mark_spans(row, marks)
    dex.define_singleton_method(:total_compared?) { true }
    assert_equal ["Total BST: 600\n#{black}HP", "Total BST: 600 (#{t(:pdx_stat_up)})\n#{black}HP"], [plain, dex.mark_spans(row, marks)]
  ensure
    dex.define_singleton_method(:total_compared?, held)
  end

  test "a species drawn as a black silhouette is said as not caught, and one in its colours is not" do
    scene = opened_list
    tones = [0, -255].map { |v| Struct.new(:tone).new(Struct.new(:red, :green, :blue).new(v, v, v)) }
    grid = Object.new
    grid.define_singleton_method(:getPokemon) { |i| tones[i] }
    scene.instance_variable_set(:@sprites, { "pokelist" => grid })
    assert_equal ["SpeciesSP1. Evolution Method Level 16",
                  "SpeciesSP2. #{t(:pdx_not_caught)}. Evolution Method Level 16"],
                 [0, 1].map { |i| cell_said(scene, i, 0, 0).first.first }
    assert_equal "SpeciesSP2. #{t(:pdx_not_caught)}. Evolution Method Level 16", PokeAccess::Info.info_text
  end

  test "the egg list marks the shared group and leaves the other unmarked" do
    scene = opened_list
    tags = PokemonPokedexInfo_Scene::DATA_TEXT_TAGS
    box = "#{tags[0]}Crianza\nEspecie compatible con los grupos #{tags[2]}Monstruo#{tags[0]} y #{tags[1]}Dragón#{tags[0]}."
    scene.instance_variable_set(:@list_paint, [[box, 34, 294]])
    said = cell_said(scene, 0, 0, 1, FAMILY, :egg).first.first
    assert_match(/Monstruo \(#{t(:pdx_shared)}\) y Dragón\.\z/, said)
  end

  test "the blue of other lists, and of the egg list of a move, marks nothing" do
    tags = PokemonPokedexInfo_Scene::DATA_TEXT_TAGS
    [[:general, false], [:egg, true]].each do |cursor, moves|
      scene = opened_list
      scene.instance_variable_set(:@viewingMoves, moves)
      scene.instance_variable_set(:@list_paint, [["#{tags[2]}100% Macho", 34, 294]])
      assert_equal "SpeciesSP1. #{t(:pdx_list_page, :n => 1, :tot => 2)}. 100% Macho",
                   cell_said(scene, 0, 0, 1, FAMILY, cursor).first.first, cursor.inspect
    end
  end

  test "a move's species list says its heading first, and again only when it changes" do
    scene = opened_list
    scene.instance_variable_set(:@list_head, "Especies que conocen el movimiento:")
    assert_match(/\AEspecies que conocen el movimiento: SpeciesSP1/, cell_said(scene, 0, 0).first.first)
    assert_match(/\ASpeciesSP2/, cell_said(scene, 1, 0).first.first)
    scene.instance_variable_set(:@list_head, "Especies compatibles que conocen este movimiento:")
    assert_match(/\AEspecies compatibles que conocen este movimiento: SpeciesSP1/, cell_said(scene, 0, 0).first.first)
  end

  private

  def t(key, args = {})
    PokeAccess::I18n.t(key, args)
  end

  # Pikachu's data page as said in brief, medium and full.
  def pikachu_data_lines
    medium = "Pikachu. #{t(:pdx_type, :t => 'TypeELECTRIC')}. #{t(:pdx_ability, :a => 'AbilitySTATIC')}"
    stats = t(:pdx_stats, :hp => 35, :atk => 55, :def => 40, :spa => 50, :spd => 50, :spe => 90)
    ["Pikachu", medium, "#{medium}. #{stats}"]
  end

  # The ability or item sub-list's paint as PaintCapture pairs with index focused: up to three rows of mark and
  # name, the counter beneath while the focus is not on the way back.
  def painted(list, marks, index)
    scene = PokemonPokedexInfo_Scene.new
    scene.instance_variable_set(:@list_marks, marks)
    PokeAccess::PaintCapture.arm(:spec_list)
    scene.paint_data_list(list, index, list.first.to_s =~ /BERRY/ ? :item : :ability)
    PokeAccess::PaintCapture.take_pairs(:spec_list)
  end

  # What drawing a section whose box paints the paragraphs ([text, x, y]) and the hint rows says.
  def notes_said(section, paragraphs, hints = nil)
    scene = PokemonPokedexInfo_Scene.new
    scene.instance_variable_set(:@notes_paint, paragraphs)
    scene.instance_variable_set(:@notes_hints, hints)
    scene.pbDrawDataNotes(section)
    SpeakCapture.log.dup
  end

  # A data page with a family list just opened, the evolution method painted beneath each cell.
  def opened_list
    scene = PokemonPokedexInfo_Scene.new
    scene.instance_variable_set(:@list_paint, METHOD_BOX)
    scene.pbChooseSpeciesDataList
    scene
  end

  # What drawing the list's cell index on page (of maxpage + 1) says.
  def cell_said(scene, index, page, maxpage = 1, list = FAMILY, cursor = :family)
    SpeakCapture.clear
    scene.pbDrawSpeciesDataList(list, index, page, maxpage, cursor)
    SpeakCapture.log.dup
  end

  # Runs the block with GameData::Species answering the Return cell as the game does: try_get finds nothing, get
  # raises.
  def with_return_cell
    k = GameData::Species.singleton_class
    had_try = k.method_defined?(:try_get)
    try_get = had_try ? k.instance_method(:try_get) : nil
    get = k.instance_method(:get)
    k.send(:define_method, :try_get) { |i| i == :RETURN ? nil : new(i) }
    k.send(:define_method, :get) { |i| raise ArgumentError, "no species #{i}" if i == :RETURN; new(i) }
    yield
  ensure
    k.send(:define_method, :get, get)
    had_try ? k.send(:define_method, :try_get, try_get) : k.send(:remove_method, :try_get)
  end

  # Runs the block with each ability answering a full description ("full" and its id), as v21 abilities do.
  def with_ability_descriptions
    GameData::Ability.send(:define_method, :full_description) { "full#{@i}" }
    yield
  ensure
    GameData::Ability.send(:remove_method, :full_description)
  end
end
