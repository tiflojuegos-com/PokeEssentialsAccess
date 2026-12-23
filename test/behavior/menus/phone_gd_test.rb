# The modern phone (core/field/phone.rb): the crossed-out signal icon as it opens, and moving a contact with Action,
# whose name turns red and trades places with each contact the cursor passes.
class PhoneGdTest < PokeAccessTest
  Icon = Struct.new(:name)

  test "a phone with no signal says so as it opens, and one with signal says nothing" do
    { "Graphics/UI/Phone/icon_nosignal" => [t(:phone_no_signal)], "Graphics/UI/Phone/icon_signal" => [] }.each do |icon, said|
      scene = PokemonPhone_Scene.new
      scene.sprites["signal"] = Icon.new(icon)
      SpeakCapture.clear
      scene.pbStartScene
      assert_equal said, SpeakCapture.lines, icon
      scene.pbEndScene
    end
  end

  test "a phone with no signal icon says nothing of it" do
    scene = PokemonPhone_Scene.new
    SpeakCapture.clear
    scene.pbStartScene
    assert_nothing_spoken
    scene.pbEndScene
  end

  test "moving a contact says it with its place, never the one it passes, and its plain row once put down" do
    scene, list = open_list(%w[Ann Bob Cid])
    list.switching = true
    assert_equal ["Ann, #{t(:bag_moving)}, #{place(1)}"], said_by(list)
    list.index = 1
    assert_equal [], said_by(list)
    SpeakCapture.clear
    scene.rows = %w[Bob Ann Cid]
    scene.pbRefreshList
    assert_equal [["Ann, #{t(:bag_moving)}, #{place(2)}", true]], SpeakCapture.log
    assert_equal [], said_by(list)
    list.switching = false
    assert_equal ["Ann"], said_by(list)
  end

  test "a move called off says the row the cursor goes back to" do
    scene, list = open_list(%w[Ann Bob Cid])
    list.switching = true
    said_by(list)
    list.index = 1
    said_by(list)
    scene.rows = %w[Bob Ann Cid]
    scene.pbRefreshList
    list.index = 0
    list.switching = false
    scene.rows = %w[Ann Bob Cid]
    SpeakCapture.clear
    scene.pbRefreshList
    assert_nothing_spoken
    assert_equal ["Ann"], said_by(list)
  end

  private

  def t(key, vars = {}); PokeAccess::I18n.t(key, vars); end
  def place(i); t(:list_pos, :i => i, :n => 3); end

  # An open phone and its contact list, its first row already read.
  def open_list(names)
    scene = PokemonPhone_Scene.new
    list = scene.sprites["list"] = Window_PhoneList.new(names.dup)
    list.active = true
    list.index = 0
    scene.rows = names
    said_by(list)
    [scene, list]
  end

  def said_by(list)
    SpeakCapture.clear
    list.update
    SpeakCapture.lines
  end
end
