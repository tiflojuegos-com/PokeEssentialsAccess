require "prism"

# The module methods of the mod, read off its sources, and the calls and overrides that do not fit them: what a misspelt
# name does is swallowed at run time by the rescue around almost every reader. Sources are [path, text] pairs.
class ModIndex
  OPEN = 99
  ATTRS = %i[attr_accessor attr_reader attr_writer define_method alias_method extend module_function].freeze
  RUBY = (Module.instance_methods + Class.instance_methods + Kernel.private_instance_methods).map(&:to_s).to_h { |m| [m, true] }.freeze

  # What one module method takes: the fewest and the most arguments, and where it is defined.
  Taking = Struct.new(:least, :most, :site)

  attr_reader :methods, :modules, :classes, :open_modules

  # The mod's own files under these folders, as sources.
  def self.sources(*dirs)
    root = File.expand_path("../..", File.dirname(__FILE__))
    dirs.flat_map { |d| Dir.glob(File.join(root, d, "**", "*.rb")).sort }.map { |f| [f.sub(root + "/", ""), File.read(f, :encoding => "UTF-8")] }
  end

  def self.const_name(node)
    case node
    when Prism::ConstantReadNode then node.name.to_s
    when Prism::ConstantPathNode then "#{node.parent ? const_name(node.parent) : ''}::#{last_name(node)}"
    end
  end

  # The last name of a constant's path; the Prism of Ruby 3.3 keeps it in a node of its own.
  def self.last_name(node); node.respond_to?(:name) ? node.name : node.child.name; end

  def initialize(sources)
    @methods = Hash.new { |h, k| h[k] = [] }
    @modules = {}
    @classes = {}
    @aliases = {}
    @open_modules = {}
    @trees = sources.map { |path, text| [path, Prism.parse(text).value] }
    @trees.each { |path, tree| tree.accept(Definitions.new(self, path)) }
  end

  def add(name, least, most, site); @methods[name].push(Taking.new(least, most, site)); end

  def alias_of(name, target, scope); @aliases[name] = [target, scope]; end

  # The module a constant names inside scope, a list of module names, through the mod's own aliases; nil for none of it.
  def resolve(scope, name)
    absolute = name.start_with?("::")
    name = name.sub(/\A::/, "")
    (absolute ? 0 : scope.length).downto(0) do |i|
      full = (scope[0, i] + [name]).join("::")
      return full if @modules[full]
      target, from = @aliases[full]
      return resolve(from, target) if target && target != name
    end
    nil
  end

  # Whether a module method takes n arguments, by any of its definitions.
  def takes?(name, n); @methods[name].any? { |t| n.between?(t.least, t.most) }; end

  # The calls to a module of the mod that name no method of it, or give one more or fewer arguments than it takes, as
  # "path:line name (what is wrong)"; and how many calls were read.
  def bad_calls
    seen = Calls.new(self)
    @trees.each { |path, tree| seen.read(path, tree) }
    [seen.bad, seen.count]
  end

  # The overrides of a method of the mod that does not exist, or whose block reads an argument it does not take or calls
  # the original with a number of them it does not; and how many overrides were read.
  def bad_overrides
    seen = Overrides.new(self)
    @trees.each { |path, tree| seen.read(path, tree) }
    [seen.bad, seen.count]
  end

  # Keeps the modules a node stands inside of.
  class Scoped < Prism::Visitor
    def initialize(index, path = nil)
      super()
      @index = index
      @path = path
      @scope = []
    end

    def visit_module_node(node); inside(node) { super }; end

    def visit_class_node(node); inside(node) { super }; end

    private

    def inside(node)
      @scope.push(ModIndex.const_name(node.constant_path))
      yield
      @scope.pop
    end

    def site(node); "#{@path}:#{node.location.start_line}"; end

    def arguments(node); node.arguments ? node.arguments.arguments : []; end
  end

  # Reads the modules and what their methods take.
  class Definitions < Scoped
    def initialize(index, path)
      super
      @meta = 0
    end

    def visit_singleton_class_node(node)
      @meta += 1
      super
      @meta -= 1
    end

    def visit_def_node(node)
      if node.receiver.is_a?(Prism::SelfNode) || @meta > 0
        pars = node.parameters
        least = pars ? pars.requireds.length + pars.posts.length : 0
        most = pars && pars.rest ? OPEN : least + (pars ? pars.optionals.length : 0)
        @index.add("#{full}.#{node.name}", least, most, site(node))
      end
      super
    end

    def visit_call_node(node)
      if ATTRS.include?(node.name) && node.receiver.nil? && (@meta > 0 || %i[extend module_function].include?(node.name))
        arguments(node).each do |arg|
          if arg.is_a?(Prism::SymbolNode)
            [arg.unescaped, "#{arg.unescaped}="].each { |name| @index.add("#{full}.#{name}", 0, OPEN, site(node)) }
          else
            @index.open_modules[full] = true
          end
        end
      end
      super
    end

    def visit_alias_method_node(node)
      @index.add("#{full}.#{node.new_name.unescaped}", 0, OPEN, site(node)) if @meta > 0
      super
    end

    def visit_constant_write_node(node)
      target = ModIndex.const_name(node.value)
      @index.alias_of((@scope + [node.name.to_s]).join("::"), target, @scope.dup) if target
      super
    end

    private

    def full; @scope.join("::"); end

    def inside(node)
      super do
        @index.modules[full] = true
        @index.classes[full] = true if node.is_a?(Prism::ClassNode)
        yield
      end
    end
  end

  # Reads the calls made to the mod's modules, by their name, an alias or a local variable holding one.
  class Calls < Scoped
    attr_reader :bad, :count

    def initialize(index)
      super
      @bad = []
      @count = 0
    end

    def read(path, tree)
      @path = path
      @locals = [{}]
      tree.accept(self)
    end

    def visit_def_node(node)
      @locals.push({})
      super
      @locals.pop
    end

    def visit_local_variable_write_node(node)
      const = ModIndex.const_name(node.value)
      @locals.last[node.name] = (const && @index.resolve(@scope, const)) || false
      super
    end

    def visit_call_node(node)
      mod = receiver(node.receiver)
      check(node, mod) if mod && mod.start_with?("PokeAccess") && !@index.open_modules[mod]
      super
    end

    private

    def receiver(node)
      const = ModIndex.const_name(node)
      return @index.resolve(@scope, const) if const
      node.is_a?(Prism::LocalVariableReadNode) ? @locals.map { |h| h[node.name] }.compact.last : nil
    end

    def check(node, mod)
      @count += 1
      name = "#{mod}.#{node.name}"
      if !@index.methods.key?(name)
        known = RUBY[node.name.to_s] || (@index.classes[mod] && node.name == :new)
        @bad.push("#{site(node)} #{name} (no such method)") unless known
        return
      end
      args = arguments(node)
      return if args.any? { |a| a.is_a?(Prism::SplatNode) || a.is_a?(Prism::ForwardingArgumentsNode) }
      return if @index.takes?(name, args.length)
      @bad.push("#{site(node)} #{name} (given #{args.length}, takes #{ModIndex.taking(@index.methods[name])})")
    end
  end

  # "1..2", or each of several definitions'.
  def self.taking(list); list.map { |t| "#{t.least}..#{t.most}" }.uniq.join(" or "); end

  # Reads the overrides of the mod's own methods (override("PokeAccess::X", :y) { |receiver, original, args| ... }).
  class Overrides < Scoped
    attr_reader :bad, :count

    def initialize(index)
      super
      @bad = []
      @count = 0
    end

    def read(path, tree)
      @path = path
      tree.accept(self)
    end

    def visit_call_node(node)
      target, meth = arguments(node)
      if node.name == :override && node.block.is_a?(Prism::BlockNode) && meth.is_a?(Prism::SymbolNode)
        mod = target.is_a?(Prism::StringNode) ? target.unescaped : ModIndex.const_name(target).to_s
        check(node, "#{mod}.#{meth.unescaped}") if mod.start_with?("PokeAccess")
      end
      super
    end

    private

    def check(node, name)
      @count += 1
      takings = @index.methods.key?(name) ? @index.methods[name] : nil
      return @bad.push("#{site(node)} #{name} (no such method)") unless takings
      most = takings.map(&:most).max
      _receiver, original, args = (node.block.parameters&.parameters&.requireds || []).map { |p| p.respond_to?(:name) ? p.name : nil }
      reads = Reads.new(original, args)
      node.block.accept(reads)
      far = reads.places.max
      @bad.push("#{site(node)} #{name} (reads args[#{far}], takes #{ModIndex.taking(takings)})") if far && far >= most
      reads.given.reject { |n| n == 0 || @index.takes?(name, n) }.uniq.each do |n|
        @bad.push("#{site(node)} #{name} (original called with #{n}, takes #{ModIndex.taking(takings)})")
      end
    end
  end

  # The places of args a block reads, and how many arguments it calls the original with.
  class Reads < Prism::Visitor
    attr_reader :places, :given

    def initialize(original, args)
      super()
      @original = original
      @args = args
      @places = []
      @given = []
    end

    def visit_call_node(node)
      if node.receiver.is_a?(Prism::LocalVariableReadNode)
        list = node.arguments ? node.arguments.arguments : []
        @places.push(list[0].value) if node.name == :[] && node.receiver.name == @args && list.length == 1 && list[0].is_a?(Prism::IntegerNode)
        plain = list.none? { |a| a.is_a?(Prism::SplatNode) }
        @given.push(list.length) if node.name == :call && node.receiver.name == @original && plain
      end
      super
    end
  end
end
