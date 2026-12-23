# Uranium's devices stand in for a Pokemon that knows a field move, the move's badge still asked (its
# PField_HiddenMoves): boxing gloves for Rock Smash, the power glove for Strength, a surfboard for Surf, a climbing pick
# for Waterfall and scuba gear for Dive. Playing as L (outfit 1), Strength wants no badge but a power cell. Dead coral is
# broken with Coral Break or the Marine Drill, once the badge of Rock Smash is won (Kernel.pbCoralBreak).
PokeAccess::Game.define("uranium") do
  field_move_tool(:ROCKSMASH, :BOXINGGLOVES)
  field_move_tool(:STRENGTH, :POWERGLOVE)
  field_move_tool(:SURF, :SURFBOARD)
  field_move_tool(:WATERFALL, :CLIMBINGPICK)
  field_move_tool(:DIVE, :SCUBAGEAR)
  field_move_tool(:CORALBREAK, :MARINEDRILL)
  coral = { :move => :CORALBREAK }
  field_gate(/\bpbCoralBreak\b/, :ura_n_dead_coral, :CORALBREAK)
  clearing_means(:CORALBREAK, lambda { PokeAccess::FieldMoves.clearer(coral) }) { PokeAccess::FieldMoves.can?(:CORALBREAK) }
  override("PokeAccess::FieldMoves", :badge_for) do |_mod, original, args|
    args[0] = :ROCKSMASH if args[0] == :CORALBREAK
    original.call
  end

  # Its Surf asks the surfer's whole step, and starts from no bridge nor neutral tile (surfTileCheckPassed?).
  override("PokeAccess::World::Probe", :surfs_from?) do |mod, _original, args|
    mod.surfs_across?(*args) && ![:bridge, :neutral].include?(PokeAccess::World::Terrain.kind(args[0], args[1], true))
  end

  # Its falls carry down from their waterfall tiles, never from a crest (onStepTakenFieldMovement, 0101__ PField_Field).
  PokeAccess::Routes::Moves.crestless_falls!

  override("PokeAccess::FieldMoves", :can?) do |_mod, original, args|
    base = original.call
    fm = PokeAccess::FieldMoves
    next base unless args[0] == :STRENGTH && base == false && (PokeAccess::Engine.player.outfit rescue nil) == 1
    fm.badge_ok?(:STRENGTH) ? base : fm.bag_has?(:POWERCELL)
  end
end
