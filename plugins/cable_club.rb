# Cable Club 1.11 (mGriffin, Khaikaa, Vendily), its online play: the lines CableClub_Scene writes straight onto its
# message box, never through pbMessage (the question over a menu or a text field too), the waiting dots, in battle too, and
# the team preview with its countdown. Its option lists are read by the core menu hook.
module PokeAccess
  module CableClub
    # The box shows a line of its own, or none once hidden (nil): the line said queued, before the writer blocks, and
    # the waiting line after it said again even when it repeats, as the box paints it anew.
    def self.written(scene, text = nil)
      PokeAccess::Cursor.reset(scene, :cc_dots)
      PokeAccess.speak_clean(text, false) unless text.nil?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A list opening under its question, written to the box as any line. A profile whose copy asks one list over and over
    # overrides this.
    # param _rows the list's rows
    def self.asked(scene, question, _rows)
      written(scene, question)
    end

    # A text field opening under its question, written to the box as any line: the question, then what the field
    # already holds (a rejected entry reopens with it), unsaid in a password box, or that it is empty.
    def self.field(scene, helptext, starttext, password = false)
      written(scene)
      start = starttext.to_s
      state = password ? nil : PokeAccess::I18n.t(:nm_current, :t => start)
      state = PokeAccess::I18n.t(:row_empty) if start.strip.empty?
      PokeAccess.speak(PokeAccess.sentences([PokeAccess.clean(helptext.to_s), state]), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The waiting line, said once per text however often the frame update redraws its dots.
    def self.waiting(scene, text)
      PokeAccess::Cursor.announce(scene, :cc_dots, text.to_s, false) { text.to_s }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Runs what waits for the partner's choice in battle (the block), its line said again for each wait.
    def self.partner_turn
      kept = @partner_turn
      @partner_turn = true
      PokeAccess::Cursor.reset(nil, :cc_partner)
      yield
    ensure
      @partner_turn = kept
    end

    # The line the battle's message box paints while the partner chooses, its dots left out, said once a wait: the one
    # whose dots have grown to two, as a message shown meanwhile (the partner gives up) is read by its own hook.
    def self.battle_waiting(box)
      return unless @partner_turn && box && box.text.to_s =~ /\.\.+\z/
      line = box.text.to_s.sub(/\.+\z/, "")
      PokeAccess::Cursor.announce(nil, :cc_partner, line, false) { line } unless line.strip.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The team preview before an online battle: each trainer and their team, every member with its sex sign and
    # whether it holds something (the card draws an icon, never the item).
    def self.preview(left_name, right_name, left_party, right_party)
      sides = [[left_name, left_party], [right_name, right_party]].map do |name, party|
        team = (party || []).map { |pk| member(pk) }
        PokeAccess::I18n.t(:cc_preview_team, :trainer => PokeAccess.clean(name.to_s), :team => team.join(", "))
      end
      PokeAccess.speak(sides.join(". "), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A member with the icon under it, the party panel's own: a letter's for mail, the item one otherwise.
    def self.member(pk)
      shown = [PokeAccess.clean(pk.name.to_s), PokeAccess::Party.gender_glyph(pk)].compact.join(" ")
      return shown unless PokeAccess::Party.held_icon(pk)
      PokeAccess::I18n.t((pk.mail rescue nil) ? :cc_preview_mail : :cc_preview_holds, :name => shown)
    end

    # The countdown under the card, said once (keyed without digits) as timer_text gives it.
    def self.countdown(scene)
      t = (PokeAccess.sprite(scene, "timer").text rescue nil).to_s
      return if t.strip.empty?
      PokeAccess::Cursor.announce(scene, :cc_timer, t.gsub(/\d/, ""), false) { timer_text(t) }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The countdown as said: as painted; a profile whose card adds to it overrides this.
    def self.timer_text(text)
      text
    end
  end
end

PokeAccess::Hooks.before_hook("CableClub_Scene", :pbShowCommands, :optional => true) do |s, args|
  PokeAccess::CableClub.asked(s, args[0], args[1])
end
PokeAccess::Hooks.before_hook("CableClub_Scene", :pbDisplay, :optional => true) do |s, args|
  PokeAccess::CableClub.written(s, args[0])
end
PokeAccess::Hooks.before_hook("CableClub_Scene", :pbHideMessageBox, :optional => true) do |s, _a|
  PokeAccess::CableClub.written(s)
end
PokeAccess::Hooks.before_hook("CableClub_Scene", :pbDisplayDots, :optional => true) do |s, args|
  PokeAccess::CableClub.waiting(s, args[0])
end
PokeAccess::Hooks.around_hook("CableClub_Scene", :pbEnterText, :optional => true) do |s, nxt, args|
  PokeAccess::CableClub.field(s, args[0], args[1], args[2])
  args[2] ? PokeAccess::TextEntry.hiding { nxt.call } : nxt.call
end
PokeAccess::Hooks.before_hook("TeamPreview_Scene", :pbDrawTeamPreviewText, :optional => true) do |_s, args|
  PokeAccess::CableClub.preview(*args)
end
PokeAccess::Hooks.after_hook("TeamPreview_Scene", :update, :optional => true) do |s, _r, _a|
  PokeAccess::CableClub.countdown(s)
end

# The partner's choices in battle, by the class each release gives them to; pbSwitchInBetween is the player's own too.
["PokeBattle_CableClub", "PokeBattle_CableClub_AI", "Battle::AI_CableClub"].each do |cname|
  PokeAccess::Hooks.around_hook(cname, :pbDefaultChooseEnemyCommand, :optional => true) do |_s, nxt, _a|
    PokeAccess::CableClub.partner_turn { nxt.call }
  end
end
["PokeBattle_CableClub", "Battle_CableClub"].each do |cname|
  PokeAccess::Hooks.around_hook(cname, :pbSwitchInBetween, :optional => true) do |battle, nxt, args|
    (battle.pbOwnedByPlayer?(args[0]) rescue true) ? nxt.call : PokeAccess::CableClub.partner_turn { nxt.call }
  end
end
["PokeBattle_Scene", "Battle::Scene"].each do |cname|
  PokeAccess::Hooks.before_hook(cname, :pbFrameUpdate, :optional => true) do |_s, args|
    PokeAccess::CableClub.battle_waiting(args[0])
  end
end
