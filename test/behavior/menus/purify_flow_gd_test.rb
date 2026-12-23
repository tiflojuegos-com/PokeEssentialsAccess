# The Purify Chamber's flow gauge, painted out of 6 up to Essentials 19 and out of 7 from 20 on.
class PurifyFlowGdTest < PokeAccessTest
  test "the flow gauge fills to six up to v19 and to seven from v20 on" do
    engine = PokeAccess::Engine
    held = engine.method(:version)
    seen = [18.0, 19.1, 20.1, 21.1].map do |version|
      engine.define_singleton_method(:version) { version }
      PokeAccess::PurifyChamber.max_flow
    end
    assert_equal [6, 6, 7, 7], seen
  ensure
    engine.define_singleton_method(:version, held)
  end
end
