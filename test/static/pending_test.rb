# The names that wait for the censuses (pending.txt) are told apart by kind, say where they were seen, and leave the file
# once a rebuilt census has them.
require File.expand_path("pending_names", File.dirname(__FILE__))

class PendingTest < PokeAccessTest
  DIR = File.dirname(__FILE__)

  test "every line says what it is and waits still: a census that has it by now lets it go" do
    ivars = File.read(File.join(DIR, "ivar_census.txt"), :encoding => "UTF-8").scan(/^@\S+/).to_h { |n| [n, true] }
    hooks = File.read(File.join(DIR, "arity_census.txt"), :encoding => "UTF-8").scan(/^(\S+#\S+) = /).flatten.to_h { |n| [n, true] }
    left = PendingNames.settled(PendingNames.rows) { |kind, name| (kind == :ivar ? ivars : hooks)[name] }
    assert_equal [], left, "take these lines out of test/static/pending.txt"
  end

  test "reads each kind, leaves comments out, and reports a line with no place and one a census has" do
    rows = PendingNames.parse("# ivar @no = x/a.rb\n\nivar @mine = x/a.rb\nhook A_Scene#pbUpdate = x/b.rb\nivar @lost\nivar @old = x/a.rb\n")
    assert_equal [[:ivar, "@mine", "x/a.rb"], [:hook, "A_Scene#pbUpdate", "x/b.rb"], [nil, "ivar @lost", nil], [:ivar, "@old", "x/a.rb"]], rows
    assert_equal ["ivar @lost", "@old"], PendingNames.settled(rows) { |_kind, name| name == "@old" }
  end
end
