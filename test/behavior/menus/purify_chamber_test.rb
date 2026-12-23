# The stock Purify Chamber (core/menus/purify_chamber.rb): the list of sets and a set's ring, over a scene that draws and
# reads keys as the game's does. A set holds up to four Pokemon around a Shadow one, which faces one of them; the dots drawn
# from each to the next, and from the centre to the one it faces, run strong or weak.
class PurifyChamberTest < PokeAccessTest
  READER = PokeAccess::PurifyChamber
  Member = Struct.new(:name, :level, :heart_gauge, :max_gauge_size)

  class Ring
    attr_accessor :list, :facing, :shadow, :strong
    def initialize(shadow, list, strong); @shadow = shadow; @list = list; @strong = strong; @facing = 0; end
    def length; @list.length; end
    def tempo; 3; end
    def affinity(i); @strong.include?(i) ? 2 : 1; end
    def shadowAffinity; @strong.include?(:centre) ? 2 : 1; end
  end

  class Chamber
    def self.maximumTempo; 14; end
    def initialize(sets); @sets = sets; end
    def [](i); @sets[i]; end
    def setCount(i); @sets[i].length; end
    def setList(i); @sets[i].list; end
    def getShadow(i); @sets[i].shadow; end
    def chamberFlow(_i); 5; end
    def isPurifiable?(_i); false; end
  end

  class View
    attr_reader :set, :cursor, :heldpkmn
    def initialize(chamber); @chamber = chamber; @set = 0; @cursor = -1; end
    def cursor=(v); @cursor = v; READER.ring_moved(self); end
    def set=(v); @set = v; READER.ring_moved(self); end
    def heldpkmn=(v); @heldpkmn = v; READER.ring_moved(self); end
  end

  class Scene
    def initialize(view); @sprites = { "setview" => view }; end
  end

  def setup
    super
    dark = Member.new("Shuppet", 18, 1000, 4000)
    @full = Ring.new(dark, [Member.new("Machop", 20), Member.new("Abra", 21)], [1, :centre])
    @chamber = Chamber.new([@full, Ring.new(dark, [], []), Ring.new(nil, [], [])])
    @view = View.new(@chamber)
    @scene = Scene.new(@view)
  end

  def teardown
    READER.ring_left
    super
  end

  def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end

  # Opens the first set's detail as pbOpenSetDetail does, and its key loop.
  def open_set
    @view.set = 0
    READER.ring_reset(@scene)
    @view.cursor = 0
    keys
  end

  def keys; READER.ring_opened(@scene); end

  # What a choice changes, between the key loop it ends and the next.
  def choose
    READER.ring_left
    yield
    keys
  end

  test "a set with only its Shadow Pokemon is not said to be empty" do
    line = READER.set_text(@chamber, 1)
    assert line.include?(t(:pchm_shadow, :name => "Shuppet", :level => 18)), line
    refute line.include?(t(:pchm_empty)), line
    assert READER.set_text(@chamber, 2).include?(t(:pchm_empty))
  end

  test "the flow gauge fills to six, as this era paints it" do
    assert READER.set_text(@chamber, 0).include?(t(:pchm_flow, :n => 5, :max => 6))
  end

  test "a set opens on its centre, said once with the one it faces and how the flow runs to it" do
    open_set
    assert_spoken_once(/#{Regexp.escape(t(:pchm_centre, :name => "Shuppet", :level => 18))}/)
    assert_spoken(/#{Regexp.escape(t(:pchm_faces_strong, :name => "Machop"))}/)
  end

  test "a slot says its Pokemon, the flow to the next one and whether the centre's faces it" do
    open_set
    SpeakCapture.clear
    @view.cursor = 1
    assert_spoken_once(/Machop.*#{Regexp.escape(t(:pchm_flow_weak, :name => "Abra"))}.*#{Regexp.escape(t(:pchm_faced))}/)
    SpeakCapture.clear
    @view.cursor = 3
    assert_spoken_once(/Abra.*#{Regexp.escape(t(:pchm_flow_strong, :name => "Machop"))}\z/)
  end

  test "Rotate says the one the centre faces now, and a choice that changes nothing says nothing" do
    open_set
    SpeakCapture.clear
    choose { @view.cursor = 0 }
    assert_nothing_spoken
    choose { @full.facing = 1 }
    assert_spoken_once(/#{Regexp.escape(t(:pchm_faces_strong, :name => "Abra"))}/)
  end

  test "the page keys say the set they turn to and what its centre holds, an empty centre too" do
    open_set
    [1, 2].each do |set|
      SpeakCapture.clear
      choose { @view.set = set }
      assert_spoken_once(/\A#{Regexp.escape(t(:pchm_set, :n => set + 1))}, /)
    end
    assert_spoken(/#{Regexp.escape(t(:pchm_centre_empty))}/)
  end

  test "the Pokemon in hand is said over the slot it is held at" do
    open_set
    SpeakCapture.clear
    choose { @view.heldpkmn = Member.new("Gligar", 22) }
    assert_spoken(/#{Regexp.escape(t(:pchm_held, :name => "Gligar"))}/)
  end

  test "the list of sets redraws the ring without a word of it" do
    open_set
    READER.ring_left
    SpeakCapture.clear
    @view.set = 1
    assert_nothing_spoken
  end
end
