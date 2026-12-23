# Infinite Fusion's alternative sprites page (games/infinitefusion_common/sprites_page.rb): each sprite as which of how
# many, its artist, whether in use or blacklisted, read on arrival, on left and right, on a toggle and in the chooser.

# The Pokedex entry's sprites page, reduced to what the profile hooks: the sprite in use, update_displayed repainting
# the sprite in the middle, which drawPage calls to draw the page, the chooser's loop ending (a pick that closes the entry sets @endscene,
# as select_sprite does) and the toggle that puts the selected sprite in or out of its species' blacklist.
class PokemonPokedexInfo_Scene
  def is_main_sprite
    @selected_index == @in_use
  end

  def update_displayed
    @paint_sprite.call if @paint_sprite
  end

  def pbChooseAlt(_brief = false)
    return if @available.is_a?(Array) && @available.size <= 1
    @selecting_sprites = true
    (@frames || []).each do |frame|
      frame.call(self)
      pbUpdate
    end
    @selecting_blacklist = false
    @selecting_sprites = false
    @endscene = true if @pick_closes
    nil
  end

  def pbUpdate; nil; end

  def toggle_sprite_blacklist
    letters = $PokemonSystem.sprites_blacklist[getSpecies(@species).species]
    letter = @available[@selected_index].alt_letter
    letters.include?(letter) ? letters.delete(letter) : letters.push(letter)
  end
end

