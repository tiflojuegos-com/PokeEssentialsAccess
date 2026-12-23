require "rbconfig"
require "timeout"

# Shared cases of sevii_battle_test and uranium_battle_test, the two Elite Battle Systems: what their readers say alike,
# each over the world of its own test class.
module EliteBattleCases
  # Every scenario's outcome, from one run of a profile's world (a script in a temporary folder, stopped after two
  # minutes): name => [:ok, value] or [:error, message]; a run that printed none keeps its raw output under nil.
  def self.run(profile, world, scenarios)
    Dir.mktmpdir("pa-#{profile}") do |dir|
      support = File.join(Harness::ROOT, "test", "support")
      path = File.join(dir, "#{profile}_world.rb")
      File.write(path, "require #{File.join(support, 'harness').inspect}\n#{world}\n" \
                       "ERRS = Harness.load_all('#{profile}')\n" \
                       "%w[speak_capture reset].each { |f| require File.join(#{support.inspect}, f) }\n" \
                       "SpeakCapture.install\n#{scenarios}")
      out = IO.popen([{ "PA_ENGINE" => "gen6" }, RbConfig.ruby, path], :err => [:child, :out]) do |io|
        begin
          Timeout.timeout(120) { io.read }
        rescue Timeout::Error
          Process.kill("KILL", io.pid)
          "the world ran past two minutes and was stopped"
        end
      end
      rows = out.to_s.scan(/^OUTCOME (.+?)\t(\S+)$/).map { |name, data| [name, Marshal.load(data.unpack1("m0"))] }
      rows.empty? ? { nil => out.to_s } : rows.to_h
    end
  end

  # Defines the shared cases, and the helpers they use, on base, whose WORLD comes before the profile and whose SCENARIOS
  # after it; the world runs once for the whole test process.
  def self.define(base, profile)
    base.define_singleton_method(:outcomes) { @outcomes ||= EliteBattleCases.run(profile, base::WORLD, base::SCENARIOS) }
    base.class_eval do
      test "the profile loads over its battle system's classes" do
        assert_equal [], outcome("load")
      end

      test "every hook of its battle readers binds" do
        assert_equal [], outcome("unbound")
      end

      test "the fight menu opens on its move, queued, then says Mega Evolution is ready" do
        assert_equal [[tackle, false], [t(:bt_mega_ready), false]], outcome("fight opened")[:log]
      end

      test "moving along the moves reads each, interrupting" do
        assert_equal [[tackle, false], [growl, true]], outcome("fight moved")[:log]
      end

      test "the Mega Evolution button pressed says on and off" do
        assert_equal [[tackle, false], [t(:bt_mega_ready), false], [t(:bt_mega_on), true], [t(:bt_mega_off), true]],
                     outcome("fight mega toggled")[:log]
      end

      test "a battle question is said, then its boxes, the first queued" do
        assert_equal [["Use next Pokémon?", false], ["Yes", false], ["No", true]], outcome("question")[:log]
      end

      test "the bag's main screen says each pocket button by the name its header paints, and back" do
        assert_equal [["Medicine", true], ["Poké Balls", true], ["Battle Items", true], ["Berries", true],
                      [t(:bb_back), true]], outcome("bag pockets")[:log]
      end

      test "a pocket's page is said when the cursor reaches its seventh item" do
        assert_equal [["Medicine", true], ["Medicine, 1/2. Pocion, x1", true], ["Item3, x1", true], ["Item5, x1", true],
                      ["Medicine, 2/2. Item7, x1", true], ["Medicine", true]], outcome("bag pages")[:log]
      end

      test "accepting the item ends the confirmation on its first box" do
        assert_equal [["Medicine", true], ["Medicine, 1/1. Pocion, x3", true], ["Caramelo Raro, x2", true],
                      ["msg50", true], [t(:ura_bag_use), false]], outcome("bag accepted")[:log]
      end

      test "with an item used before, the last-used button names it" do
        assert_equal [["Medicine", true], ["Berries", true], ["#{t(:bb_last)}, Caramelo Raro", true], ["Medicine", true]],
                     outcome("bag last used")[:log]
      end

      private

      def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end

      # The value a scenario of the world ended with; fails with the reason when it raised or never ran.
      def outcome(name)
        all = self.class.outcomes
        flunk "the world printed no outcome: #{all[nil].to_s[0, 400]}" if all.key?(nil)
        status, value = all.fetch(name) { flunk "no outcome named #{name.inspect}" }
        flunk "#{name} raised #{value}" unless status == :ok
        value
      end

      def tackle; move_line(0, "Tackle"); end
      def growl; move_line(1, "Growl"); end

      # What core's move reader says for the world's move at index, in the world's own process, checked to open with the
      # name its button paints.
      def move_line(index, painted)
        line = outcome("move lines")[index]
        assert_match(/\A#{Regexp.escape(painted)}\. /, line.to_s, "the line for #{painted} opens with its painted name")
        line
      end
    end
  end
end
