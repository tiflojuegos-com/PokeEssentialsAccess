module PokeAccess
  # The moves of Rejuvenation's summary and move relearner, painted with the type and power they have in the Pokemon's
  # hands (pbMoveSummaryType and pbMoveSummaryPower: Hidden Power, Return, an ability or a crest that turns them), not
  # the move's own.
  module RejuvSummaryMoves
    # A move as painted for a Pokemon, with what the shared move line asks of one.
    Shown = Struct.new(:move, :name, :type, :basedamage, :category, :accuracy, :pp, :totalpp)

    # The move painted for a Pokemon.
    # param held the Pokemon's own copy, with its PP; nil for one it would learn
    def self.paint(id, pk, power, held = nil)
      data = $cache.moves[id]
      Shown.new(id, PokeAccess::Data.move_name(id), pbMoveSummaryType(held || data, pk), power, data.category, data.accuracy,
                held ? held.pp : data.maxpp, held ? held.totalpp : data.maxpp)
    end

    # Runs a block with the Pokemon whose moves it words.
    def self.owned_by(pk)
      was = @owner
      @owner = pk
      yield
    ensure
      @owner = was
    end

    # The name of the type painted beside a move, or the one given where nobody holds it.
    def self.type_name(move, given)
      return given unless @owner && move
      PokeAccess::Data.type_name(pbMoveSummaryType(move, @owner)) || given
    rescue StandardError => e
      PokeAccess.swallowed(e)
      given
    end

    # The summary's move of that id, held or about to be learnt, or nil for an id that names none.
    def self.detail(pk, id)
      return nil unless pk && $cache.moves[id]
      held = pk.moves.find { |m| m && m.move == id }
      paint(id, pk, pbMoveSummaryPower(held || $cache.moves[id], pk), held)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The relearner's line for a move, whose power is the move's own there; nil where no Pokemon is being taught.
    def self.taught(id, reading)
      return nil unless @owner && $cache.moves[id]
      PokeAccess::Info.move_info(paint(id, @owner, $cache.moves[id].basedamage), reading)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  override("PokeAccess::Summary", :moves_text) do |_mod, original, args|
    PokeAccess::RejuvSummaryMoves.owned_by(args[0]) { original.call }
  end

  override("PokeAccess::MoveInfo", :painted) do |_mod, original, args|
    args[2] = PokeAccess::RejuvSummaryMoves.type_name(args[0], args[2])
    original.call
  end

  override("PokeAccess::Info", :move_by_id_info) do |_mod, original, args|
    shown = PokeAccess::RejuvSummaryMoves.detail(args[0], args[1])
    next original.call unless shown
    PokeAccess::Info.set_info(:move, shown)
    PokeAccess::Info.move_info(shown, args[2])
  end

  override("PokeAccess::MoveRelearnerGen6", :detail) do |_mod, original, args|
    PokeAccess::RejuvSummaryMoves.owned_by(PokeAccess.ivar(args[0], :@pokemon)) { original.call }
  end

  override("PokeAccess::MoveInfo", :by_id_via_data) do |_mod, original, args|
    PokeAccess::RejuvSummaryMoves.taught(args[0], args[1]) || original.call
  end
end
