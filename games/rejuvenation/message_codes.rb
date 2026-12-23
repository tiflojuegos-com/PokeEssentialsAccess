module PokeAccess
  # Rejuvenation's own message codes, worked out before the shared cleaning drops them: trembling text (\st[...]), a
  # variable in capitals (\vu[n]) or worked out by the game, an item's icon, a smiley of the emoticon font, the marks a
  # message takes out for its logs (<char>, a battle line that names who says it; <nolog>) and the characters that stand
  # for pauses.
  module RejuvMessageCodes
    # TextPlaceholders' pauses and picture, then the two ends of a trembling text.
    PAUSES = ["\xEE\x80\x80", "\xEE\x80\x81", "\xEE\x80\x82"]
    TREMBLES = ["\xEE\x80\x83", "\xEE\x80\x84"]
    LOG_MARKS = /<(?:char|nolog)>/i

    # A message with its own codes turned into what they paint; the rest is left to the shared cleaning.
    def self.expand(text)
      return text unless text.is_a?(String)
      t = text.include?("\\") ? codes(text) : text
      t = tags(t) if t.include?("<")
      PAUSES.each { |c| t = t.gsub(c, " ") if t.include?(c) }
      TREMBLES.each { |c| t = t.gsub(c, "") if t.include?(c) }
      t
    rescue StandardError => e
      PokeAccess.swallowed(e)
      text
    end

    # The backslash codes, in the order the game's message works them out.
    def self.codes(text)
      t = text.gsub(/\\vu\[(\d+)\]/i) { variable($1.to_i).upcase }
      t = t.gsub(/\\v\[(\d+)\]/i) { |code| worked_out?($1.to_i) ? variable($1.to_i) : code }
      t.gsub(/\\st\[([^\]]*)\]/i) { $1 }
    end

    # The logs' marks taken out, the item an <icon=...> tag draws, and a smiley where the message changes to the
    # emoticon font.
    def self.tags(text)
      t = text.gsub(LOG_MARKS, "")
      t = t.gsub(/<icon=(\w+)>/i) { (PokeAccess::Data.item_name($1.upcase.to_sym) rescue nil).to_s }
      t.gsub(/<fn=whatsapp emoticons>.*?<\/fn>/mi) { PokeAccess::I18n.t(:rj_emoticon) }
    end

    # Whether the game works a variable out from its name ("s:...") instead of keeping it.
    def self.worked_out?(n)
      ($cache.RXsystem.variables[n] =~ /\As:/) ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # A variable as a message paints it.
    def self.variable(n)
      ((worked_out?(n) ? getMessageVariable(n) : $game_variables[n]) rescue nil).to_s
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  override(PokeAccess, :clean) do |_mod, original, args|
    args[0] = PokeAccess::RejuvMessageCodes.expand(args[0])
    original.call
  end
end
