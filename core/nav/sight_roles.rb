module PokeAccess
  # What an event named for its sight alone ("Trainer(3)") does as the engine starts it: a trainer to fight, a wild
  # Pokemon, a watcher who sends the player back, someone who blocks the way, a trigger no sighted player sees, or a
  # plain someone. Its name, category, sound and sight follow from it.
  module Locator
    # The battle calls a game adds, each [pattern, :trainer or :wild] (register_battle_call).
    BATTLE_CALLS = []
    # The own names (own_name) that only mark an event for its sight: "Trainer(3)" and "Trainer" alone; a game adds its
    # own (register_trainer_name).
    TRAINER_NAMES = [/\ATrainer\z/i]
    # A script call that fights a wild Pokemon.
    WILD_SCRIPT_RE = /WildBattle|pbRoamingPokemonBattle/
    # The species a wild battle's call fights, its first argument as a constant ($1), read from the call's name on.
    WILD_SPECIES_RE = /\A[\w.]*\s*\(\s*(?:PBSpecies::|:|getID\(PBSpecies,\s*:)?([A-Z][A-Z0-9_]*)/
    # A trainer in the compiler's old comment form ("Battle: ...").
    BATTLE_COMMENT_RE = /\A\s*Battle\s*:/i
    # A script that starts another event of the map (get_character(5).start, $game_map.events[5].start), its id in $1.
    START_SCRIPT_RE = /(?:get_character|\$game_map\.events)[\[(]\s*(\d+)\s*[\])]\.start\b/
    # A speech bubble over an event (pbCallBub(kind, id)), its id in $1.
    BUBBLE_RE = /pbCallBub\(\s*\d+\s*,\s*(\d+)/
    # The most tiles past its sight a watcher that only blocks the way moves the player.
    BLOCK_REACH = 3
    # Battle Processing (301), Erase Event (116), comments (108, 408) and Control Variables (122).
    BATTLE_CODE = 301
    ERASE_CODE = 116
    COMMENT_CODES = [108, 408]
    VARIABLES_CODE = 122
    # The page triggers the engine runs as soon as they show (autorun, parallel) and their common events' (1, 2).
    AT_ONCE_TRIGGERS = [3, 4]
    COMMON_AT_ONCE = [1, 2]

    # Adds a game's own call that starts a battle (a pattern of the script), fought as kind: :trainer or :wild.
    def self.register_battle_call(re, kind); BATTLE_CALLS.push([re, kind]); end

    # Adds a game's own name that marks an event for its sight alone, as own_name leaves it.
    def self.register_trainer_name(re); TRAINER_NAMES.push(re); end

    # Whether an own name (own_name) only marks its event for its sight (TRAINER_NAMES).
    def self.trainer_named?(n)
      TRAINER_NAMES.any? { |re| n =~ re }
    end

    # The role (sight_role) of an event named for its sight alone (trainer_named?), nil for any other.
    def self.marked_role(ev)
      trainer_named?(own_name(ev)) ? sight_role(ev) : nil
    end

    # What an event the engine may start by sight is, kept per page: :trainer when any of its pages, a common event one
    # calls or a partner one turns on (partner_battle) fights a trainer, :wild when they fight wild Pokemon alone; else,
    # by its live page, :plain where no sight starts it, :unseen where a sighted player sees nothing (visible?), :watch
    # or :block for one who stops the player (watch_role), and :plain for the rest: in doubt, never a watcher.
    def self.sight_role(ev)
      verdict(ev, :sight_role) { sight_role_uncached(ev) }
    end

    # The uncached role (see sight_role); :plain where reading it fails.
    def self.sight_role_uncached(ev)
      kind = battle_of(ev)
      return kind if kind
      return :plain if PokeAccess.ivar_i(ev, :@trigger) != 2
      return :unseen unless visible?(ev)
      watch_role(ev) || :plain
    rescue StandardError => e
      PokeAccess.swallowed(e)
      :plain
    end

    # The battle an event's pages start (list_battle), else one a partner they turn on fights (partner_battle): :trainer
    # over :wild, nil for none.
    def self.battle_of(ev)
      kinds = event_command_lists(ev).map { |l| list_battle(l) }.compact
      kinds = [partner_battle(ev)].compact if kinds.empty?
      fiercest(kinds)
    end

    # :trainer where kinds holds one, else :wild where it holds one, else nil.
    def self.fiercest(kinds)
      kinds.include?(:trainer) ? :trainer : (kinds.include?(:wild) ? :wild : nil)
    end

    # The battle a command list starts, its common events followed COMMON_DEPTH deep: :trainer for Battle Processing, a
    # trainer in the old comment form or a script call that fights one (script_battle), :wild for wild battles alone;
    # nil for none.
    def self.list_battle(list, depth = 0)
      return nil unless list.is_a?(Array)
      kinds = script_calls(list).map { |s| script_battle(s) }
      list.each do |c|
        code = (c.code rescue 0)
        kinds.push(:trainer) if code == BATTLE_CODE || (COMMENT_CODES.include?(code) &&
                                                       (c.parameters[0] rescue nil).to_s =~ BATTLE_COMMENT_RE)
        next unless code == PokeAccess::EventPages::COMMON_EVENT && depth < PokeAccess::EventPages::COMMON_DEPTH
        kinds.push(list_battle(PokeAccess::EventPages.common_list((c.parameters[0] rescue 0)), depth + 1))
      end
      fiercest(kinds)
    end

    # The battle one script call starts: a game's own call first (BATTLE_CALLS), then a wild one, then any other
    # (BATTLE_SCRIPT_RE) a trainer's; nil for none.
    def self.script_battle(s)
      hit = BATTLE_CALLS.find { |re, _k| s =~ re }
      return hit[1] if hit
      return :wild if s =~ WILD_SCRIPT_RE
      s =~ BATTLE_SCRIPT_RE ? :trainer : nil
    end

    # The battle a partner fights once one of the event's pages turns it on (partner_keys, partner_battles): :trainer
    # over :wild, nil for none.
    def self.partner_battle(ev)
      partners = partner_battles
      return nil if partners.empty?
      keys = []
      event_command_lists(ev).each { |l| keys.concat(partner_keys(ev, l)) }
      fiercest(keys.map { |k| partners[k] })
    end

    # What a command list of ev turns on that a partner may wait for: switches set on, variables set, another event's
    # self switches set on, and events started, as partner_battles' keys.
    def self.partner_keys(ev, list)
      keys = []
      list.each do |c|
        code = (c.code rescue 0)
        next unless code == SWITCH_CODE || code == VARIABLES_CODE
        pars = (c.parameters rescue nil) || []
        ids = (pars[0].to_i..pars[1].to_i).to_a
        keys.concat(ids.map { |id| [:switch, id] }) if code == SWITCH_CODE && pars[2].to_i == 0
        keys.concat(ids.map { |id| [:variable, id] }) if code == VARIABLES_CODE
      end
      script_calls(list).each do |s|
        s.scan(SWITCH_ON_SCRIPT_RE) { |m| keys.push([:switch, m[0].to_i]) }
        s.scan(START_SCRIPT_RE) { |m| keys.push([:start, m[0].to_i]) }
        s.scan(SELF_SWITCH_SCRIPT_RE) do |m|
          next unless m[2] == "true"
          (PokeAccess::World::Mechanics.event_ids(m[0]) || []).each { |id| keys.push([:self, id, m[1]]) if id != ev.id }
        end
      end
      keys
    end

    # The battles the map's partners fight, by what turns them on, kept per map: [:switch, id], [:variable, id] and
    # [:self, event id, letter] for an autorun or parallel page of an event, [:switch, id] for a common event of those
    # triggers, and [:start, event id] for any page of an event => :trainer or :wild.
    def self.partner_battles
      ($game_map && ($game_map.map_id rescue nil)) == @partner_map or refresh_partner_battles
      @partners
    rescue StandardError => e
      PokeAccess.swallowed(e)
      {}
    end

    # Reads the map's partners again (see partner_battles).
    def self.refresh_partner_battles
      @partner_map = ($game_map.map_id rescue nil)
      @partners = {}
      (($game_map.events.values rescue nil) || []).compact.each do |ev|
        ((ev.instance_variable_get(:@event).pages rescue nil) || []).each do |pg|
          kind = list_battle((pg.list rescue nil))
          next unless kind
          partner_fights([:start, ev.id], kind)
          next unless AT_ONCE_TRIGGERS.include?((pg.trigger rescue 0))
          page_keys(ev.id, (pg.condition rescue nil)).each { |k| partner_fights(k, kind) }
        end
      end
      table = PokeAccess::Data.optional(:common_events) || $data_common_events
      (table.respond_to?(:values) ? table.values : table.to_a).each do |ce|
        next unless ce && COMMON_AT_ONCE.include?((ce.trigger rescue 0))
        kind = list_battle((ce.list rescue nil))
        partner_fights([:switch, (ce.switch_id rescue 0)], kind) if kind
      end
      true
    end

    # Notes that the partner turned on by key fights as kind, a trainer over a wild Pokemon.
    def self.partner_fights(key, kind)
      @partners[key] = kind unless @partners[key] == :trainer
    end

    # Forgets the map's partners, read again at the next question.
    def self.forget_partners
      @partner_map = nil
      @partners = {}
    end

    # The keys a page condition cond of event id waits for (see partner_battles).
    def self.page_keys(id, cond)
      return [] unless cond
      keys = []
      keys.push([:switch, cond.switch1_id]) if cond.switch1_valid
      keys.push([:switch, cond.switch2_id]) if cond.switch2_valid
      keys.push([:variable, cond.variable_id]) if cond.variable_valid
      keys.push([:self, id, cond.self_switch_ch]) if cond.self_switch_valid
      keys
    end

    # :watch for a live page that runs again each time (repeats?) and, from every side, talks, fights no one and sends
    # the player far or off the map (sent_role), :block where it only moves them back a few tiles; nil for a page the
    # walk cannot read, and any other.
    def self.watch_role(ev)
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array) && repeats?(ev, list)
      roles = [2, 4, 6, 8].map do |d|
        dx, dy = PokeAccess::DIR_DELTA[d]
        o = PokeAccess::EventPages.outcome(ev, d, [ev.x - dx, ev.y - dy])
        return nil unless o && o.talks && !o.unknown && !o.maybe_transfer && !o.battle
        sent_role(ev, o) or return nil
      end
      roles.include?(:watch) ? :watch : :block
    end

    # Whether the live page list of ev runs again each time the player is seen: it neither erases itself, nor sets one
    # of its own self switches on (own_self_switches_on), nor turns on a switch or a variable another of its pages
    # waits for.
    def self.repeats?(ev, list)
      return false if list.any? { |c| (c.code rescue 0) == ERASE_CODE } || !own_self_switches_on(ev, list).empty?
      keys = partner_keys(ev, list)
      live = PokeAccess.ivar(ev, :@page)
      pages = (ev.instance_variable_get(:@event).pages rescue nil) || []
      pages.none? { |pg| !pg.equal?(live) && !(page_keys(ev.id, (pg.condition rescue nil)) & keys).empty? }
    end

    # Where a watcher's walk o sends the player: :watch off the map or farther from it than its sight and BLOCK_REACH,
    # :block within that, nil where it does not move them or the walk cannot tell where.
    def self.sent_role(ev, o)
      if o.transfer
        m, x, y = o.transfer
        return nil if m.nil?
        return :watch unless m.to_i == ($game_map.map_id rescue nil)
        return nil if x.nil? || y.nil?
        reach = ev.name.to_s[/\((\d+)\)/, 1].to_i + BLOCK_REACH
        return (x.to_i - ev.x).abs + (y.to_i - ev.y).abs > reach ? :watch : :block
      end
      return nil unless o.move
      o.move[0].abs + o.move[1].abs > BLOCK_REACH ? :watch : :block
    end

    # "<species> wild" (loc_wild) for an event that fights wild Pokemon alone: the species its call fights
    # (wild_call_species), else its sheet's; nil for neither.
    def self.wild_trainer_name(ev, g)
      sp = script_call_find(ev) { |s| wild_call_species(s) } || sprite_species(g) || sprite_species_named(g)
      sp ? PokeAccess::I18n.t(:loc_wild, :name => sp) : nil
    end

    # The species a wild battle's script call fights, as the game names it, or nil.
    def self.wild_call_species(s)
      own = BATTLE_CALLS.find { |re, k| k == :wild && s =~ re }
      at = own ? (s =~ own[0]) : (s =~ WILD_SCRIPT_RE)
      return nil unless at && s[at..-1] =~ WILD_SPECIES_RE
      key = species_key($1)
      nm = key ? PokeAccess::Data.species_name(key) : nil
      nm && !nm.to_s.strip.empty? ? nm.to_s : nil
    end

    # Who someone named for its sight alone is, before what any unnamed event is called: the speaker its live text
    # names (text_speaker), the event its speech bubble rises over (bubble_owner), its sheet's species, then its class.
    def self.sight_identity(ev, g)
      sp = sprite_species(g) || ((PokeAccess::Config.name_species rescue true) ? sprite_species_named(g) : nil)
      text_speaker(ev) || bubble_owner(ev) || sp || sprite_trainer_class(g)
    end

    # The name of the other event a speech bubble of the live page rises over (BUBBLE_RE), one with a name of its own.
    def self.bubble_owner(ev)
      script_calls(PokeAccess.ivar(ev, :@list) || []).each do |s|
        next unless s =~ BUBBLE_RE
        other = ($game_map.events[$1.to_i] rescue nil)
        next if other.nil? || other.equal?(ev)
        n = own_name(other)
        return said_name(unnumbered(n)) unless placeholder_name?(n) || trainer_named?(n)
      end
      nil
    end

    # A watcher's name with what it does (loc_sight_watch with its facing, loc_sight_block); a name its map's mechanic
    # declares (Puzzles.piece_name) says it already.
    def self.sight_named(ev, role)
      name = ruled_name(ev) || event_name(ev)
      return name if PokeAccess::Puzzles.piece_name(ev)
      return PokeAccess::I18n.t(:loc_sight_block, :name => name) if role == :block
      PokeAccess::I18n.t(:loc_sight_watch, :name => name, :dir => PokeAccess::Puzzles.face_name(ev.direction))
    end
  end
end

PokeAccess::Caches.register(:partner_battles) { PokeAccess::Locator.forget_partners }
