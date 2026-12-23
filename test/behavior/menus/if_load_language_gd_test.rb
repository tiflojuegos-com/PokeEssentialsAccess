# Infinite Fusion's load screen (games/infinitefusion_common/load_language.rb): the language icon over Continue, reached
# with up, is said as it is chosen, and going back down has the list say Continue again though its cursor never moved.

# The scene, reduced to the icon's two methods: one chooses it, the other takes the key that leaves it or not.
class PokemonLoad_Scene
  def pbEnterLanguageOption(_continue); @language_option_selected = true; end

  def pbUpdateLanguageOption(_continue, _commands)
    @language_option_selected = false if @leaving
    nil
  end
end

class IfLoadLanguageGdTest < PokeAccessTest
  PATH = File.join(Harness::ROOT, "games", "infinitefusion_common", "load_language.rb")

  # Evaluates the profile file once, as boot does, its hooks bound to the stand-in above.
  def self.load_profile
    eval(Harness.source(PATH), TOPLEVEL_BINDING, PATH)
  end
  load_profile

  test "the icon is said as up chooses it" do
    scene.pbEnterLanguageOption(0)
    assert_equal [[PokeAccess::I18n.t(:if_load_language), true]], SpeakCapture.log
  end

  test "the list says its row again only once the icon is left" do
    s = scene
    s.pbEnterLanguageOption(0)
    PokeAccess::Cursor.store(@list, :cmd_focus, [0, nil, nil])
    s.pbUpdateLanguageOption(0, [])
    refute PokeAccess::Cursor.pending?(@list, :cmd_focus)
    s.instance_variable_set(:@leaving, true)
    s.pbUpdateLanguageOption(0, [])
    assert PokeAccess::Cursor.pending?(@list, :cmd_focus)
  end

  private

  def scene
    @list = Object.new
    s = PokemonLoad_Scene.new
    s.instance_variable_set(:@sprites, { "cmdwindow" => @list })
    s
  end
end
