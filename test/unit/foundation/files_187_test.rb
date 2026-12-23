require "tmpdir"

# What the player saves, over the file calls of a real Ruby 1.8.7 (RUBY187, or tools/ruby-1.8.7-* beside the repo;
# skipped without one): the data folder with an accent and what an earlier version kept under its misread name, the
# dictionaries and the settings joined with what their files changed, and a file that cannot be written.
class Files187Test < PokeAccessTest
  DRIVER = File.join(Harness::ROOT, "test", "support", "files_187.rb")
  RUBY187 = ENV["RUBY187"] || Dir.glob(File.join(Harness::ROOT, "..", "tools", "ruby-1.8.7-*", "bin", "ruby.exe")).first

  test "keeps what the player saves under Ruby 1.8.7" do
    skip "no Ruby 1.8.7 here" unless RUBY187 && File.file?(RUBY187)
    out = Dir.mktmpdir("pa_187") do |dir|
      env = { "RUBYOPT" => nil, "POKEACCESS_DATA_DIR" => nil }
      IO.popen([env, RUBY187, DRIVER, Harness::ROOT], :chdir => dir, :err => [:child, :out]) { |io| io.read }
    end
    cases = TwoCopies::CASES.map { |row| "#{row[0]}=true" }
    assert_equal ["folder=true", 'brought=["Tienda", true]',
                  'joined=["1:1,1=Mercado", "1:9,9=Mina", "7:4,4=Faro"]',
                  'settings=["bind_x=65", "guide_distance=6", "key_next=88", "language=en", "read_help=false"]',
                  'cut=["1:1,1=Mercado", "1:9,9=Pozo", "7:4,4=Faro"]', 'saved="done"',
                  'unsaved=["dict_not_saved marks.txt", 3]', "export=[4, 4]", "once=[true, false]", *cases,
                  %(two copies' settings=["audio3d_volume=80", "bind_x=70", "language=en"])], out.split("\n")
  end
end
