# Every text a t(:key, ...) call names gets the values its placeholders ask for, and none it has no place for: a missing one
# is said as the bare placeholder. A call that gives them some other way than written there is not read.
require "prism"

class I18nVarsTest < PokeAccessTest
  ROOT = File.expand_path("../..", File.dirname(__FILE__))
  PLURAL = /\.(?:one|few|many|other)\z/

  test "every call gives the values its text asks for" do
    sources = %w[core plugins games].flat_map { |d| Dir.glob(File.join(ROOT, d, "**", "*.rb")).sort }
    calls = sources.flat_map { |f| calls_of(f.sub(ROOT + "/", ""), File.read(f, :encoding => "UTF-8")) }
    assert_operator calls.length, :>, 2_000, "the scan read the calls"
    assert_equal [], misfits(calls, asked(File.read(File.join(ROOT, "lang", "en.txt"), :encoding => "UTF-8")))
  end

  test "reports a value left out and one with no place, and takes n, a key's name and values given some other way" do
    texts = asked("door=Door to %{map}\nballs.one=%{n} ball\nballs.other=%{n} balls\nplain=Yes\nhelp=Press %{key_info}\n")
    src = "t(:door, :map => m)\nt(:door)\nt(:door, :mpa => m)\nPokeAccess::I18n.t(:balls, :n => 2)\nt(:plain, :n => 1)\n" \
          "t(:door, vars)\nt(:door, { :map => m }.merge(more))\nt(:help)\nt(:unknown, :a => 1)\n"
    assert_equal ["x.rb:2 door lacks map", "x.rb:3 door lacks map", "x.rb:3 door has no place for mpa"], misfits(calls_of("x.rb", src), texts)
  end

  private

  # Text key => the placeholders its line, or any of its plural forms, asks for.
  def asked(lang)
    lang.each_line.with_object(Hash.new { |h, k| h[k] = [] }) do |line, out|
      key, text = line.chomp.split("=", 2)
      next if text.nil? || key.start_with?("#")
      out[key.sub(PLURAL, "")] |= text.scan(/%\{(\w+)\}/).flatten
    end
  end

  # Each call as [site, key, the names it gives].
  def calls_of(path, text)
    seen = Calls.new(path)
    Prism.parse(text).value.accept(seen)
    seen.found
  end

  def misfits(calls, texts)
    calls.select { |_site, key, _names| texts.key?(key) }.flat_map do |site, key, names|
      lacks = (texts[key] - names).reject { |n| n.start_with?("key_", "move_") }
      extra = names - texts[key] - ["n"]
      [lacks.empty? ? nil : "#{site} #{key} lacks #{lacks.join(', ')}",
       extra.empty? ? nil : "#{site} #{key} has no place for #{extra.join(', ')}"].compact
    end
  end

  # The t calls with a literal key whose values, if any, are written in the call.
  class Calls < Prism::Visitor
    attr_reader :found

    def initialize(path)
      super()
      @path = path
      @found = []
    end

    def visit_call_node(node)
      key, vars = node.arguments ? node.arguments.arguments : []
      names = names_of(vars)
      @found.push(["#{@path}:#{node.location.start_line}", key.unescaped, names]) if node.name == :t && key.is_a?(Prism::SymbolNode) && names
      super
    end

    private

    def names_of(vars)
      return [] if vars.nil?
      return nil unless vars.is_a?(Prism::KeywordHashNode) || vars.is_a?(Prism::HashNode)
      names = vars.elements.map { |e| e.is_a?(Prism::AssocNode) && e.key.is_a?(Prism::SymbolNode) ? e.key.unescaped : nil }
      names.include?(nil) ? nil : names
    end
  end
end
