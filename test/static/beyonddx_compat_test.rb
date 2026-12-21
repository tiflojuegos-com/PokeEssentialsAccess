require "rbconfig"
require "json"
require "tmpdir"
require "fileutils"

# games/beyonddx/compat.rb in a Ruby process of its own, ahead of script sections shaped as Beyond DX's RGSS Linker
# and FmodEx Audio module: both are skipped, mkxp-z's natives keep playing, and a reset changes nothing.
class BeyonddxCompatTest < PokeAccessTest
  COMPAT = File.join(Harness::ROOT, "games", "beyonddx", "compat.rb")
  PROBE = <<~'RUBY'.freeze
    require "json"
    module Audio
      %w[bgm_fade bgm_stop bgs_fade bgs_stop me_fade me_stop se_stop].each do |m|
        (class << self; self; end).send(:define_method, m) { |*a| nil }
      end
      %w[bgm_play bgs_play me_play se_play].each do |m|
        (class << self; self; end).send(:define_method, m) { |name, volume = 100, pitch = 100| $played = [m, name, volume] }
      end
    end
    class Win32API
      def initialize(*a); end
      def call(*a); 0; end
    end
    LINKER = <<-'SECTION'
      module Kernel
        unless @RGSS_Linker
        @RGSS_Linker = {:core => Win32API.new("RGSS Linker.dll","RGSSLinker_Initialize","p","i")}
        raise LoadError, "Failed to load RGSS Linker." unless(@RGSS_Linker[:core].call("RGSS104E.dll")==1)
        module_function
        def load_module(module_filename, module_function); raise LoadError, module_filename; end
        end
      end
    SECTION
    FMODEX = <<-'SECTION'
      module Audio
        unless @bgm_play
        Kernel.load_module("RGSS FmodEx.dll","Init_FmodEx")
        @bgm_play = method(:bgm_play)
        module_function
        def bgm_play(file_name, volume = 100, pitch = 100); raise "FmodEx"; end
        end
      end
    SECTION
    def boot
      eval(LINKER, TOPLEVEL_BINDING, "183:RGSS Linker")
      eval(FMODEX, TOPLEVEL_BINDING, "184:Audio module")
      :booted
    rescue Exception => e
      "#{e.class}: #{e.message}"
    end
    $report = {}
    at_exit { puts "REPORT=" + JSON.generate($report) }
  RUBY

  test "the game's RGSS Linker and FmodEx sections run with neither DLL, and the native plays" do
    got = probe(<<~'RUBY')
      load ARGV[0]
      $report["boot"] = boot
      Audio.bgm_play("Audio/BGM/Title", 80)
      $report["played"] = $played
    RUBY
    assert_equal({ "boot" => "booted", "played" => ["bgm_play", "Audio/BGM/Title", 80] }, got)
  end

  test "without it the game's RGSS Linker section stops the boot" do
    assert_equal({ "boot" => "LoadError: Failed to load RGSS Linker." }, probe("$report['boot'] = boot\n"))
  end

  test "a reset runs it again over the guards it set, keeping them" do
    got = probe(<<~'RUBY')
      load ARGV[0]
      saved = Audio.instance_variable_get(:@bgm_play)
      load ARGV[0]
      $report["kept"] = Audio.instance_variable_get(:@bgm_play).equal?(saved)
      $report["boot"] = boot
    RUBY
    assert_equal({ "kept" => true, "boot" => "booted" }, got)
  end

  private

  # What the probe body put in $report, run after PROBE in a fresh folder, compat.rb given as ARGV[0].
  def probe(body)
    Dir.mktmpdir("pa_bdxcompat") do |dir|
      FileUtils.mkdir_p(File.join(dir, "accessibility"))
      File.write(File.join(dir, "compat.rb"), Harness.source(COMPAT))
      File.write(File.join(dir, "probe.rb"), PROBE + body)
      out = IO.popen([RbConfig.ruby, "probe.rb", "compat.rb"], :chdir => dir, :err => [:child, :out]) { |io| io.read }
      line = out.to_s[/^REPORT=(.*)$/, 1]
      flunk "the probe gave no report: #{out}" unless line
      JSON.parse(line)
    end
  end
end
