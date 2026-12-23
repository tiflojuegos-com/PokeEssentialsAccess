# Rejuvenation's Rift Dex pages (games/rejuvenation/rift_dex.rb), over a scene that hands the game's reader what its own
# does (RiftDex.rb, ttsRift): the first page is said as it comes up, its types by name, and a written page only where the
# game leaves it to Ctrl with the arrows.
Harness.load_common("rv_common")

# The game's reader as TextToSpeech.rb defines it, which the relay follows.
def tts(text, _interrupt = false); text; end

# The Rift Dex entry, its loop cut down to the update each frame runs.
class Scene_RiftDex_Info
  attr_accessor :index, :page

  def initialize
    @index = 0
    @page = 0
    @riftData = { :species => :CHANDELURE, :form => "Rift Form" }
  end

  def ttsRift(line, interrupt = false)
    first = ["Rift Chandelure. Code: Feris. Shield Count: 2. FIRE and QMARKS type. 1 abilities. ", "HP: 45 %, Attack: 20 %",
             "Ability 1: Phantom. Description: Burns. "]
    tts(@page == 0 ? first[line] : "Page #{@page} of entry #{@index}, made of FIRE.", interrupt)
  end

  def update; end
end

class RejuvenationRiftDexTest < PokeAccessTest
  Cache = Struct.new(:pkmn)
  Mon = Struct.new(:Type1, :Type2)
  TYPES = { :getTypeName => lambda { |ty| { :FIRE => "Fire", :GHOST => "Ghost", :QMARKS => "???" }[ty].to_s } }
  FIRST = "Rift Chandelure. Code: Feris. Shield Count: 2. Fire and %s type. 1 abilities. Ability 1: Phantom. Description: Burns."

  # Evaluates the profile file once, as boot does.
  path = File.join(Harness::ROOT, "games", "rejuvenation", "rift_dex.rb")
  eval(Harness.source(path), TOPLEVEL_BINDING, path)

  test "the first page is said as it comes up, queued behind its position, its types by name" do
    with_rift { |scene| 2.times { scene.update } }
    assert_equal [[first_page, false]], SpeakCapture.log
  end

  test "the info key keeps the first page whole, its stats among it" do
    with_rift { |scene| scene.update }
    assert_equal "#{first_page} HP: 45 %, Attack: 20 %", PokeAccess::Info.info_text
  end

  test "a written page the player turned to is left to the game, which says it, and kept for the info key" do
    with_rift do |scene|
      scene.update
      SpeakCapture.clear
      scene.page = 1
      scene.update
    end
    assert_nothing_spoken
    assert_equal "Page 1 of entry 0, made of FIRE.", PokeAccess::Info.info_text
  end

  test "turning back to the first page says it, cutting the written one off" do
    with_rift do |scene|
      scene.page = 1
      scene.update
      SpeakCapture.clear
      scene.page = 0
      scene.update
    end
    assert_equal [[first_page, true]], SpeakCapture.log
  end

  test "another entry on a written page says its text, which the game leaves unsaid" do
    with_rift do |scene|
      scene.page = 1
      scene.update
      SpeakCapture.clear
      scene.index = 1
      scene.update
    end
    assert_equal [["Page 1 of entry 1, made of FIRE.", false]], SpeakCapture.log
  end

  private

  def first_page; format(FIRST, t(:pdx_unknown_short)); end
  def t(key, args = {}); PokeAccess::I18n.t(key, args); end

  # Runs the block on an entry's scene with the relay of the game's reader on and the entry's types in the cache.
  def with_rift
    relay = PokeAccess::OwnVoiceRV
    was = relay.instance_variable_get(:@active)
    had = $cache
    relay.instance_variable_set(:@active, true)
    relay.follow_tts
    $cache = Cache.new({ [:CHANDELURE, "Rift Form"] => Mon.new(:FIRE, :GHOST) })
    $cache.pkmn.define_singleton_method(:[]) { |*key| fetch(key) }
    GameFunctions.with(TYPES) { yield Scene_RiftDex_Info.new }
  ensure
    relay.instance_variable_set(:@active, was)
    $cache = had
  end
end
