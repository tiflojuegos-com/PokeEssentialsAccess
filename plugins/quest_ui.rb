# Quest journal (Modern Quest System + UI, Window_Quest; not Marin's Questlog, read by easy_questing.rb): the
# list's quests, named through $quest_data by id, the category tab and the two detail pages.
module PokeAccess
  module QuestUI
    # The focused quest (on an empty tab, what empty_text says it paints): its name, and from the quest reading's
    # medium level the marks the list draws for a story quest (bold) and a new one (badge) and the colour of its name; the
    # info key keeps the whole row.
    def self.text(win, i)
      quests = win.instance_variable_get(:@quests)
      return empty_text if quests.is_a?(Array) && quests.empty?
      return nil unless quests.is_a?(Array) && i >= 0 && i < quests.length
      q = quests[i]
      return nil if q.nil?
      nm = quest_name(q.id)
      return nil if nm.nil? || nm.to_s.empty?
      parts = [[PokeAccess.clean(nm.to_s), :brief]]
      parts.push([PokeAccess::I18n.t(:quest_story), :medium]) if story_mark?(q)
      parts.push([PokeAccess::I18n.t(:quest_new), :medium]) if new_badge?(q)
      mark = color_mark(q)
      parts.push([mark, :medium]) if mark
      PokeAccess::Verbosity.info_line(:quest, parts)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A quest's name as the screen paints it, or nil. A game that paints it through its translations redefines this from
    # its profile.
    def self.quest_name(id)
      $quest_data.getName(id)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether the row's bold tells a story quest from the rest. A game that writes them all in bold redefines this from
    # its profile.
    def self.story_mark?(q)
      (q.story rescue false) ? true : false
    end

    # Whether the row carries the "new" badge: the quest's own flag, the plugin's test. A game whose copy
    # draws it on fewer rows narrows this from its profile.
    def self.new_badge?(q)
      (q.new rescue false) ? true : false
    end

    # The colours colorQuest knows by name that events give a quest, and the key each is said with. Its white and gray are
    # those of plain text.
    COLORS = [["red", :quest_in_red], ["green", :quest_in_green], ["blue", :quest_in_blue], ["purple", :quest_in_purple],
              ["yellow", :quest_in_yellow], ["orange", :quest_in_orange], ["cyan", :quest_in_cyan],
              ["magenta", :quest_in_pink]]

    # The word for the colour a quest's name is painted in, or nil for the plain ones. A game where a colour means more, or
    # nothing, redefines this from its profile.
    def self.color_mark(quest)
      color = (quest.color rescue nil)
      return nil if color.nil? || color == colorQuest(nil)
      row = COLORS.find { |name, _key| colorQuest(name) == color }
      row ? PokeAccess::I18n.t(row[1]) : nil
    end

    # Speaks a detail page on its draw. Every $quest_data getter takes the quest id, never the Quest object,
    # which getName's const_get cannot take.
    def self.detail(quest, page)
      id = (quest.id rescue nil)
      return if id.nil?
      nm = quest_name(id)
      return if nm.nil? || nm.to_s.empty?
      parts = [PokeAccess.clean(nm.to_s)]
      (page == :other ? other_lines(quest, id) : description_lines(quest, id)).each do |line|
        t = PokeAccess.clean(line.to_s)
        parts.push(t) unless t.empty? || t == "nil"
      end
      PokeAccess.speak(parts.join(". "), true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Page one: the overview, plus what the current stage asks and where, each after the label the page paints before
    # it (Overview, Task, Location).
    def self.description_lines(quest, id)
      stage = (quest.stage rescue nil)
      [labeled(:quest_overview, (overview(id, stage) rescue nil)),
       labeled(:quest_task, ($quest_data.getStageDescription(id, stage) rescue nil)),
       PokeAccess::I18n.t(:quest_location, :text => shown(($quest_data.getStageLocation(id, stage) rescue nil)))]
    end

    # A field after its label, or nil for a blank one.
    def self.labeled(key, v)
      t = PokeAccess.clean(v.to_s)
      (t.empty? || t == "nil") ? nil : PokeAccess::I18n.t(key, :text => t)
    end

    # The quest's overview, which the plugin keeps per quest. A game that edits it to follow the stage
    # redefines this from its profile.
    def self.overview(id, _stage)
      $quest_data.getQuestDescription(id)
    end

    # Page two: progress, giver, where it started, the time (the plugin's strftime) under the label the page gives it,
    # and the reward, hidden while the quest runs as on screen.
    def self.other_lines(quest, id)
      total = ($quest_data.getMaxStagesForQuest(id) rescue nil)
      stage = (quest.stage rescue nil)
      lines = [stage_line(stage, total)].compact
      lines.push(PokeAccess::I18n.t(:quest_giver, :who => shown(($quest_data.getQuestGiver(id) rescue nil))))
      lines.push(PokeAccess::I18n.t(:quest_where, :where => shown((quest.location rescue nil))))
      when_at = (time_text(quest) rescue nil)
      lines.push(PokeAccess::I18n.t(time_key(id), :when => when_at)) if when_at && !when_at.to_s.empty?
      lines.push(PokeAccess::I18n.t(:quest_reward, :what => reward(id)))
      lines
    end

    # The quest's time as page two writes it; a game that writes the month in its own language redefines this from its
    # profile.
    def self.time_text(quest)
      quest.time.strftime("%B %d %Y %H:%M")
    end

    # What an empty tab paints in its list: nothing in the plugin; a game that writes a word there redefines this from
    # its profile.
    def self.empty_text
      nil
    end

    # The progress line page two paints, or nil without one. A game whose page paints none redefines this from its
    # profile.
    def self.stage_line(stage, total)
      stage && total ? PokeAccess::I18n.t(:quest_stage, :n => stage, :tot => total) : nil
    end

    # The key of the time's label, as drawOtherInfo picks it: start for an active quest, completion for a completed
    # one, failure otherwise.
    def self.time_key(id)
      return :quest_time_start if (getActiveQuests.include?(id) rescue false)
      return :quest_time_done if (getCompletedQuests.include?(id) rescue false)
      :quest_time_failed
    end

    # What the screen puts on a blank field. The data stores the literal string "nil" for an unset giver or location
    # and the plugin paints "???" instead, which some copies' data already answers; said as a word since a screen reader
    # drops the question marks.
    def self.shown(v)
      s = v.to_s
      (s.empty? || s == "nil" || s =~ /\A\?+\z/) ? PokeAccess::I18n.t(:quest_unset) : s
    end

    def self.reward(id)
      r = ($quest_data.getQuestReward(id) rescue nil)
      active = (getActiveQuests.include?(id) rescue false)
      return PokeAccess::I18n.t(:quest_hidden) if active || r.nil? || r.to_s =~ /\A(?:nil|\?*)\z/
      r
    end

    # The tab the journal is on, as the heading painted to a bitmap says it ("Active tasks"): the last painted row that
    # holds the tab's name, as the list's come before it, else the name alone. The tab's index is @current_quest, @quest_list_type in Tectonic's copy.
    # param pairs what the heading's draw painted, as PaintCapture.sample gives it
    # param opening true as the journal opens, whose keys follow the heading while hints are said
    def self.category(scene, pairs = nil, opening = false)
      names = PokeAccess.ivar(scene, :@quests_text)
      i = PokeAccess.ivar(scene, :@current_quest)
      i = PokeAccess.ivar(scene, :@quest_list_type) if i.nil?
      return unless names.is_a?(Array) && i.is_a?(Integer) && names[i]
      label = PokeAccess.clean(names[i].to_s)
      return if label.empty?
      rows = Array(pairs).map { |r| [PokeAccess.clean(r[0].to_s), r[1]] }
      at = rows.rindex { |r| r[0].include?(label) }
      heading = at ? rows[at][0] : label
      keys = opening && at ? keys_line(rows[at + 1, rows.length]) : ""
      PokeAccess.speak(keys.empty? ? heading : PokeAccess::Verbosity.with_hint(heading, keys), true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The keys the journal writes at its foot ("ARROWS: Navigate", "A/S: Jump Down/Up"), as the player has them now; a
    # label with nothing after it ("New Activity:", beside its badge) is left out.
    # param rows what was painted after the heading, as [text, source]
    def self.keys_line(rows)
      foot = rows.select { |r| r[1] == :formatted }.map { |r| r[0] }
      PokeAccess.sentences(foot.select { |t| t =~ /\A[^:]+:\s*\S/ }.map { |t| PokeAccess::KeyHints.localize(t) })
    end
  end
end

PokeAccess::Menus.def_extractor("Window_Quest") { |win, i| PokeAccess::QuestUI.text(win, i) }

# A tab change: the category as its heading paints it, then its first quest, the list's slot cleared as the cursor
# goes back to 0.
PokeAccess::Hooks.on_paint("QuestList_Scene", :swapQuestType, :optional => true) do |scene, pairs, _a|
  PokeAccess::QuestUI.category(scene, pairs)
  PokeAccess::Cursor.reset(PokeAccess.sprite(scene, "itemlist"), :cmd_focus)
end

# pbStartScene paints the category itself; swapQuestType only runs after a LEFT or RIGHT. Before and after, not
# around: its fade-in updates the list, whose reader must stay quiet under the guard so the heading comes first.
PokeAccess::Hooks.before_hook("QuestList_Scene", :pbStartScene, :optional => true) do |_s, _a|
  PokeAccess::PaintCapture.arm(:quest_head)
end
PokeAccess::Hooks.after_hook("QuestList_Scene", :pbStartScene, :optional => true) do |scene, _r, _a|
  PokeAccess::QuestUI.category(scene, PokeAccess::PaintCapture.take_pairs(:quest_head), true)
end

# The two pages of the detail view: each draw method runs when its page comes up, which is the page change.
PokeAccess::Hooks.after_hook("QuestList_Scene", :drawQuestDesc, :optional => true) do |_s, _r, args|
  PokeAccess::QuestUI.detail(args[0], :description)
end
PokeAccess::Hooks.after_hook("QuestList_Scene", :drawOtherInfo, :optional => true) do |_s, _r, args|
  PokeAccess::QuestUI.detail(args[0], :other)
end

# Back from the detail (pbQuest, its loop) to the list on the same index: the list's slot is released so the
# generic reader says the row again.
PokeAccess::Hooks.around_hook("QuestList_Scene", :pbQuest, :optional => true) do |scene, nxt, _a|
  begin
    nxt.call
  ensure
    PokeAccess::Cursor.reset(PokeAccess.sprite(scene, "itemlist"), :cmd_focus)
  end
end

PokeAccess::Verbosity.define_reading(:quest, :vb_quest, :vbh_quest, :game)
PokeAccess::Hooks.clear_info_on("QuestList_Scene", :pbEndScene)
