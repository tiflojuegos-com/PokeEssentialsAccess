# The words Ashen Frost paints in another colour in its messages because they matter (colours 34 to 36 of
# 002_MessageConfig.rb, its Text Highlighting option), said behind the message.
module PokeAccess
  module AshenHighlights
    # A stretch of a message in one of those colours, its words in $1, up to the next change of colour.
    MARKED = /\\c\[3[456]\](.*?)(?=\\c\[(?!3[456]\])|\\[br]|\\p(?:g|og)\b|<\/?c|\z)/im
    # What a phrase is said without at its ends.
    EDGES = /\A[\s.,;:!?-]+|[\s.,;:!?-]+\z/

    # The highlighted words of a message, each stretch once.
    def self.phrases(message)
      PokeAccess::Util.utf8(message.to_s).scan(MARKED).map { |m| PokeAccess.clean(m[0]).gsub(EDGES, "") }.
        reject { |t| t.empty? }.uniq
    end

    # A message's line with its highlighted words behind it, while the game highlights them and the player hears them.
    def self.with_marks(line, message)
      return line unless message.to_s =~ /\\c\[3[456]\]/i && PokeAccess::Verbosity.keep?(:ashen_highlight, :medium)
      return line if ($PokemonGlobal.texthighlighting rescue 0).to_i == 1
      list = phrases(message)
      list.empty? ? line : "#{line} #{PokeAccess::I18n.t(:ashen_highlight, :words => list.join('; '))}"
    end
  end
end

PokeAccess::Verbosity.define_reading(:ashen_highlight, :vb_ashen_highlight, :vbh_ashen_highlight, :game)

PokeAccess::Game.define("ashenfrost") do
  override(PokeAccess, :dialogue_text) do |_mod, original, args|
    PokeAccess::AshenHighlights.with_marks(original.call, args[0])
  end
end
