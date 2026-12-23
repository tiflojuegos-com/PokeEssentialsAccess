# Keeps what a test file changes of the mod to its own classes, so that no order of the classes changes a result. The
# mod's state is taken once it is loaded (the base): every module's instance variables and constants, what its lists and
# tables hold, and its methods. What a file changes as it loads is taken away and put back while its own classes run; what
# a class changes is undone as it ends. So a file evaluates the profile and plugin files it needs, and puts nothing back.
# The game's stand-in classes are out of it, but for the methods the mod's hooks wrap on them.
module Isolation
  # The mod's state, or a part of it: by module, its instance variables and its constants ({ name => value }), and what
  # each list and table they hold contains.
  State = Struct.new(:ivars, :consts, :contents)
  # What a piece of code changed: the part of the state it left otherwise, its methods, each [owner, name, method], and
  # the modules it added.
  Change = Struct.new(:state, :methods, :added)
  # The languages' texts, too large to take each time, and which nothing changes.
  TEXTS = :@cache

  # Tells of each singleton method defined on a module.
  module SingletonWatch
    def singleton_method_added(name)
      Isolation.singleton_added(self, name)
      super
    end
  end

  # Tells of each method a hook wraps, and of the names the wrapped ones are kept under.
  module WrapWatch
    def keep_bound(owner, meth, &install)
      Isolation.noting_methods(owner) { super }
    end
  end

  # The methods changed since the last state taken, { [owner, name] => [the one it had, the one a hook put there] }.
  @undo = {}
  # What each test file changed as it loaded, by its classes, and what each evaluation of a class changed (evaluated).
  @changes = {}
  @evaluated = {}

  # Takes the base and starts to watch the methods.
  def self.start
    @base = take
    @methods = @base.ivars.keys.to_h { |mod| [mod.singleton_class, own_methods(mod.singleton_class)] }
    Module.prepend(SingletonWatch)
    PokeAccess::Hooks.singleton_class.prepend(WrapWatch)
  end

  # Loads a test file, the block, and keeps what it changed for the test classes it defines.
  def self.load_file
    known = Minitest::Runnable.runnables.dup
    yield
  ensure
    change = change_since(@base)
    (Minitest::Runnable.runnables - known).each { |klass| @changes[klass] = change }
    restore(@base)
  end

  # Runs a test class, the block, over the base and what its file changed as it loaded.
  def self.run_class(klass)
    apply(@changes[klass]) if @changes[klass]
    Reset.keep_field_rules
    yield
  ensure
    @evaluated = {}
    restore(@base)
  end

  # Runs the block and undoes what it changed of the mod, for the part of a class that needs it.
  def self.within
    state = take
    undo = @undo
    @undo = {}
    yield
  ensure
    restore(state)
    @undo = undo
  end

  # Runs the block within what load, which evaluates files of the mod, changes: load is called once per class and key, so
  # that a file's coverage adds up over the tests that need it.
  def self.within_change(key, load)
    within do
      @evaluated[key] ||= within do
        before = take
        load.call
        change_since(before)
      end
      apply(@evaluated[key])
      yield
    end
  end

  # Notes the method a module of the base had under a name one was just defined with.
  def self.singleton_added(mod, name)
    had = @restoring ? nil : @methods[mod.singleton_class]
    @undo[[mod.singleton_class, name]] ||= [had[name], nil] if had
  end

  # Runs the block and notes the methods owner had under each name it changed, and those it has now.
  def self.noting_methods(owner)
    before = own_methods(owner)
    yield
  ensure
    own_methods(owner).each do |name, now|
      key = [owner, name]
      next if now == before[name] || (@undo.key?(key) && @undo[key][1].nil?)
      @undo[key] = [@undo.key?(key) ? @undo[key][0] : before[name], now]
    end
  end

  # True unless the test replaced or took away, after a hook wrapped it, the method noted: a game's function is its own.
  def self.standing?(owner, name)
    now = @undo[[owner, name]][1]
    now.nil? || now == method_of(owner, name)
  end

  # The state as it stands.
  def self.take
    state = State.new({}.compare_by_identity, {}.compare_by_identity, {}.compare_by_identity)
    modules.each do |mod|
      state.ivars[mod] = mod.instance_variables.to_h { |iv| [iv, mod.instance_variable_get(iv)] }
      state.consts[mod] = mod.constants(false).to_h { |c| [c, mod.const_get(c)] }
      state.ivars[mod].each { |iv, v| keep(v, state.contents) unless mod.equal?(PokeAccess::I18n) && iv == TEXTS }
      state.consts[mod].each_value { |v| keep(v, state.contents) }
    end
    state
  end

  # Every module reached by the mod's constants, and the harness, for what it remembers having loaded.
  def self.modules
    found = {}.compare_by_identity
    stack = [PokeAccess]
    until stack.empty?
      mod = stack.pop
      next if found.key?(mod)
      found[mod] = true
      mod.constants(false).each do |c|
        value = mod.const_get(c)
        stack.push(value) if value.is_a?(Module) && real_name(value).start_with?("PokeAccess")
      end
    end
    found.keys.push(Harness)
  end

  # A module's own name: some of the mod's answer another thing to name (FieldMoves.name takes a move).
  def self.real_name(mod); Module.instance_method(:name).bind_call(mod).to_s; end

  # Notes what a list or a table holds, and the ones inside it.
  def self.keep(value, contents)
    return if contents.key?(value) || !(value.is_a?(Array) || value.is_a?(Hash))
    contents[value] = value.dup
    (value.is_a?(Hash) ? value.values : value).each { |v| keep(v, contents) }
  end

  # What changed since a state was taken, with no method noted before it.
  def self.change_since(was)
    now = take
    part = State.new({}.compare_by_identity, {}.compare_by_identity, {}.compare_by_identity)
    now.contents.each { |list, held| part.contents[list] = held unless same?(was.contents[list], held) }
    [:ivars, :consts].each do |kind|
      now[kind].each do |mod, named|
        had = was[kind][mod] || {}
        fresh = named.select { |name, v| !had.key?(name) || !had[name].equal?(v) || holds_any?(v, part.contents) }
        part[kind][mod] = fresh unless fresh.empty? && was[kind].key?(mod)
      end
    end
    changed = @undo.keys.select { |owner, name| standing?(owner, name) }
    Change.new(part, changed.map { |owner, name| [owner, name, method_of(owner, name)] }, now.ivars.keys - was.ivars.keys)
  end

  # True when a value is one of these lists and tables, or holds one: a reset may since have put another in its place.
  def self.holds_any?(value, lists)
    return false unless value.is_a?(Array) || value.is_a?(Hash)
    lists.key?(value) || (value.is_a?(Hash) ? value.values : value).any? { |v| holds_any?(v, lists) }
  end

  # True when two lists, or two tables, hold the very same objects in the same places.
  def self.same?(was, now)
    return false if was.nil? || was.length != now.length
    return was.each_with_index.all? { |v, i| v.equal?(now[i]) } if now.is_a?(Array)
    same?(was.values, now.values) && was.keys == now.keys
  end

  # Puts a change back over the state there is, the modules it added as it left them.
  def self.apply(change)
    changing do
      strip(change.added, change.state)
      put(change.state)
      change.methods.each do |owner, name, now|
        @undo[[owner, name]] = [method_of(owner, name), now]
        put_method(owner, name, now)
        @methods[owner][name] = now if @methods.key?(owner)
      end
    end
  end

  # Puts the mod back to a state taken, with the methods it had then.
  def self.restore(state)
    changing do
      @undo.each do |(owner, name), (was, _now)|
        put_method(owner, name, was) if standing?(owner, name)
        @methods[owner][name] = was if @methods.key?(owner)
      end
      @undo = {}
      strip(state.ivars.keys, state)
      put(state)
    end
  end

  # Takes from the modules the instance variables and constants a state has not of them.
  def self.strip(mods, state)
    mods.each do |mod|
      (mod.instance_variables - state.ivars[mod].keys).each { |iv| mod.remove_instance_variable(iv) }
      (mod.constants(false) - state.consts[mod].keys).each { |c| mod.send(:remove_const, c) }
    end
  end

  # Gives the modules, lists and tables of a state what it has of them.
  def self.put(state)
    state.ivars.each { |mod, named| named.each { |iv, v| mod.instance_variable_set(iv, v) } }
    state.consts.each do |mod, named|
      named.each do |c, v|
        next if mod.const_defined?(c, false) && mod.const_get(c).equal?(v)
        mod.send(:remove_const, c) if mod.const_defined?(c, false)
        mod.const_set(c, v)
      end
    end
    state.contents.each { |list, held| list.replace(held) unless list.frozen? }
  end

  # Runs the block, which puts things back, with no method noted.
  def self.changing
    @restoring = true
    yield
  ensure
    @restoring = false
  end

  # The methods a class or module defines itself, { name => [method, visibility] }.
  def self.own_methods(owner)
    [:public, :protected, :private].each_with_object({}) do |visibility, out|
      owner.send("#{visibility}_instance_methods", false).each { |name| out[name] = method_of(owner, name) }
    end
  end

  # A method a class or module defines itself, beneath what is prepended to it, as [method, visibility], or nil.
  def self.method_of(owner, name)
    found = owner.instance_method(name)
    found = found.super_method until found.nil? || found.owner.equal?(owner)
    found && [found, [:private, :protected].find { |v| owner.send("#{v}_method_defined?", name) } || :public]
  rescue NameError
    nil
  end

  # Gives owner a method it had, or takes from it one it had not.
  def self.put_method(owner, name, kept)
    if kept
      owner.send(:define_method, name, kept[0])
      owner.send(kept[1], name)
    elsif method_of(owner, name)
      owner.send(:remove_method, name)
    end
  end
end
