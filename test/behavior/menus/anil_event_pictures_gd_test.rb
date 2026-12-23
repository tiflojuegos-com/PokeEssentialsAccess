# Anil's event pictures no message describes (games/anil/event_pictures.rb): the credits painted as text and the
# drawings of four scenes, queued as they come up. Gamedata pass.
class AnilEventPicturesGdTest < PokeAccessTest
  test "two credits that share the screen are both said, queued, as they are painted" do
    %w[cred5 cred6].each { |name| PokeAccess::PictureCues.on_picture(name, [name]) }
    assert_equal [["Creado por EricLostie. En colaboración con Skyflyer y DPertierra", false],
                  ["¡Muchas gracias por jugar!", false]], SpeakCapture.log
  end

  test "the drawing of a scene is described only while descriptions are said, a credit's painted text always" do
    said = vb_levels do
      SpeakCapture.clear
      %w[escena_cubone cred6].each { |name| PokeAccess::PictureCues.on_picture(name, [name]) }
      SpeakCapture.log.map { |line| line[0] }
    end
    credit = "¡Muchas gracias por jugar!"
    assert_equal [[credit], [credit], [PokeAccess::I18n.t(:anil_pic_marowak), credit]], said
  end

  test "a backdrop says nothing" do
    PokeAccess::PictureCues.on_picture("fondoTorre", ["fondoTorre"])
    assert_nothing_spoken
  end
end
