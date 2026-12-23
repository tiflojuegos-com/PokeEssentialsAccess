# The rewritten entry's data page names the section it draws: the one pbDrawDataNotes is passed, else the page's own
# cursor, as the page itself decides; each of its ten sections by its own name. Gamedata pass.
class DexSectionGdTest < PokeAccessTest
  SECTIONS = { :encounter => :pdx_sec_encounter, :general => :pdx_sec_general, :stats => :pdx_sec_stats,
               :family => :pdx_sec_family, :habitat => :pdx_sec_habitat, :shape => :pdx_sec_shape,
               :egg => :pdx_sec_egg, :item => :pdx_sec_item, :ability => :pdx_sec_ability,
               :moves => :pdx_sec_moves }

  test "the section passed to the draw is the one named, else the cursor's" do
    { nil => :general, :stats => :stats }.each do |passed, drawn|
      scene = PokemonPokedexInfo_Scene.new
      scene.cursor = :general
      SpeakCapture.clear
      passed ? scene.pbDrawDataNotes(passed) : scene.pbDrawDataNotes
      assert_equal [["#{PokeAccess::I18n.t(SECTIONS[drawn])}. Texto de #{drawn}.", true]], SpeakCapture.log,
                   "passed #{passed.inspect}"
    end
  end

  test "each of the ten sections the page draws is said by its own name" do
    SECTIONS.each do |section, key|
      SpeakCapture.clear
      PokemonPokedexInfo_Scene.new.pbDrawDataNotes(section)
      assert_equal ["#{PokeAccess::I18n.t(key)}. Texto de #{section}."], SpeakCapture.lines, section.inspect
    end
  end

  test "leaving the move list says again the section it was opened from" do
    scene = PokemonPokedexInfo_Scene.new
    scene.pbDrawDataNotes(:moves)
    scene.pbChooseMove
    SpeakCapture.clear
    scene.pbDrawDataNotes(:moves)
    assert_equal ["#{PokeAccess::I18n.t(:pdx_sec_moves)}. Texto de moves."], SpeakCapture.lines
  end

  FamilyIcon = Struct.new(:species, :visible, :tone)
  Tone = Struct.new(:red, :green, :blue)

  test "the family names the stages its icons draw, and one never seen as unknown, unless the box does" do
    pichu, pikachu, raichu = [172, 25, 26].map { |id| PokeAccess::Data.species_name(id).to_s }
    unknown = PokeAccess::I18n.t(:pdx_unknown_short)
    { [172, 25, 26] => "#{pichu}, #{pikachu}, #{raichu}. ", [nil, 25, 26] => "#{unknown}, #{pikachu}, #{raichu}. ",
      [:off, 25, 26] => "#{pikachu}, #{raichu}. ", [:off, :off, 26] => "" }.each do |drawn, said|
      SpeakCapture.clear
      family_scene(drawn).pbDrawDataNotes(:family)
      assert_equal ["#{PokeAccess::I18n.t(:pdx_sec_family)}. #{said}Texto de family."], SpeakCapture.lines, drawn.inspect
    end
    assert_nil PokeAccess::PokedexInfoV21.family_icons(family_scene([:off, 25, 26]), "Evolves from #{pikachu}.")
  end

  test "a stage drawn as a black silhouette is said as unknown, and one in its colours by its name" do
    pikachu, raichu = [25, 26].map { |id| PokeAccess::Data.species_name(id).to_s }
    scene = family_scene([172, 25, 26])
    icons = scene.instance_variable_get(:@sprites)
    icons["familyicon2"].tone = Tone.new(-255, -255, -255)
    icons["familyicon1"].tone = Tone.new(0, 0, 0)
    assert_equal "#{PokeAccess::I18n.t(:pdx_unknown_short)}, #{pikachu}, #{raichu}", PokeAccess::PokedexInfoV21.family_icons(scene, "")
  end

  private

  # An entry page drawing the given species as its family's icons, left to right; :off is an icon hidden.
  def family_scene(drawn)
    scene = PokemonPokedexInfo_Scene.new
    icons = {}
    drawn.each_with_index { |sp, i| icons["familyicon#{2 - i}"] = FamilyIcon.new(sp == :off ? nil : sp, sp != :off) }
    scene.instance_variable_set(:@sprites, icons)
    scene
  end
end
