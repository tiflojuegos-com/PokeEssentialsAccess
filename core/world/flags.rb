module PokeAccess
  module World
    # The live state an event's pages are read against (switches, variables, self switches, the bag, visited maps, the
    # vehicle, a character's facing), noted by the facet that reads it so the facet goes when any of it changes; a read
    # nothing can watch (a game's script call) makes it volatile, lasting until the next event's end.
    module Flags
      @deps = nil
      @volatile = 0

      # Runs the block noting every read made inside it, and answers [the block's value, the reads as [key, value]
      # pairs]; nested readings each note their own.
      def self.reading
        outer = @deps
        @deps = []
        v = yield
        [v, @deps]
      ensure
        @deps = outer
      end

      # Ends the volatile facets' lease: an event's end may have changed what they read.
      def self.event_ended!; @volatile += 1; end

      # Notes a read nothing can watch.
      def self.volatile!; note([:volatile], @volatile); end

      # True while every read noted still gives the value it gave; a read that fails now has changed.
      def self.current?(deps)
        deps.each { |k, v| return false unless read(k) == v }
        true
      rescue StandardError => e
        PokeAccess.swallowed(e)
        false
      end

      # Whether a switch is on as a page's condition reads it for event ev (Game_Event#switchIsOn?): a scripted one
      # (script) by its script; with no event, as stored, as a script reading $game_switches gets it.
      def self.switch(id, ev = nil); k = key_of(:switch, id, ev); note(k, read(k)); end

      # A switch as a Conditional Branch on it reads it for event ev (Interpreter#command_111): a scripted one by its
      # script's own answer, run in the event's interpreter and compared as it comes.
      def self.branch_switch(id, ev); k = key_of(:switch, id, ev, :branch); note(k, read(k)); end

      # A variable's value as a page's condition reads it for event ev (variableIsLessThan?): a scripted one (script) by
      # its script; with no event, as stored, as Control Variables, a transfer and a script reading $game_variables
      # get it.
      def self.variable(id, ev = nil); k = key_of(:variable, id, ev); note(k, read(k)); end

      # A variable as a Conditional Branch on it reads it for event ev (Essentials 22's command_111): a scripted one by
      # its script run in the event's interpreter.
      def self.branch_variable(id, ev); k = key_of(:variable, id, ev, :branch); note(k, read(k)); end

      # A switch's or variable's value as a page's condition reads it for event ev (switch, variable), not noted.
      def self.page_value(kind, id, ev); read(key_of(kind, id, ev)); end

      # The key a switch or variable is read and noted by: a scripted one (script) asked for an event carries the
      # event's id and, for a Conditional Branch, where.
      def self.key_of(kind, id, ev, where = nil)
        return [kind, id] unless ev && script(kind, id) && !(where == :branch && @raw_branches)
        k = [kind, id, (ev.id rescue nil)]
        where ? k.push(where) : k
      end

      # The engine's Game_Event method telling it reads switches or variables named "s:<script>" by running the script
      # in place of their value (switchIsOn?; for variables, variableIsLessThan?, from Essentials 22 and La Base de Sky
      # on), and where the names are kept.
      SCRIPTED = { :switch => [:switchIsOn?, :switches], :variable => [:variableIsLessThan?, :variables] }

      # The script a switch or variable stands for where the engine runs it in place of its value, else nil, read off
      # its name as the engine does; kept until the world is reset.
      def self.script(kind, id)
        k = [kind, id]
        return @scripts[k] if @scripts.key?(k)
        probe, names = SCRIPTED[kind]
        live = defined?(::Game_Event) && ::Game_Event.method_defined?(probe)
        n = live ? ($data_system.send(names)[id] rescue nil) : nil
        @scripts[k] = n.is_a?(String) && n =~ /^s\:/ ? $~.post_match : nil
      end

      # Declares that the game's Conditional Branch reads a switch as stored, its script left unrun, though its pages'
      # conditions run it (Essentials 16's command_111).
      def self.raw_branches!; @raw_branches = true; end

      # Forgets the scripts read and their answers, and the genders kept, as the world is reset.
      def self.forget_scripts
        @scripts = {}
        @answers = nil
        @failing = {}
        @genders = {}
      end
      forget_scripts

      # A scripted switch's or variable's answer (key_of), kept for the frame (Epoch.frame): the events' check of their
      # flags asks it every frame, as a facet's read each time it is used.
      def self.scripted(k)
        f = PokeAccess::World::Epoch.frame
        @answers = [f, {}] unless @answers && @answers[0] == f
        memo = @answers[1]
        memo.key?(k) ? memo[k] : (memo[k] = answer(k))
      end

      # A scripted switch's or variable's answer as the engine gets it: its script run on the map event for a page's
      # condition (a switch true or false), in that event's interpreter for a Conditional Branch. A script that fails,
      # or an event not on the map, reads the stored value, as it was read before scripts were run.
      def self.answer(k)
        kind, id, evid, where = k
        ev = evid ? $game_map.events[evid] : nil
        return stored(kind, id) if ev.nil? || @failing[k]
        v = (where == :branch ? interpreter_on(ev) : ev).instance_eval(script(kind, id))
        kind == :switch && where.nil? ? (v ? true : false) : v
      rescue StandardError, ScriptError => e
        PokeAccess.swallowed(e)
        @failing[k] = true
        stored(kind, id)
      end

      # An interpreter on map event ev as the engine's runs that event's commands, left without its own setup: the
      # context a Conditional Branch's script runs in (tsOn?, get_character(0) and the like read the event through it).
      def self.interpreter_on(ev)
        i = ::Interpreter.allocate
        i.instance_variable_set(:@map_id, $game_map.map_id)
        i.instance_variable_set(:@event_id, ev.id)
        i
      end

      # A switch's or variable's stored value, a switch as the floor looked at has it (Floors).
      def self.stored(kind, id)
        kind == :switch ? Floors.on?(id) : $game_variables[id]
      end

      # Whether a self switch ([map, event, letter]) is on.
      def self.self_switch(key); note([:self_switch, key], read([:self_switch, key])); end

      # Whether the player surfs, dives or rides (:surfing, :diving, :bicycle).
      def self.vehicle(name); note([:vehicle, name], read([:vehicle, name])); end

      # How many of an item (a symbol) the bag holds, or nil when no bag answers.
      def self.bag(item); note([:bag, item], read([:bag, item])); end

      # Whether a map has been visited.
      def self.visited(id); note([:visited, id], read([:visited, id])); end

      # The player's gender read now, kept by trainer type in the engines before Essentials 19, which open the file of
      # trainer types each time it is asked.
      def self.player_gender
        player = PokeAccess::Engine.player
        return player.gender unless player.respond_to?(:trainertype)
        type = player.trainertype
        @genders.key?(type) ? @genders[type] : (@genders[type] = player.gender)
      end

      # The player's gender as the game numbers it (0 a boy, 1 a girl, 2 neither), or nil when no player answers.
      def self.gender; note([:gender], read([:gender])); end

      # Whether the player can use a field move now (FieldMoves.can?), asked once a frame.
      def self.field_move(move); note([:field_move, move], read([:field_move, move])); end

      # The facing of event id on this map, or nil; given the event itself, its own facing.
      def self.direction(id, ev = nil)
        note([:direction, id], ev ? (ev.direction rescue nil) : read([:direction, id]))
      end

      # Whether the Lens of Truth is in use (World::Lens.on?).
      def self.lens; note([:lens], read([:lens])); end

      # The live value behind a key, a switch as the floor looked at has it (Floors), a scripted switch or variable for
      # an event by its script (scripted). A read that fails raises, as the page reader takes a condition it cannot read
      # for unknown; only a facing nobody has and a gender nobody tells read as nil.
      def self.read(k)
        case k[0]
        when :switch, :variable then k.length > 2 ? scripted(k) : stored(k[0], k[1])
        when :self_switch then ($game_self_switches[k[1]] ? true : false)
        when :vehicle then ($PokemonGlobal.send(k[1]) ? true : false)
        when :bag then PokeAccess::Engine.bag_quantity(k[1])
        when :gender then (player_gender rescue nil)
        when :visited then ($PokemonGlobal.visitedMaps[k[1]] ? true : false)
        when :direction then ($game_map.events[k[1]].direction rescue nil)
        when :volatile then @volatile
        when :lens then PokeAccess::World::Lens.on?
        when :field_move then field_move_now(k[1])
        end
      end

      # FieldMoves.can? for a move, kept for the frame (Epoch.frame): the events' check of their flags asks it every
      # frame.
      def self.field_move_now(move)
        f = PokeAccess::World::Epoch.frame
        @moves = [f, {}] unless @moves && @moves[0] == f
        kept = @moves[1]
        kept.key?(move) ? kept[move] : (kept[move] = PokeAccess::FieldMoves.can?(move))
      end

      # Notes a read made inside a reading and answers its value; a String or an Array is kept as it stands now, so a
      # change made to it in place still shows.
      def self.note(key, value)
        @deps.push([key, (value.is_a?(String) || value.is_a?(Array)) ? value.dup : value]) if @deps
        value
      end
    end
  end
end

PokeAccess::World::Epoch.on(:reset) { PokeAccess::World::Flags.forget_scripts }
