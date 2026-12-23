# Builds test/static/message_code_census.txt: every control code the message function of each surveyed source reads
# (pbMessageDisplay, in each copy the source defines, and the functions it hands the text to), from the decompiled dumps
# (absent on CI): each regex literal of their bodies written out as the codes it matches.
# Run: ruby test/static/build_message_code_census.rb ["path\to\decompiled Scripts"]
require "find"
require "prism"
require File.expand_path("code_census", File.dirname(__FILE__))

# A regex literal of a message function as the codes it reads: "\\mg", "\\wt[]" (a parameter in brackets),
# "\\v[n]" (a number in them), "\\wskin{}" (in braces).
class CodeRegex
  # What stands for the end of what a code is written with: a repeated or negated set, a parameter.
  OPEN = "\0"
  # How many ways of matching are followed at once.
  WAYS = 400

  # The codes a regex matches, each once; none where it reads no backslash. Letters go in small ones where the regex
  # takes both.
  def self.codes(source, any_case)
    new(source, any_case).ways.map { |way| code(way) }.compact.uniq
  end

  # A way of matching as its code, or nil for one with no backslash first or nothing written after it.
  def self.code(way)
    m = way.match(/\A\\([A-Za-z@]+|[^A-Za-z\[{\0])?([\[{])?(.*)\z/m)
    return nil if m.nil? || (m[1].nil? && m[2].nil?)
    return "\\#{m[1]}" if m[2].nil? || m[1] =~ /\A[^A-Za-z@]/
    "\\#{m[1]}#{parameter(m[2], m[3])}"
  end

  # A parameter as the census writes it: "[n]" where the regex takes a number alone, with what leads it ("[dn]").
  def self.parameter(open, rest)
    return "#{open}}" if open == "{"
    lead = rest[/\A[A-Za-z]*/]
    rest =~ /\A[A-Za-z]?#n/ ? "[#{lead}n]" : "[]"
  end

  def initialize(source, any_case)
    @src = source
    @at = 0
    @any_case = any_case
  end

  # Every way of matching, as strings that end at OPEN where a repeated set begins.
  def ways
    alternatives
  end

  private

  def alternatives
    out = sequence
    while @src[@at] == "|"
      @at += 1
      out.concat(sequence)
    end
    out
  end

  def sequence
    out = [""]
    until @at >= @src.length || @src[@at] == "|" || @src[@at] == ")"
      atom = repeated(one)
      out = out.flat_map { |head| head.end_with?(OPEN) ? [head] : atom.map { |tail| head + tail } }.uniq[0, WAYS]
    end
    out
  end

  def one
    c = @src[@at]
    @at += 1
    case c
    when "(" then group
    when "[" then set
    when "\\" then escaped
    when "." then [OPEN]
    when "^", "$" then [""]
    else [letter(c)]
    end
  end

  def group
    ahead = @src[@at, 2]
    @at += 2 if ahead == "?:"
    skip = %w[?= ?!].include?(ahead)
    @at += 2 if skip
    out = alternatives
    @at += 1
    skip ? [""] : out
  end

  # A set: its letters one by one, "#n" for digits alone, OPEN for the rest.
  def set
    stop = @at
    stop += (@src[stop] == "\\" ? 2 : 1) while @src[stop] != "]" || stop == @at
    body = @src[@at...stop]
    @at = stop + 1
    return ["#n"] if body =~ /\A\d-\d\z/
    return [OPEN] if body.start_with?("^") || body.include?("-")
    body = [body[2, 2].hex].pack("C") if body =~ /\A\\x\h\h\z/
    chars = body.delete("\\").chars
    return [chars[0].downcase] if chars.length == 2 && chars[0].casecmp?(chars[1])
    chars.map { |ch| letter(ch) }.uniq
  end

  def escaped
    c = @src[@at]
    @at += 1
    case c
    when "d" then ["#n"]
    when "w", "s", "S", "W", "D" then [OPEN]
    when "A", "z", "Z", "b" then [""]
    when "x"
      @at += 2
      [[@src[@at - 2, 2].hex].pack("C")]
    else [c]
    end
  end

  # A repeated atom ends the way, save digits, one of which stands for them all; an optional one is there or not.
  def repeated(atom)
    mark = @src[@at..-1][/\A(?:[*+?]\??|\{\d*,?\d*\})/]
    return atom if mark.nil?
    @at += mark.length
    return atom if atom == ["#n"]
    mark.start_with?("?") ? [""].concat(atom) : [OPEN]
  end

  def letter(c); @any_case ? c.downcase : c; end
end

# The message functions of a file and what each reads: the regex literals of its body, the functions it hands its text
# to, and the lists of codes some build their regex from.
class MessageFunctions < Prism::Visitor
  # Those lists, with what follows a code of each: Essentials 22's two and Awakening's own.
  LISTS = { :MESSAGE_DISPLAY_CONTROLS_WITH_PARAMETER => "\\[x\\]", :MESSAGE_DISPLAY_CONTROLS_WITHOUT_PARAMETER => "",
            :JESS_TXTP_COMANDOS => "\\[x\\]" }.freeze
  attr_reader :regexes, :handed, :listed

  # Every code the message functions of a source read: pbMessageDisplay and the functions it hands the text to, however
  # many steps away.
  # param path the source's folder
  def self.codes(path)
    files = []
    Find.find(path) { |f| files.push(File.binread(f)) if f =~ /\.rb\z/i }
    codes = []
    names = [:pbMessageDisplay]
    read = []
    until (names - read).empty?
      fresh = names - read
      read.concat(fresh)
      defined_here = /def\s+(?:\w+\.)?(?:#{fresh.map { |n| Regexp.escape(n.to_s) }.join('|')})(?![\w?!=])/
      files.each do |src|
        next unless src =~ defined_here
        visitor = new(fresh)
        visitor.visit(Prism.parse(src).value)
        names |= visitor.handed
        codes.concat(visitor.listed)
        visitor.regexes.each { |source, any_case| codes.concat(CodeRegex.codes(source, any_case)) }
      end
    end
    codes.uniq
  end

  # param names the functions to read
  def initialize(names)
    @names = names
    @regexes = []
    @handed = []
    @listed = []
    @inside = false
    super()
  end

  def visit_def_node(node)
    was = @inside
    @inside ||= @names.include?(node.name)
    super
    @inside = was
  end

  def visit_regular_expression_node(node)
    @regexes.push([node.content, node.ignore_case?]) if @inside
  end

  def visit_call_node(node)
    text = (node.arguments ? node.arguments.arguments : []).any? do |a|
      a.is_a?(Prism::LocalVariableReadNode) && [:text, :message].include?(a.name)
    end
    own = [NilClass, Prism::SelfNode, Prism::ConstantReadNode].include?(node.receiver.class)
    @handed.push(node.name) if @inside && text && own
    super
  end

  def visit_constant_write_node(node)
    mark = LISTS[node.name]
    return super if mark.nil?
    node.value.elements.each { |e| @listed.concat(CodeRegex.codes("\\\\(#{e.unescaped})#{mark}", true)) }
  end
end

if $PROGRAM_NAME == __FILE__
  about = ["Every control code a surveyed source's message function (pbMessageDisplay and those it hands the text",
           "to) reads: bare (\\mg), with a parameter in brackets (\\wt[], \\v[n] for a number alone) or in braces",
           "(\\wskin{}).",
           "Letters are small where the game takes both cases."]
  CodeCensus.build("message_code_census.txt", about, ARGV[0]) { |path| MessageFunctions.codes(path) }
end
