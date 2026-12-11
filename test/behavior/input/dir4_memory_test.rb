# Essentials 22's Input.dir4 remembers its last answer (@@previous_dir4) to zigzag a held diagonal while the player
# walks. The mod reads the held direction every map frame (the bump, the free camera): its reads leave that memory as
# the game's own last read left it.

class Dir4MemoryTest < PokeAccessTest
  Control = PokeAccess::Control
  Feedback = PokeAccess::Sound::Feedback

  test "the held direction reads as the game's dir4 gives it" do
    with_v22_dir4(Input::LEFT) do
      assert_equal Input::LEFT, Control.dir4
    end
  end

  test "reading the held direction leaves the game's last answer alone" do
    with_v22_dir4(Input::LEFT) do
      Input.send(:class_variable_set, :@@previous_dir4, Input::UP)
      Control.dir4
      assert_equal Input::UP, previous
    end
  end

  test "the bump's checks leave the game's last answer alone" do
    with_v22_dir4(Input::LEFT) do
      Input.send(:class_variable_set, :@@previous_dir4, Input::UP)
      Feedback.takes_over?
      Feedback.just_cued?
      assert_equal Input::UP, previous
    end
  end

  test "an engine without that memory reads as before" do
    assert_equal false, Input.class_variable_defined?(:@@previous_dir4)
    assert_equal 0, Control.dir4
  end

  private

  def previous; Input.send(:class_variable_get, :@@previous_dir4); end

  # Essentials 22's dir4 (001_Technical/004_Input.rb) over a direction held, its zigzag left out: it answers the
  # direction and keeps it as its last answer.
  def with_v22_dir4(held)
    name = Input.respond_to?(:dir4__access_orig) ? :dir4__access_orig : :dir4
    orig = Input.method(name)
    Input.send(:class_variable_set, :@@previous_dir4, 0)
    Input.define_singleton_method(name) do |moved_last_frame = false|
      Input.send(:class_variable_set, :@@previous_dir4, held)
      held
    end
    yield
  ensure
    Input.define_singleton_method(name, orig)
    Input.send(:remove_class_variable, :@@previous_dir4)
  end
end
