module PokeAccess
  # Decades' summary writes in each page's title what the accept key does there ("Info [C] Easy IV", "Skills [C] EV Edit"),
  # on the mementos page before a picture of that key ("View mementos:"), and beside each stat of the skills page its
  # effort values, Attack's on both the attack rows, which train as one.
  module DecadesSummary
    # A page's title with a key in it.
    TITLED_KEY = /\A[^\[\]]+(\[[^\]]{1,16}\] .+)\z/
    # The mementos page's line before the picture of the accept key.
    PICTURED_KEY = /\A(View mementos):\z/

    # The painted lines with each of those left as its key and what the key does, as core reads a key hint.
    def self.key_lines(lines)
      Array(lines).map do |l|
        case PokeAccess.clean(l.to_s)
        when TITLED_KEY then $1
        when PICTURED_KEY then "[C] #{$1}"
        else l
        end
      end
    end

    # The effort values as the skills page writes them, a row a stat.
    def self.effort_line(pk)
      rows = []
      GameData::Stat.each_main do |s|
        shown = s.id == :SPECIAL_ATTACK ? :ATTACK : s.id
        rows.push(PokeAccess::I18n.t(:ev_row, :stat => s.name, :n => pk.ev[shown].to_i))
      end
      "#{rows.join(', ')}."
    end
  end
end

PokeAccess::Game.define("decades") do
  override("PokeAccess::Summary", :with_hints) do |_mod, original, args|
    args[1] = PokeAccess::DecadesSummary.key_lines(args[1])
    original.call
  end
  override("PokeAccess::SummaryGameData", :stats_extras) do |_mod, original, args|
    [PokeAccess::DecadesSummary.effort_line(args[0])].concat(original.call || [])
  end
end
