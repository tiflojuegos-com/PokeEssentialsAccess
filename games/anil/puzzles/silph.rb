# Silph Co. (maps 100 to 102, each holding several floors): pads with no sprite move the player to another part of a
# floor or to another map, and magnetic doors open with the two cards (S197 and S198), which the commanders Atlas and
# Atenea give when beaten. The president's office, where Giovanni is beaten (V182 at 9), is reached only through pads
# with the doors open. TOWARDS holds the pads that are the first step of a shortest way from where they stand to the
# office, counted in pads and stairs over the maps' passability, a door opening only from its own side. Two more on each
# side hang on the door of floor 3 (DOOR) that shuts a room with no other way out but its pads: SHUT_IN while it is shut,
# THROUGH once it is open. CROSSING holds, for each map, the tiles of its pads that lead to another of the three: the
# move off them is told apart from the stairs by where it left.
module PokeAccess
  module AnilSilph
    PADS = { 100 => 11..14, 101 => 33..51, 102 => 30..40 }
    TOWARDS = { 100 => [11, 13], 101 => [34, 42, 49, 51], 102 => [31, 33, 34, 37, 38, 39] }
    SHUT_IN = { 101 => [44, 45] }
    THROUGH = { 100 => [12], 102 => [30] }
    DOOR = [101, 86, "A"]
    CROSSING = {
      100 => [[28, 49], [20, 58], [28, 63], [46, 37]],
      101 => [[23, 9], [44, 31], [11, 31], [69, 20], [59, 22], [26, 43], [16, 45], [26, 54], [5, 65], [92, 45], [68, 65]],
      102 => [[7, 10], [43, 18], [61, 8], [61, 13], [89, 29], [16, 43], [5, 64], [64, 44], [78, 66]]
    }
    CARDS = { 197 => :anil_silph_card_atlas, 198 => :anil_silph_card_atenea }
    PROGRESS = 182
    BEATEN = 9

    # The cards still to be won, by switch.
    def self.missing_cards
      CARDS.keys.sort.reject { |s| $game_switches[s] }
    end

    # Whether a pad of this map leads towards the office, as the doors stand.
    def self.towards?(id)
      map = $game_map.map_id
      by_door = $game_self_switches[DOOR] ? THROUGH : SHUT_IN
      [TOWARDS, by_door].any? { |pads| (pads[map] || []).include?(id) }
    end

    # The pad's name; with the assist and both cards, the ones that lead towards the president are told apart.
    def self.label(ev)
      PokeAccess::Puzzles.assist? && missing_cards.empty? && towards?(ev.id) ? :anil_silph_pad_towards : :anil_pad
    end

    # The assist's hint: who has each card still missing, else what the marked pads lead to.
    def self.hint
      missing = missing_cards.map { |s| PokeAccess::I18n.t(CARDS[s]) }
      missing.empty? ? PokeAccess::I18n.t(:anil_silph_hint) : PokeAccess.sentences(missing)
    end
  end
end

PokeAccess::Game.define("anil") do
  silph = PokeAccess::AnilSilph
  silph::PADS.each do |map, pads|
    mechanic(:state, map) do
      auto
      name pads, lambda { |ev| silph.label(ev) }
      sent_back :anil_pad_sent, :events => pads
      silph::CROSSING.each do |from, tiles|
        tiles.each { |x, y| sent_back :anil_pad_sent, :maps => [from], :from => [x - 1, x + 1, y - 1, y + 1] }
      end
      hint lambda { silph.hint }
      solved(nil) { $game_variables[silph::PROGRESS].to_i >= silph::BEATEN }
    end
  end
end
