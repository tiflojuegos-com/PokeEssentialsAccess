# Reminiscencia's move relearner (MoveRelearnerScene): an override of the core gen-6 reader says the focused row as core
# does with its Heart Scale cost (the scales in hand on opening), and pbDrawMoveList publishes the move's detail.
module PokeAccess
  module ReminMoveRelearner
    # The move id focused in the relearner list, or nil (the shared MoveList traversal).
    def self.focused_id(scene)
      PokeAccess::MoveList.focused_id(scene)
    end

    # The whole line the info key reads for the focused move, with its cost.
    def self.detail_text(scene)
      move_id = focused_id(scene)
      base = move_id && PokeAccess::MoveInfo.by_id_via_data(move_id)
      return nil if base.nil? || base.to_s.empty?
      [base, cost_text(scene, move_id)].compact.join(" ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The Heart Scales a move costs here, as its row writes it under the name, or nil.
    def self.cost_text(scene, move_id)
      movedata = (PBMoveData.new(move_id) rescue nil)
      n = movedata && (scene.send(:moveCost, movedata.category, movedata.basedamage, move_id) rescue nil)
      n && PokeAccess::I18n.t(:rem_heartscale_cost, :n => n, :item => PokeAccess::I18n.t(:rem_heartscale_name))
    end

    # The focused row at the learn move reading's level, led by its Pokemon as core leads it: the move with its place and,
    # from medium, its cost after the name; the first one after the screen opens comes after the Heart Scales in hand.
    def self.row_text(scene, move_id)
      name = PokeAccess::Data.move_name(move_id).to_s
      rest = PokeAccess::MoveInfo.by_id_via_data(move_id, :learn_move).to_s[name.length..-1]
      _row, idx, count = PokeAccess::MoveList.focused_row(scene)
      entry = PokeAccess::Verbosity.list_entry(name, idx + 1, count)
      cost = PokeAccess::Verbosity.keep?(:learn_move, :medium) ? cost_text(scene, move_id) : nil
      line = PokeAccess::MoveList.led(scene, "#{[entry, cost].compact.join(", ")}#{rest}")
      return line if PokeAccess.ivar(scene, :@access_rem_opened)
      scene.instance_variable_set(:@access_rem_opened, true)
      have = ($PokemonBag.pbQuantity(:HEARTSCALE) rescue nil)
      have ? "#{PokeAccess::I18n.t(:rem_scales, :n => have)}. #{line}" : line
    end

    # Publishes the focused move detail so the info key reads this menu instead of the previous screen.
    def self.sync_info(scene)
      text = detail_text(scene)
      return if text.nil? || text.to_s.empty?
      PokeAccess::Info.set_info(:text, text)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("reminiscencia") do
  override(PokeAccess::MoveRelearnerGen6, :detail) do |_mod, _original, args|
    scene = args[0]
    id = (PokeAccess::MoveRelearnerGen6.focused_id(scene) rescue nil)
    if id
      waits = !PokeAccess.ivar(scene, :@access_rem_opened) || PokeAccess::Menus.read_queued?(scene)
      PokeAccess.speak(PokeAccess::ReminMoveRelearner.row_text(scene, id), !waits)
    end
  end

  after("MoveRelearnerScene", :pbDrawMoveList) do |scene, _result, _args|
    PokeAccess::ReminMoveRelearner.sync_info(scene)
  end
  clear_info_on("MoveRelearnerScene", :pbEndScene)
end
