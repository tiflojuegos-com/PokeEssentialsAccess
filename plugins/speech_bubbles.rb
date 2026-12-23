# Carmaniac's speech bubbles (pbCallBub(kind, event)): the next message window floats over that event (1) or points at it
# with an arrow (2), and names no one. A line whose bubble marks an event other than the one talked to is led by the
# player's tag for it and by where it stands from the player (the :if_bubble_place reading, from medium), each time the
# speaker changes; the event's own name is left out, as an editor's name can give a puzzle away.
module PokeAccess
  module SpeechBubbles
    @last = nil

    # The bubble the next message window takes, as [kind, event id]: the first version keeps it in two globals, the
    # later ones in PokemonTemp or Game_Temp.
    def self.pending
      holder = [$PokemonTemp, $game_temp].find { |h| h.respond_to?(:speechbubble_bubble) }
      holder ? [holder.speechbubble_bubble, holder.speechbubble_talking] : [$Bubble, $talkingEvent]
    end

    # The event the running map interpreter belongs to, or nil when none runs.
    def self.running_event_id
      interp = pbMapInterpreter
      (interp && interp.running?) ? PokeAccess.ivar(interp, :@event_id) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Who a bubble on this event marks: the player's tag for it, if any, and, while the reading's level reaches medium,
    # where it stands from the player; nil with neither.
    def self.speaker(ev)
      tag = (PokeAccess::Tags.get($game_map.map_id, ev.id) rescue nil).to_s
      return (tag.empty? ? nil : tag) unless PokeAccess::Verbosity.keep?(:if_bubble_place, :medium)
      where = place(ev.x - $game_player.x, ev.y - $game_player.y)
      return PokeAccess::I18n.t(:if_bubble_from, :where => where) if tag.empty?
      PokeAccess::I18n.t(:if_bubble_tag_from, :tag => tag, :where => where)
    end

    # How far (dx, dy) tiles lie from the player: "5 to the right and 1 up".
    def self.place(dx, dy)
      text = PokeAccess::Routes::Text
      parts = []
      parts.push(PokeAccess::I18n.t(text::MOVED_KEYS[dx < 0 ? 4 : 6], :n => dx.abs)) if dx != 0
      parts.push(PokeAccess::I18n.t(text::MOVED_KEYS[dy < 0 ? 8 : 2], :n => dy.abs)) if dy != 0
      parts.empty? ? PokeAccess::I18n.t(:loc_here) : text.and_list(parts)
    end

    # As a message window opens: under a bubble on an event other than the running one, has its line led by who speaks
    # unless the line before was theirs too; a window with no bubble forgets who spoke.
    def self.opened
      kind, id = pending
      marked = (kind == 1 || kind == 2) && id.is_a?(Integer) && id > 0
      talk = running_event_id
      turn = marked ? [$game_map.map_id, talk, id] : nil
      same = turn && turn == @last
      @last = turn
      return if !marked || same || id == talk
      ev = $game_map.events[id]
      PokeAccess.before_next_line(speaker(ev)) if ev
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Drops a lead no line took, and forgets who spoke once no event is running.
    def self.closed
      PokeAccess.before_next_line(nil)
      @last = nil if running_event_id.nil?
    end
  end
end

PokeAccess::Verbosity.define_reading(:if_bubble_place, :vb_if_bubble_place, :vbh_if_bubble_place, :game)

PokeAccess::Hooks.wrap_kernel("pbCreateMessageWindow", "speech_bubbles_open", :after) { |_a, _r| PokeAccess::SpeechBubbles.opened }
PokeAccess::Hooks.wrap_kernel("pbDisposeMessageWindow", "speech_bubbles_close", :after) { |_a, _r| PokeAccess::SpeechBubbles.closed }