class IfSpritesPageGdTest < PokeAccessTest
  PDX = PokeAccess::PokedexInfoV21
  # A sprite as the page keeps it: its alt letter ("" for the base one).
  Sprite = Struct.new(:alt_letter)
  # The game's options, holding the sprites blacklist (alt letters by species number) and whether wild ones are random.
  Options = Struct.new(:sprites_blacklist, :random_sprites)
  # The species data getSpecies gives: its species number.
  SpeciesData = Struct.new(:species)

  Harness.evaluate("games/infinitefusion_common/sprites_page.rb")

  test "page 3 is this page, which the shared entry reader leaves to it" do
    pages = [3, 2, 1].map { |page| PDX.page_id(Object.new, page) }
    assert_equal [:page_other, :page_area, :page_info], pages
  end

  test "arriving on the page reads its sprite: which of how many, the artist painted and that it is in use" do
    scene = entry(["", "a"], 0, ["Artista#1", "Otro"])
    scene.drawPage(3)
    assert_equal [["#{pos(1, 2)}, Artista#1, #{in_use}", true]], SpeakCapture.log
  end

  test "drawing the page keeps its return" do
    assert_equal 3, entry(["", "a"], 0, ["Artista#1"]).drawPage(3)
  end

  test "the page drawn again where it was says the same sprite no more" do
    scene = entry(["", "a"], 0, ["Artista#1"])
    scene.drawPage(3)
    SpeakCapture.clear
    scene.drawPage(3)
    assert_nothing_spoken
  end

  test "a new species on the page reads its sprite again, even the same line" do
    scene = entry(["", "a"], 0, ["Artista#1"])
    scene.drawPage(3)
    SpeakCapture.clear
    scene.instance_variable_set(:@species, 172)
    scene.drawPage(3)
    assert_equal ["#{pos(1, 2)}, Artista#1, #{in_use}"], SpeakCapture.lines
  end

  test "the page the entry was on before is said again on the way back from this one" do
    scene = entry(["", "a"], 0, ["Artista#1"])
    scene.drawPage(1)
    said = SpeakCapture.log.dup
    assert_equal 1, said.length, "the page the entry opened on was said"
    scene.drawPage(3)
    SpeakCapture.clear
    scene.drawPage(1)
    assert_equal said, SpeakCapture.log
  end

  test "leaving the page drops the sprite the info key held" do
    scene = entry(["", "a"], 0, ["Artista#1"])
    scene.drawPage(3)
    scene.drawPage(2)
    assert_nil PokeAccess::Info.info_text
  end

  test "arriving on a page with no sprite to show leaves the info key as it was" do
    scene = entry([], 0, [])
    PokeAccess::Info.set_info(:text, "Ruta 101")
    scene.drawPage(3)
    assert_equal "Ruta 101", PokeAccess::Info.info_text
  end

  test "another page drawn again where it was leaves the info key as it was" do
    scene = entry(["", "a"], 0, ["Artista#1"])
    scene.drawPage(2)
    PokeAccess::Info.set_info(:text, "Ruta 101")
    scene.drawPage(2)
    assert_equal "Ruta 101", PokeAccess::Info.info_text
  end

  test "left and right on the page read the sprite they bring up" do
    scene = entry(["", "a", "b"], 0, ["Artista#1", "Otro"])
    scene.drawPage(3)
    SpeakCapture.clear
    scene.instance_variable_set(:@selected_index, 1)
    scene.update_displayed
    assert_equal [["#{pos(2, 3)}, Otro", true]], SpeakCapture.log
  end

  test "a sprite reads which of how many, its painted artist and, for the one in use, that it is" do
    scene = entry(["", "a", "b"], 1, [])
    { [1, ["Artista#1234"]] => "#{pos(2, 3)}, Artista#1234",
      [0, ["Otro"]] => "#{pos(1, 3)}, Otro, #{in_use}",
      [0, []] => "#{pos(1, 3)}, #{in_use}" }.each do |(selected, painted), line|
      scene.instance_variable_set(:@selected_index, selected)
      assert_equal line, PokeAccess::IFSpritesPage.text(scene, painted), painted.inspect
    end
  end

  test "a sprite at the reading's levels: which one and whether in use, then of how many, then its artist" do
    scene = entry(["", "a", "b"], 0, [])
    rows = vb_levels { PokeAccess::IFSpritesPage.text(scene, ["Otro"]) }
    assert_equal ["#{t(:if_sprite_n, :n => 1)}, #{in_use}", "#{pos(1, 3)}, #{in_use}", "#{pos(1, 3)}, Otro, #{in_use}"],
                 rows
  end

  test "the info key keeps the whole sprite at any level" do
    PokeAccess::Config.verbosity = :brief
    PokeAccess::IFSpritesPage.text(entry(["", "a", "b"], 0, []), ["Otro"])
    assert_equal "#{pos(1, 3)}, Otro, #{in_use}", PokeAccess::Info.info_text
  end

  test "a page that cannot tell which sprite is in use marks none" do
    scene = Object.new
    scene.instance_variable_set(:@available, [Sprite.new(""), Sprite.new("a")])
    scene.instance_variable_set(:@selected_index, 0)
    assert_equal "#{pos(1, 2)}, Otro", PokeAccess::IFSpritesPage.text(scene, ["Otro"])
  end

  test "a page with no sprite to show has no line" do
    [[[], 0], [nil, 0], [["", "a"], nil]].each do |list, selected|
      scene = PokemonPokedexInfo_Scene.new
      scene.instance_variable_set(:@available, list)
      scene.instance_variable_set(:@selected_index, selected)
      assert_nil PokeAccess::IFSpritesPage.text(scene, ["Otro"]), [list, selected].inspect
    end
  end

  test "while the chooser is on the blacklist, a sprite says whether it is in or out of the random pick" do
    scene = entry(["", "a"], 1, [])
    choosing_blacklist(scene)
    with_blacklist(["a"]) do
      assert_equal "#{pos(2, 2)}, #{t(:if_sprite_excluded)}", PokeAccess::IFSpritesPage.text(scene, [])
      scene.instance_variable_set(:@selected_index, 0)
      assert_equal "#{pos(1, 2)}, #{in_use}, #{t(:if_sprite_allowed)}", PokeAccess::IFSpritesPage.text(scene, [])
      scene.instance_variable_set(:@species, 172)
      assert_equal "#{pos(1, 2)}, #{in_use}, #{t(:if_sprite_allowed)}", PokeAccess::IFSpritesPage.text(scene, []), "another"
    end
  end

  test "outside the blacklist, or with random sprites off, no icon is drawn and nothing is said of it" do
    scene = entry(["", "a"], 1, [])
    assert_equal pos(2, 2), with_blacklist(["a"]) { PokeAccess::IFSpritesPage.text(scene, []) }, "the page"
    scene.instance_variable_set(:@selecting_blacklist, true)
    assert_equal pos(2, 2), with_blacklist(["a"]) { PokeAccess::IFSpritesPage.text(scene, []) }, "not choosing yet"
    choosing_blacklist(scene)
    assert_equal pos(2, 2), with_blacklist(["a"], false) { PokeAccess::IFSpritesPage.text(scene, []) }, "not random"
    assert_equal pos(2, 2), PokeAccess::IFSpritesPage.text(scene, []), "no options"
  end

  test "the blacklist toggle says the state the sprite's icon now shows" do
    scene = entry(["", "a"], 1, [])
    with_blacklist([]) do
      scene.toggle_sprite_blacklist
      scene.toggle_sprite_blacklist
    end
    assert_equal [[t(:if_sprite_excluded), true], [t(:if_sprite_allowed), true]], SpeakCapture.log
  end

  test "a toggle with no sprite selected says nothing" do
    [[[], 0], [["", "a"], 2], [["", "a"], nil]].each do |list, selected|
      scene = PokemonPokedexInfo_Scene.new
      scene.instance_variable_set(:@available, list)
      scene.instance_variable_set(:@selected_index, selected)
      PokeAccess::IFSpritesPage.toggled(scene)
    end
    assert_nothing_spoken
  end

  test "the sprite chooser says that left and right now change the sprite, and on leaving that the entry is back" do
    PokemonPokedexInfo_Scene.new.pbChooseAlt
    assert_equal [[t(:if_sprite_choosing), true], [t(:if_sprite_chosen), false]], SpeakCapture.log
  end

  test "the chooser opened on the blacklist says so with the state of its sprite, and the change as up leaves it" do
    scene = entry(["", "a"], 1, [])
    scene.instance_variable_set(:@selecting_blacklist, true)
    leave = lambda { |s| s.instance_variable_set(:@selecting_blacklist, false) }
    scene.instance_variable_set(:@frames, [lambda { |_s| nil }, leave, lambda { |_s| nil }])
    with_blacklist(["a"]) { scene.pbChooseAlt }
    assert_equal [[t(:if_sprite_blacklist), true], [t(:if_sprite_excluded), false], [t(:if_sprite_choosing), true],
                  [t(:if_sprite_chosen), false]], SpeakCapture.log
    SpeakCapture.clear
    scene.pbUpdate
    assert_nothing_spoken
  end

  test "the page drawn again as the chooser closes does not cut that the entry is back, the blacklist's state gone" do
    scene = entry(["", "a"], 0, ["Artista#1", "Otro"])
    scene.drawPage(3)
    scene.instance_variable_set(:@selecting_blacklist, true)
    right = lambda { |s| s.instance_variable_set(:@selected_index, 1); s.update_displayed }
    scene.instance_variable_set(:@frames, [right])
    SpeakCapture.clear
    with_blacklist(["a"]) do
      scene.pbChooseAlt
      scene.drawPage(3)
    end
    assert_equal [t(:if_sprite_chosen), false], SpeakCapture.log.last
    assert_equal "#{pos(2, 2)}, Otro, #{t(:if_sprite_excluded)}", SpeakCapture.log[-2][0]
    assert_equal "#{pos(2, 2)}, Otro", PokeAccess::Info.info_text
  end

  test "a Pokemon with a single sprite opens no chooser, which the game only buzzes at" do
    entry([""], 0, []).pbChooseAlt
    assert_nothing_spoken
  end

  test "a pick that closes the whole entry leaves no entry to go back to" do
    scene = PokemonPokedexInfo_Scene.new
    scene.instance_variable_set(:@pick_closes, true)
    scene.pbChooseAlt
    assert_equal [[t(:if_sprite_choosing), true]], SpeakCapture.log
  end

  private

  def t(key, vars = {})
    PokeAccess::I18n.t(key, vars)
  end

  # "Sprite n of m", as the line leads.
  def pos(n, m)
    t(:if_sprite_pos, :n => n, :m => m)
  end

  def in_use
    t(:if_sprite_main)
  end

  # Pikachu's entry on the sprites page: its sprites by alt letter, the one selected, the first in use, and the artist
  # the page paints for each (none past the list, as for a generated sprite).
  def entry(letters, selected, artists)
    scene = PokemonPokedexInfo_Scene.new
    scene.instance_variable_set(:@species, 25)
    scene.instance_variable_set(:@available, letters.map { |l| Sprite.new(l) })
    scene.instance_variable_set(:@selected_index, selected)
    scene.instance_variable_set(:@in_use, 0)
    scene.instance_variable_set(:@paint, lambda { scene.update_displayed })
    scene.instance_variable_set(:@paint_sprite, lambda do
      artist = artists[scene.instance_variable_get(:@selected_index)]
      pbDrawTextPositions(nil, [[artist, 181, 324, 0, nil, nil]]) if artist
    end)
    scene
  end

  # Puts the entry in the chooser, on the blacklist.
  def choosing_blacklist(scene)
    scene.instance_variable_set(:@selecting_blacklist, true)
    scene.instance_variable_set(:@selecting_sprites, true)
  end

  # Runs the block with Pikachu's (species 25) blacklist holding letters: the game's options and its getSpecies, both
  # taken back afterwards.
  def with_blacklist(letters, random = true)
    was = $PokemonSystem
    $PokemonSystem = Options.new({ 25 => letters }, random)
    GameFunctions.with(:getSpecies => lambda { |species| SpeciesData.new(species == 25 ? 25 : nil) }) { yield }
  ensure
    $PokemonSystem = was
  end
end
