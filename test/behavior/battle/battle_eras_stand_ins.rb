# The modern battle scene under both its names, with the signatures of Essentials' own: v21.1's Battle::Scene
# (011_Battle/004_Scene/) and v22's Battle::Visuals (011_Battle/004_Visuals/), whose messages and prompts go through
# pbMessageDisplay. BattleEras.bind evaluates the battle files again with one of them under its game name for the
# moment and keeps the hook chains bound to it; BattleEras.attached runs a test with them in place.
module BattleEras
  FILES = ["core/battle/v21/battle_v21.rb", "core/battle/v22/battle_v22.rb", "core/battle/contest_help.rb",
           "core/battle/arena_judgment.rb"].freeze

  # A battler as the readers and the databox ask it: its names, ability and moves, and the icons its box draws.
  class Battler
    attr_accessor :name, :index, :hp, :totalhp, :level, :gender, :status, :pokemon, :moves, :shiny, :mega, :owned,
                  :battle
    def initialize(name, index)
      @name = name; @index = index; @hp = 30; @totalhp = 30; @level = 12; @gender = 2; @status = :NONE
      @pokemon = Object.new; @moves = []; @shiny = false; @mega = false; @owned = false
    end
    def pbThis; @name; end
    def abilityName; "Intimidación"; end
    def shiny?; @shiny; end
    def mega?; @mega; end
    def primal?; false; end
    def owned?; @owned; end
    def opposes?(_side = 0); @index.odd?; end
    def types; []; end
    def pbTypes(_withtype = false); []; end
  end

  Move = Struct.new(:id, :name, :type, :pp, :total_pp, :power, :accuracy)

  # What the scene shows in both eras alike: the ability splash, the level-up panels (one stands for
  # pbTopRightWindow's), the Bug Contest's help window and the Battle Arena's judgment box.
  module SharedScene
    attr_reader :battle, :help
    def initialize(battle = nil); @battle = battle; @sprites = {}; end
    def pbShowAbilitySplash(_battler); :splash; end
    def pbLevelUp(_pkmn, _battler, _old_total_hp, _old_attack, _old_defense, _old_sp_atk, _old_sp_def, _old_speed)
      PokeAccess::ModalPanel.say("Ataque +1")
      :leveled
    end
    def pbShowHelp(text); @help = text; end
    def updateJudgment(_window, _phase, _battler1, _battler2, _ratings1, _ratings2); :judged; end
  end

  # The databox of both eras as far as its icons go, drawn in v22's order: shiny, Mega, then caught for a foe.
  module DataBox
    def initialize(battler, _side_size = 1, _viewport = nil); @battler = battler; end
    def refresh
      pbDrawImagePositions(nil, [["Graphics/UI/shiny", 18, 36]]) if @battler.shiny?
      pbDrawImagePositions(nil, [["Graphics/UI/Battle/icon_mega", 32, 34]]) if @battler.mega?
      pbDrawImagePositions(nil, [["Graphics/UI/Battle/icon_own", 2, 36]]) if @battler.owned? && @battler.opposes?(0)
      :refreshed
    end
  end

  # A menu's cursor as Input moves it in update_input: a test sets where the next frame takes it.
  module Cursor
    attr_writer :cursor
    def update_input
      return if !active
      old_index = @index
      @index = @cursor unless @cursor.nil?
      @cursor = nil
      refresh if @index != old_index
    end
  end

  # v21.1's scene: its message methods write onto the message window, never through pbMessageDisplay.
  class Scene
    include SharedScene
    def pbDisplayMessage(msg, _brief = false); @shown = msg; end
    def pbDisplayPausedMessage(msg); @shown = msg; end
    def pbShowCommands(_msg, _commands, default_value); default_value; end
    def pbFightMenu(_idx_battler, _mega_evo_possible = false); end

    class MenuBase
      attr_reader :index, :mode
      def initialize(_viewport = nil); @index = 0; @mode = 0; end
      def index=(value); old = @index; @index = value; refresh if @index != old; end
      def mode=(value); old = @mode; @mode = value; refresh if @mode != old; end
      def setIndexAndMode(index, mode); @index = index; @mode = mode; refresh; end
      def refresh; end
    end

    class CommandMenu < MenuBase
      def setTexts(value); @texts = value; end
    end

    class FightMenu < MenuBase
      attr_reader :battler, :shiftMode
      def battler=(value); @battler = value; end
      def shiftMode=(value); @shiftMode = value; end
    end

    class TargetMenu < MenuBase
      attr_accessor :mode
      def setDetails(texts, mode); @texts = texts; @mode = mode; end
    end

    class PokemonDataBox
      include DataBox
    end
  end

  # v22's scene: each message and prompt goes through pbMessageDisplay, the paused one with its "\1". Its command menu
  # redefines index= without calling MenuBase's, and its fight menu is one object for the whole battle.
  class Visuals
    include SharedScene
    def pbDisplayMessage(msg, brief = false); pbMessageDisplay(nil, msg, true, proc { |_w| }); brief; end
    def pbDisplayPausedMessage(msg); pbMessageDisplay(nil, msg + "\1", true, proc { |_w| }); end
    def pbShowCommands(msg, _commands, default_value)
      pbMessageDisplay(nil, msg, true, proc { |_w| default_value })
    end
    def pbFightMenu(_idx_battler, _special_actions); end

    class MenuBase
      attr_reader :index
      attr_accessor :active
      def initialize(_viewport = nil); @index = 0; @visible = false; @active = false; end
      def index=(value); old_value = @index; @index = value; refresh if @index != old_value; end
      def refresh; end
    end

    class CommandMenu < MenuBase
      include Cursor
      attr_reader :commands
      def set_index_and_commands(new_index, new_commands)
        @commands = new_commands.compact.map { |cmd| [cmd] }
        @index = new_index.is_a?(Symbol) ? @commands.index { |command| command[0] == new_index } : new_index
        refresh
      end
      def command; @commands[@index][0]; end
      def index=(new_index)
        old_value = @index
        @index = new_index.is_a?(Symbol) ? @commands.index { |command| command[0] == new_index } : new_index
        refresh if @index != old_value
      end
    end

    class FightMenu < MenuBase
      include Cursor
      attr_reader :battler, :mega_evolution_state
      def initialize(_viewport = nil, _z = nil); @battler = nil; @mega_evolution_state = 0; super(); end
      def mega_evolution_state=(value); @mega_evolution_state = value; end
      def set_battler_and_index(new_battler, new_index); @battler = new_battler; @index = new_index; refresh; end
    end

    class TargetMenu < MenuBase
      include Cursor
      attr_reader :mode
      def initialize(_viewport = nil, _z = nil, _side_sizes = [2, 2]); @mode = 0; @texts = []; super(); end
      def set_texts_and_mode(texts, mode); @texts = texts; @mode = mode; refresh; end
    end

    class PokemonDataBox
      include DataBox
    end
  end

  # The other name of the scene, which an era's game does not define.
  OTHER = { :Scene => :Visuals, :Visuals => :Scene }.freeze

  # Evaluates the battle files, as the harness reads them, with stand_in under Battle::<name> and the other name gone
  # for the moment and the battle namespace resolved afresh; answers the hook chains bound to it, the bindings reported
  # missing and the namespace. All else the evaluation changed (the names, the namespace, other chains, the missing
  # list) is put back as it was.
  def self.bind(name, stand_in)
    hooks = PokeAccess::Hooks
    reader = PokeAccess::BattleScene
    chains = hooks.instance_variable_get(:@chains)
    chains_was = {}
    chains.each { |k, v| chains_was[k] = v.dup }
    missing = hooks.missing.dup
    ours = lambda { |key| key.start_with?("Battle::#{name}#", "Battle::#{name}::") }
    chains.delete_if { |k, _v| ours.call(k) }
    namespace_was = reader.instance_variable_get(:@namespace)
    reader.instance_variable_set(:@namespace, nil)
    verbose = $VERBOSE
    $VERBOSE = nil
    named(name => stand_in, OTHER[name] => nil) do
      FILES.each do |rel|
        path = File.join(Harness::ROOT, rel)
        eval(Harness.source(path), TOPLEVEL_BINDING, path)
      end
      [chains.select { |k, _v| ours.call(k) }, hooks.missing - missing, reader.namespace]
    end
  ensure
    $VERBOSE = verbose
    reader.instance_variable_set(:@namespace, namespace_was)
    (chains.keys - chains_was.keys).each do |key|
      unwrap(key) unless ours.call(key)
      chains.delete(key)
    end
    chains_was.each { |k, v| chains[k] = v }
    hooks.missing.replace(missing)
  end

  # Runs the block with Battle's constants as names gives them (a class, or nil to take the name away), put back after;
  # answers the block's value.
  def self.named(names)
    priors = names.keys.map { |n| [n, Battle.const_defined?(n, false) ? Battle.send(:remove_const, n) : nil] }
    names.each { |n, k| Battle.const_set(n, k) if k }
    yield
  ensure
    (priors || []).each do |n, k|
      Battle.send(:remove_const, n) if Battle.const_defined?(n, false)
      Battle.const_set(n, k) if k
    end
  end

  # Puts back the method a hook the evaluation added to some other class wrapped, the class's own again.
  def self.unwrap(key)
    cname, meth = key.split("#", 2)
    k = PokeAccess.const_at(cname)
    orig = "#{meth}__pa_orig_#{cname.gsub(/[^a-zA-Z0-9]/, '_')}"
    k.send(:alias_method, meth, orig) if k.is_a?(Module) && (k.method_defined?(orig) || k.private_method_defined?(orig))
  end

  # Runs the block with stand_in under Battle::<name> and the other name gone, the namespace naming it and the chains
  # bind kept attached, then puts back the names, the namespace and whatever chains held those keys before; answers
  # the block's value.
  def self.attached(name, stand_in, bound)
    reader = PokeAccess::BattleScene
    chains = PokeAccess::Hooks.instance_variable_get(:@chains)
    held = bound.keys.select { |k| chains.key?(k) }.map { |k| [k, chains[k]] }
    namespace_was = reader.instance_variable_get(:@namespace)
    reader.instance_variable_set(:@namespace, "Battle::#{name}")
    chains.update(bound)
    named(name => stand_in, OTHER[name] => nil) { yield }
  ensure
    bound.each_key { |k| chains.delete(k) }
    held.each { |k, v| chains[k] = v }
    reader.instance_variable_set(:@namespace, namespace_was)
  end
end
