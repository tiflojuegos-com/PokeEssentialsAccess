# Bezier's follower (plugins/bezier_follower.rb): the balloon it shows when talked to leads the line it says.

# The balloons and the functions as Pokemon_Followpoke_Texts and _Bezier define them, the talk playing the balloon and the
# lines a test hands it.
Emo_Happy = 10
Emo_Hate = 12
Emo_sing = 14
$follower_talk = nil

def followAnimation(_id); end

def talk_to_pokemon
  balloon, lines = $follower_talk
  followAnimation(balloon) if balloon
  lines.each { |line| PokeAccess.say_dialogue(line) }
end

verbose, $VERBOSE = $VERBOSE, nil
bezier_follower_path = File.join(Harness::ROOT, "plugins", "bezier_follower.rb")
eval(Harness.source(bezier_follower_path), TOPLEVEL_BINDING, bezier_follower_path)
$VERBOSE = verbose

class BezierFollowerTest < PokeAccessTest
  def heard(balloon, *lines)
    $follower_talk = [balloon, lines]
    SpeakCapture.clear
    talk_to_pokemon
    SpeakCapture.lines
  end

  test "the balloon leads the line it comes before, and only that one" do
    assert_equal ["#{PokeAccess::I18n.t(:folp_emote_music)}: Tararea.", "Baila."], heard(Emo_sing, "Tararea.", "Baila.")
    assert_equal ["#{PokeAccess::I18n.t(:folp_emote_angry)}: Gruñe."], heard(Emo_Hate, "Gruñe.")
  end

  test "another animation leads nothing" do
    assert_equal ["Nada."], heard(99, "Nada.")
  end

  test "a balloon with no line after it is not left for the next talk" do
    assert_equal [], heard(Emo_Happy)
    assert_equal ["Hola."], heard(nil, "Hola.")
  end
end
