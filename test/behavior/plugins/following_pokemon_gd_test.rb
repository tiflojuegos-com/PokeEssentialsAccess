# Following Pokemon EX's keys (plugins/following_pokemon.rb): the follower sent out or back and the party turned round, on
# the map and with nothing but a sprite to show it, and the balloon it shows when talked to.

# The plugin's module: toggle, refresh and talk as it defines them, the key calling toggle with no argument, a talk
# playing the animation and saying the line a test hands it.
module FollowingPkmn
  ANIMATION_COME_OUT = 30
  ANIMATION_EMOTE_HEART = 32
  ANIMATION_EMOTE_ELIPSES = 36
  class << self
    attr_accessor :out
    def active?; @out; end
    def get_pokemon; $player.party[0]; end
    def toggle(forced = nil, anim = nil); @out = forced.nil? ? !@out : forced; refresh(anim); end
    def toggle_off; toggle(false); end
    def refresh(_anim = false); end
    def animation(_id = nil); end
    def talk(id = nil, line = nil)
      animation(id)
      PokeAccess.say_dialogue(line) if line
      true
    end
  end
end

verbose, $VERBOSE = $VERBOSE, nil
eval(File.read(File.join(Harness::ROOT, "plugins", "following_pokemon.rb")), TOPLEVEL_BINDING,
     File.join(Harness::ROOT, "plugins", "following_pokemon.rb"))
$VERBOSE = verbose

class FollowingPokemonGdTest < PokeAccessTest
  def setup
    super
    @player = $player
    $player = Struct.new(:party).new([Poke.build(:name => "Chispa"), Poke.build(:name => "Muk")])
    FollowingPkmn.out = true
    FollowingPkmn.refresh
    SpeakCapture.clear
  end

  def teardown
    $player = @player
    super
  end

  test "the key's toggle says who goes in and comes out" do
    2.times { FollowingPkmn.toggle }
    assert_equal [[t(:folp_in, :name => "Chispa"), true], [t(:folp_out, :name => "Chispa"), true]], SpeakCapture.log
  end

  test "a copy with no method for its follower names the first able one of the party" do
    chispa = $player.party[0]
    $player.define_singleton_method(:first_able_pokemon) { chispa }
    older = FollowingPkmn.singleton_class
    older.send(:alias_method, :kept_get_pokemon, :get_pokemon)
    older.send(:undef_method, :get_pokemon)
    FollowingPkmn.toggle
    assert_equal [[t(:folp_in, :name => "Chispa"), true]], SpeakCapture.log
  ensure
    older.send(:alias_method, :get_pokemon, :kept_get_pokemon)
  end

  test "a scene that hides the follower is silent, and so is a toggle that shows nothing" do
    FollowingPkmn.toggle_off
    FollowingPkmn.toggle_off
    assert_nothing_spoken "a scene's own toggle"
  end

  test "the party turned round on the map says who leads it now" do
    $player.party.push($player.party.shift)
    FollowingPkmn.refresh(true)
    FollowingPkmn.refresh(true)
    assert_equal [[t(:folp_lead, :name => "Muk"), true]], SpeakCapture.log
  end

  test "a party changed in a menu, whose follower is drawn again with no animation, is left to the menu" do
    $player.party.push($player.party.shift)
    FollowingPkmn.refresh(false)
    FollowingPkmn.toggle
    assert_equal [[t(:folp_in, :name => "Muk"), true]], SpeakCapture.log
  end

  test "the balloon a talk shows leads the line it says, and an animation that is no balloon does not" do
    assert FollowingPkmn.talk(32, "Chispa se sonrojó."), "the plugin's own answer goes back"
    FollowingPkmn.talk(30, "Chispa salta.")
    assert_equal ["#{t(:folp_emote_heart)}: Chispa se sonrojó.", "Chispa salta."], SpeakCapture.lines
  end

  test "a balloon with no line after it, or shown by an event, leads nothing said later" do
    FollowingPkmn.talk(36)
    FollowingPkmn.animation(32)
    PokeAccess.say_dialogue("Hola.")
    assert_equal ["Hola."], SpeakCapture.lines
  end

  private

  def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end
end
