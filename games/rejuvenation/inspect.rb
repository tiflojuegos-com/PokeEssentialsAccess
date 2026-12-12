module PokeAccess
  # Rejuvenation's Inspect report (pbShowBattleStats, read by rv_common's InspectRV) paints types as <icon=typeX> marks
  # and statuses as <img=...statusX>, worded in each row and in the whole report on the info key. The team preview it
  # paints beside a trainer's battler (drawPartyPreview) ends that report, as the game's own ttsPartyPreview words it,
  # which Blindstep's last row also says when chosen.
  module RejuvInspect
    TYPE_RUN = /(?:<icon=type(\w+)>\s*)+/
    TYPE_ICON = /<icon=type(\w+)>/
    STATUS_ICON = /<img=[^>]*status(\w+)>/

    # The name of a type icon's type, through the game's getTypeName.
    def self.type_word(type)
      PokeAccess::DataRV.type_name(type.to_sym) || PokeAccess::Util.capitalized(type)
    end

    # A report row with a run of type icons as their names, a list, and a status icon as the status's word; the rest of
    # its markup cleaned.
    def self.worded(row)
      t = row.to_s.gsub(TYPE_RUN) { |run| " #{run.scan(TYPE_ICON).flatten.map { |ty| type_word(ty) }.join(', ')} " }
      t = t.gsub(STATUS_ICON) { " #{PokeAccess::DataRV.status_name($1.to_sym)} " }
      PokeAccess.clean(t)
    end

    # The row under the cursor, worded.
    def self.row(win, i)
      cmds = win.instance_variable_get(:@commands)
      (cmds.is_a?(Array) && cmds[i]) ? worded(cmds[i]) : nil
    end

    # Notes the battler whose team the report about to show previews; nil forgets it as a report starts.
    def self.preview=(index); @preview = index; end

    # The team preview the report paints, in the game's words for its reader; nil where it paints none.
    def self.preview_text
      index = @preview
      @preview = nil
      scene = (PokeAccess::Battle.battle.scene rescue nil)
      return nil if index.nil? || scene.nil?
      lines = PokeAccess::OwnVoiceRV.heard { scene.send(:ttsPartyPreview, index) }
      lines.empty? ? nil : lines.join("\n").split("\n").map { |l| PokeAccess.clean(l) }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The whole report for the info key: the message above the list, each row worded, then the team preview.
    def self.report_text(msgwindow, rows)
      head = (msgwindow.text rescue nil)
      PokeAccess.sentences([head].concat(Array(rows)).map { |r| worded(r) }.concat(Array(preview_text)))
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  screen_reader("Window_AdvancedCommandPokemon_NoPageScroll") { |win, i| PokeAccess::RejuvInspect.row(win, i) }

  override("PokeAccess::InspectRV", :report_text) do |_mod, _original, args|
    PokeAccess::RejuvInspect.report_text(args[0], args[1])
  end

  kernel("pbShowBattleStats", :before) { |_args, _r| PokeAccess::RejuvInspect.preview = nil }
  kernel("drawPartyPreview", :before) { |args, _r| PokeAccess::RejuvInspect.preview = args[0] }
  kernel("ttsPartyPreview", :around) { |_args, nxt| PokeAccess::OwnVoiceRV.relayed { nxt.call } }
end
