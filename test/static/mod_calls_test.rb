# Every call the mod makes to a module method of its own names one that exists and gives it as many arguments as it takes,
# and every override of one stands for a method that exists, reads no argument it lacks and calls the original as it is
# called: a wrong one raises where a rescue hides it, or binds nothing.
require File.expand_path("mod_index", File.dirname(__FILE__))

class ModCallsTest < PokeAccessTest
  CORE = ["core/a.rb", "module PokeAccess\n  module Loc\n    def self.said(ev, cut = true); end\n    class Row; end\n  end\nend\n"].freeze

  test "every call and override of a method of the mod fits it" do
    index = ModIndex.new(ModIndex.sources("core", "plugins", "games"))
    calls, count = index.bad_calls
    assert_operator count, :>, 20_000, "the scan read the mod's calls"
    assert_equal [], calls
    overrides, count = index.bad_overrides
    assert_operator count, :>, 400, "the scan read the overrides"
    assert_equal [], overrides
  end

  test "reports a call to no method, one with too many or too few arguments, by an alias and by a local too" do
    use = "module PokeAccess\n  module Use\n    L = PokeAccess::Loc\n    def self.a\n      Loc.sayd(1)\n      L.said\n" \
          "      loc = PokeAccess::Loc\n      loc.said(1, 2, 3)\n      Loc.said(1, false)\n      Loc::Row.new\n      Loc.said(*list)\n    end\n  end\nend\n"
    bad, count = ModIndex.new([CORE, ["plugins/b.rb", use]]).bad_calls
    assert_equal ["plugins/b.rb:5 PokeAccess::Loc.sayd (no such method)", "plugins/b.rb:6 PokeAccess::Loc.said (given 0, takes 1..2)",
                  "plugins/b.rb:8 PokeAccess::Loc.said (given 3, takes 1..2)"], bad
    assert_equal 6, count
  end

  test "reports an override of no method, one that reads past the arguments and one that calls the original with others" do
    use = "PokeAccess::Game.define(\"x\") do\n  override(\"PokeAccess::Loc\", :sayd) { |_r, original, args| original.call }\n" \
          "  override(\"PokeAccess::Loc\", :said) { |_r, original, args| args[2] || original.call(1, 2, 3) }\n" \
          "  override(\"PokeAccess::Loc\", :said) { |_r, original, args| args[1] ? original.call : original.call(args[0]) }\n" \
          "  override(\"Scene_Map\", :update) { |_s, original, args| args[7] }\nend\n"
    bad, count = ModIndex.new([CORE, ["games/x/c.rb", use]]).bad_overrides
    assert_equal ["games/x/c.rb:2 PokeAccess::Loc.sayd (no such method)", "games/x/c.rb:3 PokeAccess::Loc.said (reads args[2], takes 1..2)",
                  "games/x/c.rb:3 PokeAccess::Loc.said (original called with 3, takes 1..2)"], bad
    assert_equal 3, count
  end
end
