module PokeAccess
  # Game text made speakable (clean): name and money codes substituted, name-box codes turned into the speaker, other
  # codes and tags removed, <br> read as a space, entities decoded, control bytes blanked for say_dialogue's dedup.

  # FIELD_TAGS are the panel separators clean_fields turns into ", ".
  FIELD_TAGS = /<\s*\/?\s*(r|br|ac)\s*\/?\s*>/i

  # A panel's fields joined by ", ": separator tags and runs of commas become one, a digit-grouping comma ("3,000")
  # stays as painted.
  def self.clean_fields(text)
    t = clean(text.to_s.gsub(FIELD_TAGS, ", ")).to_s.strip.gsub(/(\d),(?=\d)/, "\\1\001")
    t.gsub(/\s*(?:,\s*)+/, ", ").sub(/\A,\s*/, "").sub(/,\s*\z/, "").tr("\001", ",")
  end

  # The bare control codes the games' message systems recognise, longest first (\pog before \pg): colours, the window's
  # place and speed, the money, points and savings shown beside it. One missing here takes the word written against it
  # along, or is said with it; one that no text writes stays out where another game's words begin like it.
  BARE_CODES = /\\(?:pksz|wshs|pog|apw|pg|wu|wm|wd|wl|wr|op|or|cl|cn|sh|ss|st|sz|pt|pb|ft|hs|qp|dp|mg|xv|sj|b|r|g)/i

  # The bracketed codes that open a name box above the message: \tg (vanilla), \ta \tb and \js (awakening), \xn \dxn
  # \xna \xnb \xnc (the Mr Gela name windows, Soulstones 2).
  NAME_CODES = /\\(?:tg|ta|tb|js|dxn[abc]?|xn[abc]?)\[([^\]]*)\]/i

  # The tags the games' text drawing takes out as formatting (FORMATREGEXP), written as it reads them: the ones they all
  # share, then gr and lh (Rejuvenation), sh (Perseida) and imp (Tectonic). Other words in angle brackets are painted.
  FORMAT_TAG = /<\/?(?:c[23]?|o|fn|br|fs|i|b|r|pg|pog|u|s|icon|img|ac|ar|al|outln2?|gr|lh|sh|imp)(?:\s*=[^>]*)?>/i

  # Rules a profile adds for the name a box really shows, where the game rewrites the code's name on its way to the
  # window (Reminiscencia's "???").
  @name_filters = []

  # Registers a rule. Yields the name the code carries, returns the name to speak (or nil to keep it).
  def self.register_name_filter(&blk); @name_filters.push(blk); end
  def self.name_filters; @name_filters; end

  # The speaker's name as the box paints it: less its tags, whose commas part no field, the first comma-separated field
  # (the \xn parameter is a whole list of name, colours, font and position), then whatever the profile's rules make of
  # it; a box that shows only question marks (a hidden speaker's "???") is said as the word for an unknown speaker,
  # since a screen reader drops them.
  def self.speaker_name(raw)
    nm = raw.to_s.gsub(FORMAT_TAG, "").split(",")[0].to_s.strip
    @name_filters.each do |f|
      out = (f.call(nm) rescue nil)
      nm = out.to_s if out
    end
    nm =~ /\A\?+\z/ ? PokeAccess::I18n.t(:msg_speaker_unknown) : nm
  rescue StandardError => e
    PokeAccess.swallowed(e)
    raw.to_s
  end

  # The name a message's code opens a box with, as clean says it before the line; empty for a message with none.
  def self.boxed_name(message)
    clean(filled(message)[NAME_CODES]).sub(/:\z/, "")
  end

  # The five character entities the games' text drawing turns back into characters (toUnformattedText and
  # getFormattedText), in its order: &amp; last, so "&amp;quot;" stays "&quot;" as painted.
  ENTITIES = [["&lt;", "<"], ["&gt;", ">"], ["&apos;", "'"], ["&quot;", "\""], ["&amp;", "&"]]

  # The player's money for the \pm code, or "" without a player.
  def self.money_text
    who = (defined?($player) && $player) ? $player : (defined?($Trainer) ? $Trainer : nil)
    (who.money rescue nil).to_s
  end

  # The letter La Base de Sky's messages end a word with by the player's gender: \@ is a or o ("bienvenid\@"), \@a an a
  # or nothing ("entrenador\@a").
  def self.gender_ending(feminine_alone)
    return "a" if (PokeAccess::Engine.player.female? rescue false)
    feminine_alone ? "" : "o"
  end

  # A message with the values its codes stand for written in, as the games do before they read the name of its box. An
  # escaped backslash (a pair) goes first, as the games read it before any other code, so it never starts one. A \n or
  # \sh before a bracket takes no parameter: what the bracket holds is the message's.
  def self.filled(message)
    t = message.to_s.dup
    t.gsub!(/\\\\/, "")
    t.gsub!(/\r?\n/, " ")
    pname = (($player.name rescue nil) || ($Trainer.name rescue nil) || "").to_s
    t.gsub!(/\\(?:[Uu][Pp][Nn]|[Pp][Nn]Upper)/) { pname.upcase } rescue nil
    t.gsub!(/\\(?:[Dd][Pp][Nn](?![a-z])|[Pp][Nn]Lower)/) { pname.downcase } rescue nil
    t.gsub!(/\\[Pp][Nn]/) { pname } rescue nil
    t.gsub!(/\\[Pp][Mm]/) { money_text } rescue nil
    t.gsub!(/\\[Vv]\[(\d+)\]/) { $game_variables ? $game_variables[$1.to_i].to_s : "" } rescue nil
    t.gsub!(/\\@([Aa])?/) { gender_ending($1) }
    t.gsub!(/\\[Cc]\[\d+\]/, "")
    t.gsub!(/\\[Nn](?=\[(?![1-8]\]))/, " ")
    t.gsub!(/\\[Ss][Hh](?=\[)/, "")
    t
  end

  # A message made speakable, as the file's header lists. A code the list lacks goes when it stands alone, in small
  # letters or in two or three capitals: a word after a stray backslash stays ("\A faint...", "\You can try...",
  # "\TTFN").
  def self.clean(message)
    t = filled(message)
    t.gsub!(NAME_CODES) { "#{speaker_name($1)}: " } rescue nil
    t.gsub!(/\\[A-Za-z]{1,4}\[[^\]]*\]/, "")
    t.gsub!(/\\\[[0-9A-Fa-f]{8}\]/, "")
    t.gsub!(/\\[Nn]/, " ")
    t.gsub!(BARE_CODES, "")
    t.gsub!(/\\(?:[a-z]{1,4}|[A-Z]{2,3})(?![A-Za-z])/, "")
    t.gsub!(/\\[.!|^<>~1]/, "")
    t.gsub!(/\\/, "")
    t.gsub!(/<\s*\/?\s*br\s*(?:\/|=[^>]*)?\s*>/i, " ")
    t.gsub!(FORMAT_TAG, "")
    ENTITIES.each { |ent, ch| t.gsub!(ent, ch) }
    t.gsub!(/\|/, " ")
    t.gsub!(/[\x00-\x1f]/, " ")
    t.gsub!(/\s+/, " ")
    t.strip
  end

  # Parts joined as sentences; one that already closes its own ("Teletr.") takes no second mark, nor one that
  # leads into the next (a label ending in a colon, "LISTA DE TARJETAS:"). Empty parts are left out.
  def self.sentences(parts)
    out = ""
    parts.each do |p|
      s = p.to_s.strip
      next if s.empty?
      out << (out =~ /[.!?:]\z/ ? " " : ". ") unless out.empty?
      out << s
    end
    out
  end
end
