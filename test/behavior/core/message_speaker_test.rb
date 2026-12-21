# The name boxes a profile registers with message_speaker (core/dialogue/dialogue.rb): the first name answered leads
# the message about to be said; with none answering, a head another reader promised stays, and a box that raises
# names nobody.
class MessageSpeakerTest < PokeAccessTest
  test "the first box that answers a name leads the message" do
    with_boxes(lambda { nil }, lambda { "Erika" }, lambda { "Misty" }) { show_message("Hola.") }
    assert_equal ["Erika: Hola."], SpeakCapture.lines
  end

  test "with no box answering, a head another reader promised stays" do
    with_boxes(lambda { "  " }) do
      PokeAccess.before_next_line("Burbuja")
      show_message("Hola.")
    end
    assert_equal ["Burbuja: Hola."], SpeakCapture.lines
  end

  test "a name its message did not take, said again or empty, leads no later line" do
    with_boxes(lambda { $speaker }) do
      $speaker = "Erika"
      show_message("Hola.")
      show_message("Hola.")
      show_message("")
      $speaker = nil
      show_message("Has obtenido una MT.")
    end
    assert_equal ["Erika: Hola.", "Has obtenido una MT."], SpeakCapture.lines
  ensure
    $speaker = nil
  end

  test "a box that raises names nobody, and the next one is asked" do
    with_boxes(lambda { raise "disposed window" }, lambda { "Brock" }) { show_message("Hola.") }
    assert_equal ["Brock: Hola."], SpeakCapture.lines
  end

  private

  # Runs the block with these boxes registered after any already there, which stay alone after.
  def with_boxes(*boxes)
    saved = PokeAccess.message_speakers.dup
    PokeAccess.message_speakers.concat(boxes)
    yield
  ensure
    PokeAccess.message_speakers.replace(saved)
    PokeAccess.before_next_line(nil)
  end

  # A message as the wrapped pbMessageDisplay says it: its speaker asked first, and dropped if the line left it.
  def show_message(text)
    PokeAccess.lead_with_message_speaker
    PokeAccess.say_dialogue(text)
    PokeAccess.drop_message_speaker
  end
end
