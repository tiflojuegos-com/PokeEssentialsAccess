# Rejuvenation's videos (games/rejuvenation/videos.rb): each one's text is said as it starts, and stops with a video
# skipped halfway.

# The game's playMovie (Utilities.rb), over at once: the reader's start is put back by the seconds it would have played.
def playMovie(_filename, _skippable = true)
  videos = PokeAccess::RejuvVideos
  videos.instance_variable_set(:@since, videos.instance_variable_get(:@since) - $rejuv_video_plays)
end

class RejuvenationVideosTest < PokeAccessTest
  path = File.join(Harness::ROOT, "games", "rejuvenation", "videos.rb")
  eval(Harness.source(path), TOPLEVEL_BINDING, path)
  V = PokeAccess::RejuvVideos

  test "a video says its text as it starts, queued, a painted ??? as the word for unknown" do
    play("Credits (Rene).ogv", 114)
    assert_equal 1, SpeakCapture.log.length
    line, cut = SpeakCapture.log[0]
    refute cut
    assert line.start_with?("POKéMON REJUVENATION. Made by Janichroma."), line[0, 60]
    assert line.end_with?("ZENOS: It is my story now. I decide what happens next."), line[-60..-1]
    assert line.include?("MELIA: #{t(:pdx_unknown_short)} ZENOS, what are..."), line[-200..-1]
  end

  test "a video with nothing written on it is described" do
    play("CG_....ogv", 36)
    assert_equal [t(:rj_video_rudra)], SpeakCapture.lines
  end

  test "a video not known says nothing" do
    play("Trailer.ogv", 5)
    assert_nothing_spoken
  end

  test "only a video skipped halfway stops its text: one over, or one that did not play, keeps it" do
    assert_equal 1, play("Credits.ogv", 30)
    assert_equal 0, play("Credits.ogv", 236)
    assert_equal 0, play("Credits.ogv", 0)
  end

  private

  def t(key, args = {}); PokeAccess::I18n.t(key, args); end

  # Plays a video for so many seconds and answers how many times it stopped the speech.
  def play(name, seconds)
    stops = 0
    stop = PokeAccess.method(:stop_speech)
    PokeAccess.define_singleton_method(:stop_speech) { stops += 1 }
    $rejuv_video_plays = seconds
    playMovie(name)
    stops
  ensure
    PokeAccess.define_singleton_method(:stop_speech, stop)
  end
end
