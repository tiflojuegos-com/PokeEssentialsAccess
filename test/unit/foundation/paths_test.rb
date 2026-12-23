require "tmpdir"
require "fileutils"

# PokeAccess::Paths: the per-game data folder mkxp-z names in UTF-8, in the bytes Ruby 1.8's file calls take (native),
# and what an earlier version saved under the name those bytes made, brought over to it once.
class PathsTest < PokeAccessTest
  FOLDER = "C:\\Users\\José\\AppData\\Roaming\\Juego".freeze

  # Windows' two conversions over the Western codepage: they write into the buffer given and answer how much.
  class Codepages
    def initialize(_dll, fn, *_types); @fn = fn; end

    def call(*a)
      case @fn
      when "MultiByteToWideChar"
        text = a[2].dup.force_encoding("UTF-8").encode("UTF-16LE")
        fill(a[4], text) / 2
      when "WideCharToMultiByte"
        text = a[2].byteslice(0, a[3] * 2).force_encoding("UTF-16LE")
        fill(a[4], text.encode("Windows-1252", :undef => :replace, :replace => "?"))
      end
    end

    def fill(buffer, text)
      buffer.force_encoding("BINARY")[0, text.bytesize] = text.b
      text.bytesize
    end
  end

  test "gives Ruby 1.8 a folder with an accent in Windows' codepage, a letter outside it as a question mark" do
    under_ruby18(Codepages) do
      { FOLDER => FOLDER.encode("Windows-1252"), "C:\\Juegos" => "C:\\Juegos", "D:\\Ł" => "D:\\?" }.each do |path, want|
        assert_equal want.b, PokeAccess::Paths.native(path).b, "for #{path}"
      end
    end
  end

  test "leaves a folder as mkxp-z names it for a later Ruby, where there is none, or where Windows cannot convert it" do
    assert_same FOLDER, PokeAccess::Paths.native(FOLDER)
    failing = Class.new { def initialize(*_a); raise "no such function"; end }
    under_ruby18(failing) { assert_equal ["D:\\Año", nil], [PokeAccess::Paths.native("D:\\Año"), PokeAccess::Paths.native(nil)] }
  end

  test "the first time it takes the folder by its name, copies what the earlier one kept, and leaves that there" do
    with_folders do |old, own|
      write(old, "tags.txt" => "1:2=Cofre\r\n", "settings.ini" => "language=es\n")
      assert_equal own, choose(old, own)
      assert_equal [{ "tags.txt" => "1:2=Cofre\r\n", "settings.ini" => "language=es\n" }] * 2, [held(old), held(own)]
      File.delete(File.join(own, "tags.txt"))
      choose(old, own)
      assert_equal ["settings.ini"], held(own).keys, "once: what the player deletes since is not brought back"
    end
  end

  test "never writes the earlier folder's files over those the folder has" do
    with_folders do |old, own|
      write(old, "tags.txt" => "1:2=Vieja\n", "marks.txt" => "1:2,3=Tienda\n")
      write(own, "tags.txt" => "1:2=Nueva\n")
      choose(old, own)
      assert_equal({ "tags.txt" => "1:2=Nueva\n", "marks.txt" => "1:2,3=Tienda\n" }, held(own))
    end
  end

  test "goes on bringing over what a cut start left out" do
    with_folders do |old, own|
      write(old, "a.txt" => "1", "b.txt" => "2")
      real = PokeAccess::Paths.method(:copy)
      cut = lambda { |from, to| from =~ /b\.txt\z/ ? raise("cut") : real.call(from, to) }
      assert_equal own, replacing(PokeAccess::Paths, :copy => cut) { choose(old, own) }
      assert_equal ["a.txt"], held(own).keys
      choose(old, own)
      assert_equal %w[a.txt b.txt], held(own).keys
    end
  end

  test "keeps to accessibility/data where it can be written, bringing nothing" do
    with_folders do |old, own|
      write(old, "tags.txt" => "1:2=Cofre\n")
      FileUtils.mkdir_p("accessibility/data")
      assert_equal ["accessibility/data", false], [choose(old, own), File.exist?(own)]
    end
  end

  private

  # Runs the block in a game folder with nowhere to write, yielding the mod's folder under the data directory's name as
  # Ruby 1.8 misread it and under its own; the first exists.
  def with_folders
    Dir.mktmpdir("pa_paths") do |root|
      Dir.chdir(root) do
        FileUtils.mkdir_p(["misread/accessibility", "own"].map { |d| File.join(root, d) })
        yield File.join(root, "misread", "accessibility"), File.join(root, "own", "accessibility")
      end
    end
  end

  # The folder Paths chooses where mkxp-z's data directory is old's, whose native name is own's.
  def choose(old, own)
    env = ENV.delete("POKEACCESS_DATA_DIR")
    made = !defined?(::System)
    Object.const_set(:System, Module.new) if made
    ::System.define_singleton_method(:data_directory) { nil } unless ::System.respond_to?(:data_directory)
    replacing(::System, :data_directory => lambda { File.dirname(old) }) do
      replacing(PokeAccess::Paths, :native => lambda { |_path| File.dirname(own) }) { PokeAccess::Paths.choose }
    end
  ensure
    Object.send(:remove_const, :System) if made
    ENV["POKEACCESS_DATA_DIR"] = env
  end

  # Runs the block with each method of mod answering as its lambda does, put back after.
  def replacing(mod, answers)
    saved = {}
    answers.each do |meth, body|
      saved[meth] = mod.method(meth)
      mod.define_singleton_method(meth, &body)
    end
    yield
  ensure
    saved.each { |meth, real| mod.define_singleton_method(meth, real) }
  end

  def write(folder, files)
    FileUtils.mkdir_p(folder)
    files.each { |name, text| File.binwrite(File.join(folder, name), text) }
  end

  # The player's files in a folder, {name => bytes}.
  def held(folder)
    names = Dir.children(folder).sort - [PokeAccess::Paths::BROUGHT]
    names.each_with_object({}) { |name, out| out[name] = File.binread(File.join(folder, name)) }
  end

  # Runs the block with Paths under Ruby 1.8 and Win32API standing for Windows; both are put back after.
  def under_ruby18(api)
    paths = PokeAccess::Paths
    real = paths.method(:ansi_files?)
    paths.define_singleton_method(:ansi_files?) { true }
    paths.instance_variable_set(:@native, nil)
    was = Object.send(:remove_const, :Win32API)
    Object.const_set(:Win32API, api)
    yield
  ensure
    Object.send(:remove_const, :Win32API)
    Object.const_set(:Win32API, was)
    paths.define_singleton_method(:ansi_files?, real)
  end
end
