# The words of a hint that asks for a push (games/rocks_common/puzzles/rocks.rb), read back as a player hears them.
module RockWords
  # The first place a text of the active language is in another, with what fills it.
  def match(key, text)
    names = PokeAccess::I18n.table(PokeAccess::I18n.lang)[key.to_s].scan(/%\{(\w+)\}/).flatten
    filled = PokeAccess::I18n.t(key, names.map { |n| [n.to_sym, "<#{n}>"] }.to_h)
    body = Regexp.escape(filled).gsub(/<(\w+)>/) { $1 == "way" ? "(?<way>\\d+ (?:#{ways.keys.join('|')}))" : "(?<#{$1}>\\d+)" }
    found = Regexp.new(body).match(text)
    found && names.map { |n| [n.to_sym, found[n]] }.to_h
  end

  def ways; [[:dir_down, 2], [:dir_left, 4], [:dir_right, 6], [:dir_up, 8]].map { |key, d| [PokeAccess::I18n.t(key), d] }.to_h; end

  def way_of(text)
    n, word = text.split(" ", 2)
    [n.to_i, ways.fetch(word)]
  end
end
