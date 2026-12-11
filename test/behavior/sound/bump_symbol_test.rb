# Essentials after 22 plays its bump as pbSEPlay(:bump_into_wall), a Symbol pbSEPlay turns into a file through
# Settings::AUDIO_SE_FILES: the mod knows it for the game's bump, so with game_bump off only one bump sounds.

class BumpSymbolTest < PokeAccessTest
  Feedback = PokeAccess::Sound::Feedback

  test "the bump's own Symbol is the game's bump" do
    with_se_files("Player bump") do
      assert_equal true, Feedback.game_bump?(:bump_into_wall)
    end
  end

  test "the bump's Symbol counts whatever file the game gives it" do
    with_se_files("Choque") do
      assert_equal true, Feedback.game_bump?(:bump_into_wall)
    end
  end

  test "another Symbol counts by the file it stands for" do
    with_se_files("Player bump") do
      assert_equal true, Feedback.game_bump?(:ledge_bump)
      assert_equal false, Feedback.game_bump?(:door_exit)
      assert_equal false, Feedback.game_bump?(:unknown_sound)
    end
  end

  test "a Symbol in an engine with no table is no bump but its own" do
    assert_equal false, defined?(Settings::AUDIO_SE_FILES) ? true : false
    assert_equal false, Feedback.game_bump?(:door_exit)
    assert_equal true, Feedback.game_bump?(:bump_into_wall)
  end

  private

  def with_se_files(bump_file)
    made = !defined?(::Settings)
    Object.const_set(:Settings, Module.new) if made
    ::Settings.const_set(:AUDIO_SE_FILES, { :bump_into_wall => bump_file, :ledge_bump => "Player bump",
                                            :door_exit => "Door exit" })
    yield
  ensure
    ::Settings.send(:remove_const, :AUDIO_SE_FILES)
    Object.send(:remove_const, :Settings) if made
  end
end
