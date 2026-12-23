# What a test file evaluates of a profile or a plugin (Isolation, with_files) is in force for its own classes alone: the
# overrides, the hooks' bodies and wrappers, the rules, settings, constants and modules it adds are gone after them, and
# a function of the game the test itself took away stays away.
class IsolationTest < PokeAccessTest
  # A game's scene, hooked under its name by the evaluated text.
  class Scene
    def pbStart; :started; end
  end

  # What a profile and its reader do as they load, one of each kind.
  PROFILE = <<-'RUBY'
    module PokeAccess
      module IsolationReader
        def self.word; "reader"; end
        def self.uses; @uses = @uses.to_i + 1; end
      end
      def BattleScene.isolation_probe; :added; end
      Locator.register_rule(:name) { |_ev| "probe" }
      FieldMoves::ISOLATION_PROBE = 1
      Config.money_label = "ISO"
      Config.key_hint_letters["Q"] = :a
    end
    PokeAccess::Game.define("isolation") do
      override("PokeAccess::BattleScene", :fight_category) { |_mod, _original, _args| :overridden }
    end
    PokeAccess::Hooks.after_hook("IsolationScene", :pbStart) { |_scene, _r, _a| PokeAccess.speak("hooked", false) }
  RUBY

  test "undoes what a profile's file declared, whatever it declared" do
    before = state
    seen = Isolation.within do
      evaluate
      state
    end
    assert_equal [false] * before.length, seen.zip(before).map { |now, was| now == was }, "in force inside"
    assert_equal before, state, "gone after"
  end

  test "takes a hook's body away with it, and the wrapper it put on the game's class" do
    said = Isolation.within do
      evaluate
      Scene.new.pbStart
      SpeakCapture.lines.dup
    end
    SpeakCapture.clear
    assert_equal [["hooked"], :started, []], [said, Scene.new.pbStart, SpeakCapture.lines]
    refute chained?
  end

  test "keeps what a test file changed for the classes it defines, and takes it away between them" do
    klass = nil
    before = state
    Isolation.load_file do
      evaluate
      klass = Class.new(PokeAccessTest)
    end
    between = state
    during = Isolation.run_class(klass) { [state, PokeAccess::IsolationReader.word] }
    assert_equal [before, "reader", before], [between, during[1], state]
    assert_equal [false] * before.length, during[0].zip(before).map { |now, was| now == was }
  ensure
    Minitest::Runnable.runnables.delete(klass)
  end

  test "evaluates a file once for a class, and puts it in force again as it was each time a test asks" do
    loads = 0
    load = lambda { loads += 1; evaluate }
    seen = Isolation.within do
      (0..1).map do
        PokeAccess::Config.key_hint_letters = {}
        Isolation.within_change(:probe, load) do
          [PokeAccess::BattleScene.fight_category(nil, nil), PokeAccess::Config.key_hint_letters,
           PokeAccess::IsolationReader.uses]
        end
      end
    end
    assert_equal [1, [[:overridden, { "Q" => :a }, 1]] * 2], [loads, seen]
  end

  test "leaves away a function of the game a test took away after a hook wrapped it" do
    Isolation.within do
      evaluate
      Scene.send(:remove_method, :pbStart)
    end
    refute Scene.method_defined?(:pbStart)
  ensure
    Scene.send(:define_method, :pbStart) { :started }
  end

  test "a stand-in holds the game's name for the block alone, and one that extends the game's class keeps its hooks" do
    prior = Class.new { def pbStart; :prior; end }
    Object.const_set(:IsolationScene, prior)
    Isolation.within do
      hooks.after_hook("IsolationScene", :pbStart) { |_scene, _r, _a| nil }
      bound = [Scene, Class.new(prior)].map do |k|
        Harness.named(:IsolationScene => k) { [IsolationScene.equal?(k), chained?] }
      end
      assert_equal [[true, false], [true, true]], bound
      assert_equal [true, true], [IsolationScene.equal?(prior), chained?]
    end
  ensure
    Object.send(:remove_const, :IsolationScene)
  end

  private

  def hooks; PokeAccess::Hooks; end

  # Whether a hook is bound to the scene's name.
  def chained?; hooks.instance_variable_get(:@chains).key?("IsolationScene#pbStart"); end

  # Evaluates PROFILE over Scene, under the name its hook takes.
  def evaluate
    Harness.named(:IsolationScene => Scene) { eval(PROFILE, TOPLEVEL_BINDING, "isolation probe") }
  end

  # What PROFILE changes: the profiles, the override, the rules, a module's constant, two settings, the module and
  # the method added.
  def state
    config = PokeAccess::Config
    [PokeAccess::Game.profiles.dup, PokeAccess::BattleScene.method(:fight_category).unbind,
     PokeAccess::Locator.instance_variable_get(:@rules)[:name].length,
     PokeAccess::FieldMoves.const_defined?(:ISOLATION_PROBE, false), config.money_label, config.key_hint_letters["Q"],
     PokeAccess.const_defined?(:IsolationReader, false), PokeAccess::BattleScene.respond_to?(:isolation_probe),
     hooks.overrides.length]
  end
end
