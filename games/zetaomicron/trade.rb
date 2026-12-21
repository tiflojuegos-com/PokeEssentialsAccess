module PokeAccess
  # Zeta's online trade (Scene_Trade, 0170_Trade.rb, which the Connect menu opens once a partner accepts): the player's
  # team then the partner's, as icons under each team's painted heading ("<name>'s list", mylist), walked with left and
  # right (@index from 1, the partner's slots after the player's). Each slot moved to says what its icon shows, the
  # species or an egg, and its team's heading, the first one queued. An offer paints a data panel (show_information
  # for the player's, their_info for the partner's, before its question): its lines are said as painted, queued, with
  # the types its pictures show. The partner's team, once it arrives and their_list draws its icons, is said queued under
  # its heading. The info key keeps the slot or the panel. The scene's choices are messages core reads.
  module ZetaTrade
    # The focused slot as [Pokemon, its team's heading, place in that team, team size], or nil off both teams.
    def self.slot(scene)
      index = PokeAccess.ivar(scene, :@index)
      return nil unless index.is_a?(Integer) && index >= 1
      mine = ($Trainer.party rescue nil) || []
      return [mine[index - 1], heading(scene, 0), index, mine.length] if index <= mine.length
      theirs = PokeAccess.ivar(scene, :@theirparty) || []
      place = index - mine.length
      return nil if place > theirs.length
      [theirs[place - 1], heading(scene, 1), place, theirs.length]
    end

    # The heading mylist painted over a team (0 the player's, 1 the partner's), or nil before it is painted.
    def self.heading(scene, side)
      return nil unless @headings && @headings[0].equal?(scene)
      @headings[1][side]
    end

    # The focused slot's line: what its icon shows, its team's heading, then its place while positions are said.
    def self.line(scene)
      pk, team, place, size = slot(scene)
      return nil unless pk
      [icon(pk), team, PokeAccess::Verbosity.position(place, size)].compact.join(", ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # What a slot's icon shows: an egg where the game's own pbPokemonTradeFile picks the egg icon, else the species
    # (both 1.5.5.2 builds ship that egg case commented out, so an egg shows its species).
    def self.icon(pk)
      file = (Object.new.send(:pbPokemonTradeFile, pk.species, (pk.eggsteps rescue 0), pk.personalID) rescue nil)
      return PokeAccess::I18n.t(:pty_egg) if file.to_s =~ /egg/i
      PokeAccess.clean(PokeAccess::Data.species_name(pk.species).to_s)
    end

    # Says, queued, the partner's team as their_list draws it: its painted heading, then what each icon shows.
    def self.arrived(scene)
      theirs = (PokeAccess.ivar(scene, :@theirparty) || []).compact
      return if theirs.empty?
      PokeAccess.speak([heading(scene, 1)].concat(theirs.map { |pk| icon(pk) }).compact.join(", "), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Says the slot the selector stands on once per change, the first queued, and leaves it on the info key.
    def self.read(scene)
      PokeAccess::Cursor.announce(scene, :zo_trade, PokeAccess.ivar(scene, :@index), true, false) do
        text = line(scene)
        PokeAccess::Info.set_info(:text, text) if text
        text
      end
    end

    # Runs one of the scene's painting methods with its paint watched: :headings for mylist, or the overlay and the
    # Pokemon of a data panel.
    def self.watch(scene, what)
      was = @watch
      @watch = [scene, what]
      yield
    ensure
      @watch = was
    end

    # A pbDrawTextPositions batch: the team headings while mylist paints, or a data panel on its own overlay.
    def self.paint(args)
      return unless @watch
      scene, what = @watch
      rows = ((args[1] rescue nil) || []).map { |r| PokeAccess.clean((r[0] rescue "").to_s) }.reject { |t| t.empty? }
      if what == :headings
        @headings = [scene, rows]
      else
        overlay, pk = what
        return unless (args[0] rescue nil).equal?((PokeAccess.ivar(scene, overlay).bitmap rescue nil))
        panel(rows, pk)
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Says a data panel, queued, as painted: the name with its gender sign, the other lines in paint order, then the
    # types its pictures show; the info key keeps it.
    def self.panel(rows, pk)
      signs = rows.select { |t| t == "\342\231\202" || t == "\342\231\200" }
      rest = rows.reject { |t| signs.include?(t) }
      return if rest.empty?
      out = [[rest[0], signs[0]].compact.join(" ")]
      rest[1..-1].each { |t| out.push(t) }
      kinds = types(pk)
      out.push(PokeAccess::I18n.t(:zo_trade_types, :types => kinds)) if kinds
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

    # Says the scene's waiting box, queued, as an offer goes out.
    def self.waiting(scene)
      box = PokeAccess.ivar(scene, :@waiting)
      text = PokeAccess.clean((box.text rescue "").to_s)
      PokeAccess.speak(text, false) unless text.empty?
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  kernel("pbDrawTextPositions", :before) { |args, _result| PokeAccess::ZetaTrade.paint(args) }
  around("Scene_Trade", :mylist, :optional => true) do |scene, nxt, _a|
    PokeAccess::ZetaTrade.watch(scene, :headings) { nxt.call }
  end
  around("Scene_Trade", :show_information, :optional => true) do |scene, nxt, _a|
    result = PokeAccess::ZetaTrade.watch(scene, [:@overlay2, PokeAccess::ZetaTrade.offered(scene, true)]) { nxt.call }
    PokeAccess::ZetaTrade.waiting(scene)
    result
  end
  around("Scene_Trade", :their_info, :optional => true) do |scene, nxt, _a|
    PokeAccess::ZetaTrade.watch(scene, [:@overlay3, PokeAccess::ZetaTrade.offered(scene, false)]) { nxt.call }
  end
  after("Scene_Trade", :update_selector, :optional => true) { |scene, _r, _a| PokeAccess::ZetaTrade.read(scene) }
  after("Scene_Trade", :their_list, :optional => true) { |scene, _r, _a| PokeAccess::ZetaTrade.arrived(scene) }
  around("Scene_Trade", :main, :optional => true) do |_scene, nxt, _a|
    begin
      nxt.call
    ensure
      PokeAccess::Info.clear_text
    end
  end
end
