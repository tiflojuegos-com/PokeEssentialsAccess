# The Character Customization (plugins/character_customization.rb) over a stand-in for its scene: the list the keys pass
# to says its focused row, though it stands where it was left, and a garment put on is said as worn.

# A command list of the scene's, whose update runs the row reader the mod hooks on Window_DrawableCommand's.
class CustomizationList
  attr_accessor :index

  def initialize(commands)
    @commands = commands
    @index = 0
  end

  def active; true; end
  def update; PokeAccess::Menus.read_focus(self); end
end

# The scene as Solar Light ships it: update is its loop, here one pass for each key of the script it is given. It
# updates only the list in use (@firstSelection, the body parts on the left), and accept goes to the clothes on their
# first row, puts the focused one on or, on the last row, goes back, as the back key does, which on the left asks whether to
# leave, answered No here.
class CharacterCustomizationScene
  attr_reader :worn

  def initialize(keys)
    @keys = keys
    @firstSelection = true
    @sprites = { "cmdwindow" => CustomizationList.new(%w[Headgear Head]) }
    @list = %w[Blue Brown Back]
    @cmdwindow2 = CustomizationList.new(@list)
    @cmdwindow2.index = -1
    @worn = []
    update
  end

  def update
    @keys.each do |key|
      PokeAccess::Frame.run_pollers
      window = @firstSelection ? @sprites["cmdwindow"] : @cmdwindow2
      window.index += 1 if key == :down
      window.update
      accept if key == :accept
      next unless key == :back
      @firstSelection ? finished? : leave
    end
  end

  def accept
    if @firstSelection
      @cmdwindow2.index = 0
      @firstSelection = false
    elsif @cmdwindow2.index == @list.length - 1
      leave
    else
      changeClothes
    end
  end

  def leave
    @cmdwindow2.index = -1
    @cmdwindow2.update
    @firstSelection = true
  end

  def finished?
    PokeAccess.speak("Have you finished?", true)
    Kernel.pbConfirmMessage("Have you finished?")
  end

  def changeClothes; @worn.push(@list[@cmdwindow2.index]); end
end

customization = File.join(Harness::ROOT, "plugins", "character_customization.rb")
eval(Harness.source(customization), TOPLEVEL_BINDING, customization)

class CharacterCustomizationTest < PokeAccessTest
  test "the body parts are read by the list itself, the first as the scene opens" do
    CharacterCustomizationScene.new([nil, :down, nil])
    assert_equal [["Headgear", false], ["Head", true]], SpeakCapture.log
  end

  test "each pass from one list to the other says the row it lands on once, the first garment again on a second visit" do
    CharacterCustomizationScene.new([:accept, nil, :back, nil, :accept, nil])
    assert_equal [["Headgear", false], ["Blue", true], ["Headgear", true], ["Blue", true]], SpeakCapture.log
  end

  test "the last row of the clothes goes back to the body part they were for" do
    CharacterCustomizationScene.new([:accept, :down, :down, :accept, nil])
    assert_equal %w[Blue Brown Back Headgear], SpeakCapture.lines.last(4)
  end

  test "a No to leaving says the body part again, queued" do
    CharacterCustomizationScene.new([:down, :back, nil, nil])
    assert_equal [["Have you finished?", true], ["Head", false]], SpeakCapture.log.last(2)
  end

  test "a garment put on is said as worn" do
    scene = CharacterCustomizationScene.new([:accept, :down, :accept, nil])
    assert_equal %w[Brown], scene.worn, "the scene's own changeClothes runs"
    assert_equal ["Brown, #{PokeAccess::I18n.t(:wardrobe_worn)}", true], SpeakCapture.log.last
  end
end
