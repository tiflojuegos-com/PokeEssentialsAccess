module PokeAccess
  # Reborn's online trade (Online/Trade.rb), its edited copy of the system plugins/online_trade.rb reads: two teams of
  # six places, the empty ones walked too. Each slot, the partner's team as it arrives and an offer turned down are said
  # as that reader says them (core's TradeTeams), in place of the species alone that the game hands its own reader. A
  # member offered paints its card on the player's half (show_information: name, level, held item, sex sign, the four
  # moves, ability and, beside the name, its types), said as a Pokemon choice: the name, then the types from medium, the
  # rest in full. The partner's offer (their_info) is said by the game's reader, relayed, with the types it leaves out.
  # An egg paints no card, so either offer says it is one and no more. A wait, a picture or a window with one word, is
  # said as it comes up, there and on the connection screen (Connect).
  module RebornTrade
    # The places each team has on the screen.
    PLACES = 6
    # Where show_information draws the first type picture, beside the name: the card says the types there.
    TYPES_AT = [186, 4]
    # What takes the lobby's wait down to ask or tell something and may put it up again before its next update.
    LOBBY_TURNS = [:tradeorbattle, :initiate_trade, :offer_field, :initiate_battle]

    # What a slot's icon shows: an egg, or the species as the game words it.
    def self.icon(pk)
      return PokeAccess::Party.egg_word(pk) if PokeAccess::Summary.egg?(pk)
      PokeAccess.clean(getMonName(pk.species, pk.form).to_s)
    end

    # The slot under the selector as TradeTeams.read takes it: @index runs over the player's places, then the partner's.
    def self.slot(scene)
      index = PokeAccess.ivar(scene, :@index)
      return nil unless index.is_a?(Integer) && index >= 1
      side, at = (index - 1).divmod(PLACES)
      team = side == 0 ? PokeAccess::Engine.player.party : (PokeAccess.ivar(scene, :@theirparty) || [])
      [team[at] ? icon(team[at]) : PokeAccess::I18n.t(:pc_empty), side, at + 1, PLACES]
    end

    # Says the slot the selector stands on (TradeTeams.read).
    def self.read(scene)
      PokeAccess::TradeTeams.read(scene, PokeAccess.ivar(scene, :@index)) { slot(scene) }
    end

    # The party member the selector is on, the one offered.
    def self.offered(scene)
      idx = PokeAccess.ivar(scene, :@index)
      idx.is_a?(Integer) && idx >= 1 ? (PokeAccess::Engine.player.party[idx - 1] rescue nil) : nil
    end

    # The card as [text, level] parts: what it paints top to bottom, the types beside the name, the empty move slots
    # left out; the name said from brief, the types from medium, the rest in full. An egg's, which paints nothing, is
    # the egg its icon shows.
    # param pairs the rows the card painted, as PaintCapture.sample gives them
    def self.card(pairs, pk)
      return [[icon(pk), :brief]] if PokeAccess::Summary.egg?(pk)
      rows = pairs.reject { |r| PokeAccess::Menus.placeholder?(PokeAccess.clean(r[0])) }
      types = PokeAccess::DataRV.pokemon_types(pk)
      typed = types.empty? ? nil : PokeAccess::I18n.t(:pc_types, :t => types.join(" "))
      rows.push([typed, :types, TYPES_AT[0], TYPES_AT[1]]) if typed
      said = PokeAccess::PaintCapture.laid_out(rows).map { |t| PokeAccess.clean(t) }.reject { |t| t.empty? }
      name = said.index(PokeAccess.clean(pk.name.to_s))
      said.each_with_index.map { |t, i| [t, i == name ? :brief : (t == typed ? :medium : :full)] }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # Paints the player's card, then says it at the Pokemon choice's level, cutting in, and keeps it whole on the info
    # key and Ctrl+T.
    def self.offer(scene)
      pk = offered(scene)
      r = nil
      pairs = PokeAccess::PaintCapture.sample { r = yield }
      parts = card(pairs, pk)
      PokeAccess.speak(PokeAccess::Verbosity.info_line(:pokemon_choice, parts, ", "), true) unless parts.empty?
      r
    end

    # Runs the partner's offer with what the game hands its reader said and left on the info key, its Pokemon at hand for
    # offer_line. It takes the wait down first, and an offer accepted brings it up again within the same update: a wait
    # of its own.
    def self.offering(scene)
      wait(scene, nil)
      @offer = PokeAccess.ivar(scene, :@theirchosen)
      PokeAccess::OwnVoiceRV.relayed(false, :kept) { yield }
    ensure
      @offer = nil
    end

    # A line of the game's reader as said: its species of an offer with the types painted beside it; of an egg, whose
    # data is not painted, the line that opens the offer and the egg in the species' place, nil for the rest.
    def self.offer_line(line)
      return line unless @offer
      species = line.to_s =~ /\ASpecies:/
      return species ? icon(@offer) : line.to_s[/\A.*Offered:\z/] if PokeAccess::Summary.egg?(@offer)
      types = species ? PokeAccess::DataRV.pokemon_types(@offer) : []
      types.empty? ? line : "#{line}, #{PokeAccess::I18n.t(:pc_types, :t => types.join(' '))}"
    end

    # Says a wait once as its picture or window comes up.
    # param shown the sprite or window that says it
    def self.wait(scene, shown)
      up = shown && shown.visible ? true : false
      return unless PokeAccess::Cursor.changed?(scene, :online_wait, up) && up
      PokeAccess.speak(PokeAccess::I18n.t(:rv_online_waiting), false)
    end
  end
