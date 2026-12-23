# What tells an engine's era to the code that asks for a method of its own, put on for a test and taken off after.
module EngineHelpers
  # Runs the block as on an engine from Essentials 21.1 on, whose PokemonGlobalMetadata has forced_movement?.
  def with_forced_steps
    own = !Object.const_defined?(:PokemonGlobalMetadata)
    Object.const_set(:PokemonGlobalMetadata, Class.new) if own
    PokemonGlobalMetadata.send(:define_method, :forced_movement?) { false }
    yield
  ensure
    PokemonGlobalMetadata.send(:remove_method, :forced_movement?)
    Object.send(:remove_const, :PokemonGlobalMetadata) if own
  end

  # Runs the block as in a game with a function of this name of its own (Essentials 17 brought pbCheckHiddenMoveBadge).
  def with_function(name)
    Object.send(:define_method, name) { |*_a| true }
    Object.send(:private, name)
    yield
  ensure
    Object.send(:remove_method, name)
  end
end
