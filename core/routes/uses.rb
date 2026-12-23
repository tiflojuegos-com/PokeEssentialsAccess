module PokeAccess
  module Routes
    # What stands in the way until it is used: a solid event the player sees and works with the action button, or a
    # trainer still to battle, whose page, answered yes, leaves it stopping nobody (an item ball picked up, a Pokemon
    # fought, a door its card opens, a trainer who goes once beaten).
    # The assisted searches set them aside as they do the field-move obstacles, each with a gate of its own (gate), on a
    # map where one of them keeps the player from ground they cannot walk to (opening?).
    module Uses
      # The commands and script calls that may leave an event on another page, or erase it.
      TURNS = [121, 123, 116]
      TURN_SCRIPT = /\bpbSetSelfSwitch\b|\bpbEraseThisEvent\b|\bpbSetEventTime\b|\bsetTempSwitchOn\b|\$game_self_switches\[\[/
      # Sheets drawn as an item ball ("Object ball", "BWPokeball", "itemball3"), and no "caballero" nor "balloon".
      BALL_SHEET = /(?:\A|item|object|pok.{1,2}|[\s_.-])balls?(?![a-z]{2})/i
      # What the locator calls one its profile names by its sheet, in the six languages.
      BALL_NAME = /\Apok.{1,2}\s?(?:ball|bola)\z/i
      EMPTY = {}.freeze

      @opening = nil
      @aside = nil
      @spared = nil

      # Forgets whether one opens the way.
      def self.forget; @opening = nil; end

      # The events in the way until used, by the key of each tile they cover, from each event's :use facet; kept until
      # an event changes.
      def self.index
        PokeAccess::World::Events.summary(:use) do
          idx = {}
          PokeAccess::World::Events.records.each do |r|
            next unless candidate?(r) && PokeAccess::World::Events.facet(r, :use)
            r.tiles.each { |x, y| idx[Routes.pkey(x, y)] ||= r.ev }
          end
          idx
        end
      end

      # Runs the block with the events of index, when one opens the way, as those an assisted search sets aside
      # (standing); it gets them.
      def self.set_aside
        was = @aside
        all = opening? ? index : EMPTY
        @aside = @spared ? all.reject { |_k, ev| ev.equal?(@spared) } : all
        yield @aside.values
      ensure
        @aside = was
      end

      # Runs the block with the one on (x,y), if any, left standing: a target is acted on as it stands, not walked over.
      def self.sparing(x, y)
        was = @spared
        @spared = opening? ? index[Routes.pkey(x, y)] : nil
        yield
      ensure
        @spared = was
      end

      # Runs the block with all of them left standing: what a push would have to go round (Pushes) stays a wall to it.
      def self.left_standing
        was = @aside
        @aside = EMPTY
        yield
      ensure
        @aside = was
      end

      # The gate of what stands on (x,y) set aside by the assisted search under way, or nil: used with the action
      # button, with :battle when it fights, or, a trainer, walked into for the battle.
      def self.gate(x, y)
        ev = standing[Routes.pkey(x, y)]
        return nil unless ev
        g = { :kind => :field, :label => :loc_object, :ev => ev, :x => x, :y => y }
        return g.merge!(:bump => true) unless PokeAccess.ivar(ev, :@trigger).to_i == 0
        r = PokeAccess::World::Events.record_of(ev)
        g[:use] = true
        g[:battle] = true if r && PokeAccess::World::Events.facet(r, :use) == :battle
        g
      end

      # The solid events no one sees that a touch sends away for good (the line of a scene): the walks go through them as
      # over plain ground, where the player meets them as anyone would. Kept until an event changes.
      def self.unseen
        PokeAccess::World::Events.summary(:unseen_line) do
          list = PokeAccess::World::Events.records.select { |r| PokeAccess::World::Events.facet(r, :unseen_line) }
          list.map { |r| r.ev }
        end
      end

      # One event's :unseen_line facet: true for one that unseen lists, else nil.
      def self.unseen_facet(r)
        return nil unless [1, 2].include?(r.trigger) && !r.through && !r.char.to_s.empty?
        return nil if PokeAccess::Locator.shown?(r.ev)
        ways(r, false).all? { |o| goes?(r.ev, o) } || nil
      end

      # The events the assisted search under way sets aside (index), empty outside one.
      def self.standing; @aside || EMPTY; end

      # True when one that opens the way, as last told, stands on the tile of key, set aside or not.
      def self.marked?(key); @opening && @opening[1] && index[key] ? true : false; end

      # True when one of them stands beside ground the player walks to and before ground they cannot: told once the
      # regions on foot are all walked, and kept while they and the player's zone stand. Inside set_aside, as it was then.
      def self.opening?
        return !@aside.empty? if @aside
        reg = Regions.for(:foot, false)
        return false unless reg.done?
        key = [reg.serial, reg.version, reg.zone]
        return @opening[1] if @opening && @opening[0] == key
        was = @opening ? @opening[1] : false
        now = divides?(reg)
        Moves.forget_classes unless was == now
        @opening = [key, now]
        now
      end

      # True when one of the events that may go away stands so (parts?) and does go away when used (the :use facet, read
      # only for those that do).
      def self.divides?(reg)
        events = PokeAccess::World::Events
        list = events.records.select { |r| candidate?(r) && seems?(r) }
        return false if list.empty?
        parting = PokeAccess::World::Probe.lend_through(list.map { |r| r.ev }) { list.select { |r| parts?(r, reg) } }
        parting.any? { |r| events.facet(r, :use) }
      end

      # True when, with the events that may go away lent through, a tile of r is stepped onto from ground the regions
      # reach, and stepped off onto a tile they do not or beside something they give no way to act on.
      def self.parts?(r, reg)
        probe = PokeAccess::World::Probe
        near = false
        far = false
        r.tiles.each do |x, y|
          DIRS.each do |dx, dy, d|
            nx = x + dx
            ny = y + dy
            next if PokeAccess::World::Terrain.outside?(nx, ny)
            if reg.known([[nx, ny]])[0] == :yes then near ||= probe.step?(nx, ny, 10 - d)
            else far ||= probe.step?(x, y, d) || cut_off?(nx, ny, reg)
            end
          end
        end
        near && far
      end

      # True when an event worked by the player stands on (x,y) and the regions reach no tile it is acted on from.
      def self.cut_off?(x, y, reg)
        PokeAccess::World::Events.at(x, y).any? { |r| r.trigger == 0 && !r.through } &&
          reg.known(PokeAccess::Pathfinder.reach_tiles(x, y))[0] != :yes
      end

      # True for an event that may go away when used, as far as its record and its commands tell: solid, drawn, worked by
      # the action button or a trainer still to battle, and with something that turns its page, and neither a field-move
      # obstacle, a pushable nor a piece of a declared puzzle.
      def self.candidate?(r)
        return false if r.through || (r.char.to_s.empty? && r.tile.to_i <= 0)
        return false unless r.trigger == 0 || Sight.trainer?(r)
        list = PokeAccess.ivar(r.ev, :@list)
        return false unless list.is_a?(Array) && list.any? { |c| turns?(c) }
        events = PokeAccess::World::Events
        events.facet(r, :gate).nil? && events.facet(r, :push).nil? && PokeAccess::World::Mechanics.piece_of(r.ev).nil?
      end

      # True for a command that may turn the page of the event running it.
      def self.turns?(c)
        TURNS.include?((c.code rescue 0)) || !(Effects.script_of(c) =~ TURN_SCRIPT).nil?
      end

      # One event's :use facet: :battle or :use when, used from any side and answered yes, it stops nobody any more
      # (goes?), as a battle comes first or not, and the player may be told so (seems?); else nil. Without the puzzle assist
      # a wild Pokemon taken for an item is used as one, with no word of the battle: a silence there would tell it apart.
      def self.facet(r)
        return nil unless seems?(r)
        done = ways(r, true)
        return nil unless done.all? { |o| goes?(r.ev, o) && (r.trigger == 0 || o.battle) }
        return :use unless done.any? { |o| o.battle }
        return :battle if PokeAccess::Puzzles.assist? || seems_wild?(r)
        seems_item?(r) ? :use : nil
      end

      # What the event's page does started from each of its four sides, answered yes with act.
      def self.ways(r, act)
        [2, 4, 6, 8].map do |d|
          dd = PokeAccess::DIR_DELTA[d]
          PokeAccess::EventPages.outcome(r.ev, d, [r.x - dd[0], r.y - dd[1]], act)
        end
      end

      # True when a page walked so (o) ends with its event erased, or on a page that stops nobody, with the player where
      # they were.
      def self.goes?(ev, o)
        return false if o.nil? || o.unknown || o.transfer || o.move
        o.erased || Effects.gone_after?(ev, o.sets)
      end

      # True when the screen shows that r goes once used: what looks like an item lying there (seems_item?), a wild Pokemon
      # seen for what it is (seems_wild?) or a door told to be shut (Locator.locked_door?). A person, who may stay or leave,
      # scenery and whatever the lists leave out give nothing away. With the puzzle assist, any does.
      def self.seems?(r)
        return true if PokeAccess::Puzzles.assist?
        loc = PokeAccess::Locator
        return false if r.trigger != 0 || loc.hidden?(r.ev)
        sheet = r.char.to_s
        return loc.locked_door?(r.ev) if sheet.empty?
        return false unless loc.sprite_seen?(r.ev)
        seems_item?(r) || loc.locked_door?(r.ev) || seems_wild?(r)
      rescue StandardError => e
        PokeAccess.swallowed(e)
        false
      end

      # True for one the player takes for an item: drawn as an item ball, giving one, named so by its game's profile, or a
      # wild Pokemon that looks like the items of its map (Locator.doubtful_look?).
      def self.seems_item?(r)
        loc = PokeAccess::Locator
        sheet = r.char.to_s
        return true if sheet =~ BALL_SHEET || loc.item_ball?(r.ev) || loc.doubtful_look?(sheet)
        loc.target_name(r.ev).to_s =~ BALL_NAME ? true : false
      end

      # True for one drawn as a species and not said as an item (a Voltorb or a Foongus among the item balls).
      def self.seems_wild?(r)
        loc = PokeAccess::Locator
        sheet = r.char.to_s
        return false if Effects.disguised?(r) || r.name.to_s =~ loc::ITEM_WORD_RE
        loc.sprite_species(sheet) || loc.sprite_species_named(sheet) ? true : false
      end
    end
  end
end

PokeAccess::World::Events.facet_provider(:use) { |r| PokeAccess::Routes::Uses.facet(r) }
PokeAccess::World::Events.facet_provider(:unseen_line) { |r| PokeAccess::Routes::Uses.unseen_facet(r) }
PokeAccess::World::Epoch.on(:reset) { PokeAccess::Routes::Uses.forget }