end

PokeAccess::Verbosity.define_reading(:pokemon_choice, :vb_pokemon_choice, :vbh_pokemon_choice, :pokemon)

PokeAccess::Game.define("reborn") do
  around("Scene_Trade", :mylist, :optional => true) do |scene, nxt, _a|
    r = PokeAccess::TradeTeams.headed(scene) { nxt.call }
    PokeAccess::RebornTrade.read(scene)
    r
  end
  after("Scene_Trade", :update_selector, :optional => true) { |scene, _r, _a| PokeAccess::RebornTrade.read(scene) }
  around("Scene_Trade", :check_input, :optional => true) do |scene, nxt, _a|
    PokeAccess::TradeTeams.asking(scene, PokeAccess::RebornTrade) { nxt.call }
  end
  after("Scene_Trade", :their_list, :optional => true) do |scene, _r, _a|
    PokeAccess::TradeTeams.arrived(scene, PokeAccess.ivar(scene, :@theirparty).map { |pk| PokeAccess::RebornTrade.icon(pk) })
  end
  after("Scene_Trade", :trade_declined, :optional => true) { |scene, _r, _a| PokeAccess::TradeTeams.declined(scene) }

  around("Scene_Trade", :show_information, :optional => true) do |scene, nxt, _a|
    PokeAccess::RebornTrade.offer(scene) { nxt.call }
  end
  around("Scene_Trade", :their_info, :optional => true) do |scene, nxt, _a|
    PokeAccess::RebornTrade.offering(scene) { nxt.call }
  end
  override("PokeAccess::OwnVoiceRV", :relay) do |_mod, original, args|
    args[0] = PokeAccess::RebornTrade.offer_line(args[0])
    args[0] && original.call
  end

  after("Scene_Trade", :update, :optional => true, :hook_container => true) do |scene, _r, _a|
    PokeAccess::RebornTrade.wait(scene, PokeAccess.ivar(scene, :@waiting))
  end
  after("Connect", :update, :optional => true, :hook_container => true) do |scene, _r, _a|
    PokeAccess::RebornTrade.wait(scene, PokeAccess.ivar(scene, :@waitgraph))
  end
  PokeAccess::RebornTrade::LOBBY_TURNS.each do |meth|
    before("Connect", meth, :optional => true) { |scene, _a| PokeAccess::RebornTrade.wait(scene, nil) }
  end

  after("Scene_Trade", :main, :optional => true, :hook_container => true) { |_s, _r, _a| PokeAccess::Info.clear_text }
end
