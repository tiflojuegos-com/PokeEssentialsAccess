# The census of the test files (test/static/build_reader_census.rb) is written with no script dumps at hand, as on a
# machine that has none, where a new test could not be added otherwise.
require "fileutils"
require "open3"
require "rbconfig"
require "tmpdir"

class TestCensusTest < PokeAccessTest
  HERE = File.expand_path(File.dirname(__FILE__))

  test "the builder writes the test census before it stops for want of dumps" do
    Dir.mktmpdir do |root|
      static = File.join(root, "test", "static")
      unit = File.join(root, "test", "unit")
      FileUtils.mkdir_p([static, unit])
      %w[build_reader_census reader_sites pinned_sources imports].each { |f| FileUtils.cp(File.join(HERE, "#{f}.rb"), static) }
      File.write(File.join(unit, "probe_test.rb"), "")
      out, status = Open3.capture2e(RbConfig.ruby, File.join(static, "build_reader_census.rb"), File.join(root, "none"))
      refute status.success?, "no dumps, the other censuses cannot be built"
      assert_includes out, "dumps folder not found"
      assert_equal ["unit/probe_test.rb"], File.readlines(File.join(static, "test_census.txt"), :chomp => true).drop(1)
    end
  end
end
