# The Bruna Ruins' chambers (map 383): each chamber comes twice, before and after its tile puzzle, and its door asks a
# riddle answered on the Unown notebook (unownWord, compared by a script the core does not read), which writes only with
# the letters whose Unown have been seen. With the assist, the word each door wants until it opens, and the letters of it
# still to be seen, which the wild Unown of map 382 show.
module PokeAccess
  module CNRiddle
    UNOWN_MAP = 382

    # The letters of a word whose Unown the player has not seen; none where the game cannot be asked.
    def self.unseen(word)
      shape = PokeAccess.const_at("UNOWN_SHAPE").to_s
      word.split("").uniq.select { |ch| (i = shape.index(ch)) && !$player.pokedex.seen_form?(:UNOWN, 0, i) }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # The assist's line for a door that wants word.
    def self.line(word)
      left = unseen(word)
      parts = [PokeAccess::I18n.t(:puzzle_answer, :a => word)]
      unless left.empty?
        place = PokeAccess::Locator.map_name(UNOWN_MAP).to_s
        parts.push(PokeAccess::I18n.t(:cons_riddle_letters, :list => left.join(", "), :place => place))
      end
      PokeAccess.sentences(parts)
    end

    # A test for the doors of a riddle on a map, while they have not opened.
    def self.shut(map, ids)
      lambda { |ev| ids.include?(ev.id) && !$game_self_switches[[map, ev.id, "A"]] }
    end
  end
end

PokeAccess::Game.define("consonancia") do
  riddle = PokeAccess::CNRiddle
  mechanic(:state, 383) do
    auto
    { "HOOH" => [17, 19], "HUIDA" => [21, 23], "PIEDRAAGUA" => [25, 27], "DESTELLO" => [29, 31] }.each do |word, doors|
      on_use riddle.shut(383, doors), lambda { riddle.line(word) }, :assist => true
    end
  end
end
