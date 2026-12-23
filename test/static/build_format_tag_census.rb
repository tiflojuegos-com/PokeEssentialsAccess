# Builds test/static/format_tag_census.txt: every tag in angle brackets each surveyed source takes out of a text before
# painting it, from the decompiled dumps (absent on CI): the names its format expression matches (FORMATREGEXP, a list
# from v22) and the tags its scripts replace, delete or match by name anywhere else.
# Run: ruby test/static/build_format_tag_census.rb ["path\to\decompiled Scripts"]
require File.expand_path("build_message_code_census", File.dirname(__FILE__))

# The tags a script takes, each as "<name>".
class FormatTags < Prism::Visitor
  # The calls that take a tag out of a text, or change it for something else.
  TAKES = [:gsub, :gsub!, :sub, :sub!, :[], :[]=, :slice!, :=~, :delete_prefix].freeze
  EXPRESSION = :FORMATREGEXP
  LIST = :TEXT_FORMAT_CONTROLS
  attr_reader :tags

  # Every tag the scripts of a source take.
  # param path the source's folder
  def self.of(path)
    visitor = new
    Find.find(path) do |f|
      next unless f =~ /\.rb\z/i
      src = File.binread(f)
      visitor.visit(Prism.parse(src).value) if src.include?("<")
    end
    visitor.tags.uniq
  end

  # The tags a pattern takes, a regex or a text written out, in small letters.
  def self.taken(source, regex)
    ways = regex ? CodeRegex.new(source, true).ways : [source.downcase]
    ways.map { |way| way[/\A<\/?([a-z]\w*)(?=[>=\0]|\s*\z)/, 1] }.compact.uniq.map { |name| "<#{name}>" }
  end

  def initialize
    @tags = []
    super
  end

  def visit_constant_write_node(node)
    @tags.concat(self.class.taken(node.value.content, true)) if node.name == EXPRESSION
    node.value.elements.each { |e| @tags.push("<#{e.unescaped}>") } if node.name == LIST
    super
  end

  def visit_call_node(node)
    pattern = (node.arguments ? node.arguments.arguments : [])[0] if TAKES.include?(node.name)
    case pattern
    when Prism::StringNode then @tags.concat(self.class.taken(pattern.unescaped, false))
    when Prism::RegularExpressionNode then @tags.concat(self.class.taken(pattern.content, true))
    end
    super
  end
end

if $PROGRAM_NAME == __FILE__
  about = ["Every tag in angle brackets a surveyed source takes out of a text before painting it: the ones its format",
           "expression matches (FORMATREGEXP, TEXT_FORMAT_CONTROLS from v22) and the ones its scripts replace, delete",
           "or match by name. In small letters, whatever case the game takes."]
  CodeCensus.build("format_tag_census.txt", about, ARGV[0]) { |path| FormatTags.of(path) }
end
