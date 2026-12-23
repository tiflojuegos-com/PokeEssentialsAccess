# Alexandre's simple trade system (Scene_Trade), which the online menu opens once a partner accepts: Zeta, Omicron and
# Insurgence. Reborn edits its own copy (games/reborn/online_trade.rb); what both say of the teams is core's TradeTeams.
module PokeAccess
  # The player's team then the partner's, as icons under each team's painted heading ("<name>'s list", mylist), walked
  # with the arrows (@index from 1, the partner's slots after the player's), the first said as they are drawn, before the
  # partner's team comes. Each slot moved to says what its icon shows, the species or an egg, and its team's heading, the
  # first one queued, and again after the menu opened on it. An offer paints a data panel (show_information for the
  # player's, their_info for the partner's, before its question): its lines are said as painted, queued, with the types
  # and the ball its pictures show. The partner's team, once it arrives and their_list draws its icons, is said queued
  # under its heading. The info key keeps the slot or the panel. The scene's choices are messages core reads.
  module OnlineTrade
    # The focused slot as TradeTeams.read takes it, or nil off both teams.
    def self.slot(scene)
      index = PokeAccess.ivar(scene, :@index)
      return nil unless index.is_a?(Integer) && index >= 1
      mine = ($Trainer.party rescue nil) || []
      own = index <= mine.length
      team = own ? mine : (PokeAccess.ivar(scene, :@theirparty) || [])
      place = own ? index : index - mine.length
      pk = team[place - 1]
      pk && [icon(pk), own ? 0 : 1, place, team.length]
    end

    # What a slot's icon shows: an egg where the game's own pbPokemonTradeFile picks the egg icon, else the species
    # (the copies known ship that egg case commented out, so an egg shows its species).
    def self.icon(pk)
      file = (Object.new.send(:pbPokemonTradeFile, pk.species, (pk.eggsteps rescue 0), pk.personalID) rescue nil)
      return PokeAccess::I18n.t(:pty_egg) if file.to_s =~ /egg/i
      PokeAccess.clean(PokeAccess::Data.species_name(pk.species).to_s)
    end

    # Says the slot the selector stands on (TradeTeams.read).
    def self.read(scene)
      PokeAccess::TradeTeams.read(scene, PokeAccess.ivar(scene, :@index)) { slot(scene) }
    end

    # Runs what paints a data panel with that paint read: the panel's overlay, by its ivar, and the Pokemon it shows.
    def self.watch(scene, overlay, pk)
      was = @watch
      @watch = [scene, overlay, pk]
      yield
    ensure
      @watch = was
    end

    # A pbDrawTextPositions batch: the data panel being painted, when it lands on its own overlay.
    def self.paint(args)
      return unless @watch
      scene, overlay, pk = @watch
      return unless (args[0] rescue nil).equal?((PokeAccess.ivar(scene, overlay).bitmap rescue nil))
      panel(((args[1] rescue nil) || []).map { |r| PokeAccess.clean((r[0] rescue "").to_s) }.reject { |t| t.empty? }, pk)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A painted gender sign, which Insurgence follows with a stray "f0".
    SIGN = /\A(\342\231\202|\342\231\200)(?:f0)?\s*\z/

    # Says a data panel, queued, as painted: the name with its gender sign, the other lines in paint order, then the
    # types and the ball its pictures show; the info key keeps it.
    def self.panel(rows, pk)
      signs = rows.select { |t| t =~ SIGN }
      rest = rows.reject { |t| signs.include?(t) }
      return if rest.empty?
      out = [[rest[0], signs[0] && signs[0][SIGN, 1]].compact.join(" ")]
      rest[1..-1].each { |t| out.push(t) }
      kinds = types(pk)
      out.push(PokeAccess::I18n.t(:online_trade_types, :types => kinds)) if kinds
      ball = PokeAccess::Summary.ball_name(pk)
      out.push(PokeAccess::I18n.t(:sum_ball, :b => ball)) if ball
      text = out.join(", ")
      PokeAccess::Info.set_info(:text, text)
      PokeAccess.speak(text, false)
    end

    # The Pokemon's types as the game names them, its second only when it differs, as the panel draws them; nil when
    # they cannot be read.
    def self.types(pk)
      ids = [(pk.type1 rescue nil), (pk.type2 rescue nil)].compact.uniq
      names = ids.map { |t| (PBTypes.getName(t) rescue nil) }.compact.map { |n| PokeAccess.clean(n.to_s) }
      names.empty? ? nil : names.join(", ")
    end

    # The Pokemon a panel describes: the player's focused one, or the partner's offer.
    def self.offered(scene, mine)
      return PokeAccess.ivar(scene, :@theirchosen) unless mine
      ($Trainer.party[PokeAccess.ivar(scene, :@index) - 1] rescue nil)
    end

    # Says the scene's waiting box, queued, as an offer goes out or the partner's is accepted.
    def self.waiting(scene)
      box = PokeAccess.ivar(scene, :@waiting)
      text = PokeAccess.clean((box.text rescue "").to_s)
      PokeAccess.speak(text, false) unless text.empty?
    end
  end
end

trade = PokeAccess::OnlineTrade
PokeAccess::Hooks.wrap_kernel("pbDrawTextPositions", "online_trade", :before) { |args, _result| trade.paint(args) }
PokeAccess::Hooks.around_hook("Scene_Trade", :mylist, :optional => true) do |scene, nxt, _a|
  result = PokeAccess::TradeTeams.headed(scene) { nxt.call }
  trade.read(scene)
  result
end
PokeAccess::Hooks.around_hook("Scene_Trade", :show_information, :optional => true) do |scene, nxt, _a|
  result = trade.watch(scene, :@overlay2, trade.offered(scene, true)) { nxt.call }
  trade.waiting(scene)
  result
end
PokeAccess::Hooks.around_hook("Scene_Trade", :their_info, :optional => true) do |scene, nxt, _a|
  result = trade.watch(scene, :@overlay3, trade.offered(scene, false)) { nxt.call }
  trade.waiting(scene) if (PokeAccess.ivar(scene, :@waiting).visible rescue false)
  result
end
PokeAccess::Hooks.after_hook("Scene_Trade", :update_selector, :optional => true) { |scene, _r, _a| trade.read(scene) }
PokeAccess::Hooks.around_hook("Scene_Trade", :check_input, :optional => true) do |scene, nxt, _a|
  PokeAccess::TradeTeams.asking(scene, trade) { nxt.call }
end
PokeAccess::Hooks.after_hook("Scene_Trade", :their_list, :optional => true) do |scene, _r, _a|
  theirs = (PokeAccess.ivar(scene, :@theirparty) || []).compact
  PokeAccess::TradeTeams.arrived(scene, theirs.map { |pk| trade.icon(pk) })
end
PokeAccess::Hooks.after_hook("Scene_Trade", :trade_declined, :optional => true) do |scene, _r, _a|
  PokeAccess::TradeTeams.declined(scene)
end
PokeAccess::Hooks.around_hook("Scene_Trade", :main, :optional => true) do |_scene, nxt, _a|
  begin
    nxt.call
  ensure
    PokeAccess::Info.clear_text
  end
end
