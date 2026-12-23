# Tectonic's Party Showcase: the whole team on one painted page, said once per state; the constructor runs the
# screen's loop, so the opening page comes from the frame poll, and updateShowcaseInfo repaints on each toggle. A
# trainer's showcase (the Poké X-Ray's, @npcTrainer) has a cursor over its members, said from the same poll.
module PokeAccess
  module PartyShowcase
    def self.hold(scene); @scene = scene; end

    # Forgets the screen, its cursor and members, and drops a capture nobody took (a page closed before its first
    # frame).
    def self.release
      PokeAccess::Cursor.reset(@scene, :showcase_member) if @scene
      @scene = nil
      @members = nil
      PokeAccess::PaintCapture.take(:showcase)
    end

    # Speaks the page as painted, once per state, repeated rows kept (members share levels, items and moves), a row that
    # ends in a colon joined to the next.
    def self.say(scene)
      rows = PokeAccess::PaintCapture.pair_labels(PokeAccess::PaintCapture.take(:showcase))
      t = PokeAccess::PaintCapture.text(rows, false)
      return if t.to_s.strip.empty?
      return unless PokeAccess::Cursor.changed?(scene, :showcase, t.to_s)
      PokeAccess.speak_clean(t, false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The opening page, on the first frame of the constructor's loop, then the cursor of a trainer's showcase.
    def self.poll
      return unless @scene
      say(@scene)
      member_cursor(@scene)
    end

    # Back on a trainer's showcase from the menu its accept key opens, or what was chosen there: the member under the
    # cursor is due again.
    def self.again
      PokeAccess::Cursor.again(@scene, :showcase_member) if @scene
    end

    # The member under a trainer's showcase cursor (@selectedIndex over @party, moved in the constructor's loop): its
    # block as the page says it, and its place, when the cursor moves; the first one is the page's, already said.
    def self.member_cursor(scene)
      return unless PokeAccess.ivar(scene, :@npcTrainer)
      party = PokeAccess.ivar(scene, :@party)
      i = PokeAccess.ivar(scene, :@selectedIndex)
      return unless party.is_a?(Array) && i.is_a?(Integer) && party[i]
      if PokeAccess::Cursor.current(scene, :showcase_member).nil?
        PokeAccess::Cursor.changed?(scene, :showcase_member, i)
        return
      end
      PokeAccess::Cursor.announce(scene, :showcase_member, i) do
        PokeAccess.sentences([(@members || {})[party[i].object_id], PokeAccess::Verbosity.position(i + 1, party.length)])
      end
    end

    # Puts one member's painted rows back into the page capture with what its icons and colours show: the shiny
    # star, the status icon, the held item and the ball after its name and sex sign, the nature's stats after the rest;
    # the block is kept, as said, for the cursor of a trainer's showcase.
    # param rows the member's rows as PaintCapture.sample gives them
    def self.note_member(scene, rows, pk)
      head = (rows.length > 1 && PokeAccess::Party::SIGNS.include?(rows[1][0].to_s.strip)) ? 2 : 1
      said = []
      rows[0, head].each { |r| PokeAccess::PaintCapture.note(*r); said.push(r[0]) }
      icon_parts(scene, pk).each { |t| PokeAccess::PaintCapture.note(t, :icons); said.push(t) }
      (rows[head..-1] || []).each { |r| PokeAccess::PaintCapture.note(*r); said.push(r[0]) }
      nature = nature_part(pk)
      if nature
        PokeAccess::PaintCapture.note(nature, :icons)
        said.push(nature)
      end
      (@members ||= {})[pk.object_id] = PokeAccess::PaintCapture.text(said, false)
    end

    # The member's icons: the shiny star, the status icon of a snapshot that shows them (its "showstatuses" flag, as
    # the party's state slot says it), every held item and the ball it was caught in.
    def self.icon_parts(scene, pk)
      out = []
      out.push(PokeAccess::Party.shiny_word(pk)) if PokeAccess::Party.shiny?(pk)
      st = statuses_shown?(scene) && !PokeAccess::Summary.egg?(pk) ? PokeAccess::Party.status_slot(pk) : nil
      out.push(st) if st
      items = PokeAccess::Party.items_shown(pk)
      out.push(PokeAccess::I18n.t(:pk_holds, :item => items.join(", "))) unless items.empty?
      ball = PokeAccess::Summary.ball_name(pk)
      out.push(PokeAccess::I18n.t(:sum_ball, :b => ball)) if ball
      out
    end

    # Whether the page draws each member's status icon: the team snapshot taken after a battle asks for it.
    def self.statuses_shown?(scene)
      flags = PokeAccess.ivar(scene, :@flags)
      flags.is_a?(Array) && flags.include?("showstatuses")
    end

    # The stats the nature raises and lowers, which the page shades red and blue, or nil for a neutral one.
    def self.nature_part(pk)
      changes = (pk.nature_for_stats.stat_changes rescue nil)
      return nil unless changes.is_a?(Array)
      up = changes.find { |c| c[1].to_i > 0 }
      down = changes.find { |c| c[1].to_i < 0 }
      return nil unless up && down
      t = PokeAccess::I18n.t(:sm_nature_effect, :up => PokeAccess::Data.stat_name(up[0]),
                             :down => PokeAccess::Data.stat_name(down[0]))
      t.sub(/\.\s*\z/, "")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Hooks.around_hook("PokemonPartyShowcase_Scene", :initialize, :optional => true) do |scene, nxt, _a|
  PokeAccess::PaintCapture.arm(:showcase)
  PokeAccess::PartyShowcase.hold(scene)
  begin
    PokeAccess::MenuReturn.over(lambda { PokeAccess::PartyShowcase.again }) { nxt.call }
  ensure
    PokeAccess::PartyShowcase.release
  end
end

# A member's moves open with no fade around the screen.
PokeAccess::MenuReturn.bare("PokemonPartyShowcase_Scene", :showExternalSummary, :optional => true)

PokeAccess::Frame.each_pulse { PokeAccess::PartyShowcase.poll }

PokeAccess::Hooks.around_hook("PokemonPartyShowcase_Scene", :updateShowcaseInfo, :optional => true) do |scene, nxt, _a|
  PokeAccess::PaintCapture.arm(:showcase)
  begin
    nxt.call
  ensure
    PokeAccess::PartyShowcase.say(scene)
  end
end

# One member's block: its rows are taken aside and laid back with what its icons show.
PokeAccess::Hooks.around_hook("PokemonPartyShowcase_Scene", :renderShowcaseInfo, :optional => true) do |s, nxt, args|
  if PokeAccess::PaintCapture.armed?(:showcase)
    r = nil
    rows = PokeAccess::PaintCapture.sample { r = nxt.call }
    PokeAccess::PartyShowcase.note_member(s, rows, args[1])
    r
  else
    nxt.call
  end
end
