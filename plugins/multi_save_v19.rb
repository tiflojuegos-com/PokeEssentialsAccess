# Multiple save (v.19) (ScreenChooseFileSave), Fire Ash's and Tectonic's save-file picker, all painted: read from its
# three repaints, the row list, the file's page and the load page's option highlight; and its save menu, whose Cancel
# builds the summary panel and closes it unseen.
module PokeAccess
  module MultiSaveV19
    # The file page's lower edge (drawn at y 32, 222 high): the rows painted under it are the load page's options.
    PANEL_BOTTOM = 254

    # The focused file, what its row paints past its number, and where it sits among them. The first read of a picker
    # queues, so it follows the question that opened it; moving interrupts.
    # param pairs the row list's paint, as PaintCapture gives it
    def self.say_row(screen, pairs = nil)
      pos = PokeAccess.ivar_i(screen, :@position)
      PokeAccess::Cursor.announce(screen, :msv_row, pos, true, false) do
        slot = if PokeAccess::Verbosity.keep?(:positions, :medium)
                 PokeAccess::I18n.t(:load_slot, :n => pos + 1, :tot => PokeAccess.ivar_i(screen, :@count))
               else
                 PokeAccess::I18n.t(:load_slot_bare, :n => pos + 1)
               end
        PokeAccess.sentences([slot, painted_slot(pairs, pos + 1)])
      end
    end

    # What a file's row paints past its number where it reads "n: player / map" (Tectonic's copy); nil where the row is
    # the number alone ("Save File n", Fire Ash's), which the slot already says.
    def self.painted_slot(pairs, n)
      row = Array(pairs).find { |r| r[0].to_s =~ /\A#{n}:\s*\S/ }
      row ? PokeAccess.clean(row[0].to_s.sub(/\A#{n}:\s*/, "")) : nil
    end

    # Whether a painted row stands under the file's page.
    def self.under_panel?(row); row[3].is_a?(Numeric) && row[3] > PANEL_BOTTOM; end

    # The load page's options as painted under the page, top to bottom.
    def self.options(pairs)
      PokeAccess::PaintCapture.lines(Array(pairs)) { |r| under_panel?(r) }
    end

    # The chosen file's page as drawInfor paints it: the title, the page's lines and team, then the options under it;
    # read off the paint, since rebuilding it would load the save file again.
    # param pairs the page's paint, as PaintCapture.sample gives it
    # param team the team line (team_text), or nil
    def self.page_text(pairs, team = nil)
      rows = Array(pairs)
      return nil if rows.empty?
      inside = rows[1..-1].reject { |r| under_panel?(r) }
      lines = [PokeAccess.clean(rows[0][0].to_s)].concat(PokeAccess::PaintCapture.lines(inside))
      lines.push(team.to_s).concat(options(rows))
      lines = lines.reject { |l| l.empty? }
      lines.empty? ? nil : lines.join(". ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The saved team as the page's icons (party0, party1...) draw it, worded as the load screen words it; nil for
    # a save with no team.
    def self.team_text(screen)
      party = []
      while (icon = PokeAccess.sprite(screen, "party#{party.length}"))
        party.push((icon.pokemon rescue nil))
      end
      PokeAccess::LoadPanel.team_line(party.compact)
    end

    # The load page's highlight: the page itself continues the game, and each row under it is an option, by the word it
    # paints (the Mystery Gift once the save has unlocked it, then the language where the game has several).
    def self.option_text(screen)
      at = PokeAccess.ivar_i(screen, :@posinfor)
      return PokeAccess::I18n.t(:msv_continue) if at == 0
      (PokeAccess.ivar(screen, :@access_options) || [])[at - 1]
    end

    # During a save question, the command window speaks each focused option after the message opens. Keep the
    # option on T and the question with the option on Ctrl+T, restoring the previous screen when the choice closes.
    def self.with_question(message, commands)
      prompt = PokeAccess.clean(message.to_s)
      choices = Array(commands).map { |cmd| PokeAccess.clean(cmd.to_s) }
      PokeAccess::Info.kept do
        PokeAccess::Speech.observe(:multi_save_choice) do |msg|
          if msg.category == :menu && choices.include?(msg.text)
            PokeAccess::Info.set_info(:text, msg.text, PokeAccess.sentences([prompt, msg.text]))
          end
        end
        begin
          yield
        ensure
          PokeAccess::Speech.unobserve(:multi_save_choice)
        end
      end
    end

    # Remembers the save menu's latest answer, which is its first question's when pbStartScreen runs: 0 Save,
    # 1 Delete, 2 Cancel or back.
    def self.note_answer(answer); @answer = answer; end

    # Whether the summary panel pbStartScreen has just built will be seen: Cancel closes it before a frame is
    # drawn. With no answer seen, it will.
    def self.panel_shown?
      @saving || @answer.nil? || @answer == 0
    end

    # Runs a copy's save step (inGameSaveScreen), which builds the panel only after a choice that saves: whatever its
    # first question's answer, the panel is seen.
    def self.saving
      @saving = true
      yield
    ensure
      @saving = false
    end
  end
end

PokeAccess::Hooks.on_paint("ScreenChooseFileSave", :textPanel, :optional => true) do |screen, pairs, _a|
  PokeAccess::MultiSaveV19.say_row(screen, pairs)
end

# The page is drawn once per visit, its options kept for their highlight; going back to the list forgets the row, so it
# is read again on return.
PokeAccess::Hooks.on_paint("ScreenChooseFileSave", :drawInfor, :optional => true) do |screen, pairs, _a|
  PokeAccess::Cursor.reset(screen, :msv_row)
  screen.instance_variable_set(:@access_options, PokeAccess::MultiSaveV19.options(pairs))
  PokeAccess.speak(PokeAccess::MultiSaveV19.page_text(pairs, PokeAccess::MultiSaveV19.team_text(screen)), true)
end

PokeAccess::Hooks.after_hook("ScreenChooseFileSave", :choosePanelInfor, :optional => true) do |screen, _r, _a|
  PokeAccess.speak(PokeAccess::MultiSaveV19.option_text(screen), true)
end

# The save menu's questions: the first one's answer decides whether the summary panel is seen.
PokeAccess::Hooks.wrap_global("pbCustomMessageForSave", "plugin_multi_save_v19", :around) do |args, nxt|
  menu = PokeAccess::MultiSaveV19
  answer = menu.with_question(args[0], args[1]) { nxt.call }
  menu.note_answer(answer)
  answer
end

PokeAccess::Hooks.around_hook("PokemonSaveScreen", :inGameSaveScreen, :optional => true) do |_s, nxt, _a|
  PokeAccess::MultiSaveV19.saving { nxt.call }
end

# The summary panel is read only when it will be seen.
PokeAccess::Hooks.override(PokeAccess::SavePanel, :say, :tag => "multi_save_v19") do |_m, original, _args|
  original.call if PokeAccess::MultiSaveV19.panel_shown?
end
