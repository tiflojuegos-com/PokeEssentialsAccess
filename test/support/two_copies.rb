# Two copies of the game open over the same files, each with its own state in the mod's modules, and what is left of a
# change made in one after the other saves. Run under this Ruby (persistence_test.rb) and a real 1.8.7 (files_187.rb).
class OtherCopy
  # Opens another copy: the modules mods with nothing loaded, Config with its values as they stand, then the block.
  def initialize(*mods, &opening)
    @mods = mods
    @kept = mods.map { |mod| mod == PokeAccess::Config ? copied(state(mod)) : {} }
    run(&opening)
  end

  # Runs the block in that copy.
  def run
    here = @mods.map { |mod| state(mod) }
    put(@kept)
    yield
  ensure
    @kept = @mods.map { |mod| state(mod) }
    put(here)
  end

  private

  def state(mod)
    out = {}
    mod.instance_variables.each { |ivar| out[ivar] = mod.instance_variable_get(ivar) }
    out
  end

  def copied(ivars)
    out = {}
    ivars.each { |ivar, value| out[ivar] = value.is_a?(Hash) ? value.dup : value }
    out
  end

  def put(states)
    @mods.each_with_index do |mod, i|
      (mod.instance_variables - states[i].keys).each { |ivar| mod.send(:remove_instance_variable, ivar) }
      states[i].each { |ivar, value| mod.instance_variable_set(ivar, value) }
    end
  end
end

module TwoCopies
  # What this copy does, what the other, opened then, does after it, and the lines wanted once this one saves another
  # entry: [name, store, here, there, lines].
  CASES = [
    ["deleted here, put back there", :Marks,
     lambda { |s| s.set(1, 1, 1, "Tienda"); s.delete(1, 1, 1) }, lambda { |s| s.set(1, 1, 1, "Tienda") },
     ["1:1,1=Tienda", "2:2,2=Mina"]],
    ["created here, deleted there", :Marks,
     lambda { |s| s.set(1, 1, 1, "Tienda") }, lambda { |s| s.delete(1, 1, 1) }, ["2:2,2=Mina"]],
    ["hidden and shown here, hidden there", :Tags,
     lambda { |s| s.set_hidden(1, 7, true); s.set_hidden(1, 7, false) }, lambda { |s| s.set_hidden(1, 7, true) },
     ["1:7=\thide", "2:2=Mina"]],
    ["hidden here, shown there", :Tags,
     lambda { |s| s.set_hidden(1, 7, true) }, lambda { |s| s.set_hidden(1, 7, false) }, ["2:2=Mina"]],
    ["changed here, changed back there", :Marks,
     lambda { |s| s.set(1, 1, 1, "Tienda"); s.set(1, 1, 1, "Mercado") }, lambda { |s| s.set(1, 1, 1, "Tienda") },
     ["1:1,1=Tienda", "2:2,2=Mina"]]
  ]

  # The lines a case of CASES leaves in its file.
  def self.play(row)
    store = PokeAccess.const_get(row[1])
    row[2].call(store)
    OtherCopy.new(store) { row[3].call(store) }
    row[1] == :Marks ? store.set(2, 2, 2, "Mina") : store.set(2, 2, "Mina")
    data_lines(store::FILE)
  end

  # The volume, the language and the x button's key the ini holds once the other copy, opened after this one saved a
  # volume and a key, saves others, and this one, just closing the menu, then changing the language, saves twice.
  def self.settings
    config, settings = PokeAccess::Config, PokeAccess::Settings
    settings.apply
    config.audio3d_volume = 60
    config.rebinds[:x] = 65
    settings.write
    OtherCopy.new(settings, config) do
      settings.apply
      config.audio3d_volume = 80
      config.rebinds[:x] = 70
      settings.write
    end
    settings.write
    config.language = :en
    settings.write
    data_lines(settings::FILE).select { |line| line =~ /\A(audio3d_volume|language|bind_x)=/ }.sort
  end

  def self.data_lines(path)
    File.readlines(path).map { |line| line.chomp }.reject { |line| line[0, 1] == "#" }
  end
end
