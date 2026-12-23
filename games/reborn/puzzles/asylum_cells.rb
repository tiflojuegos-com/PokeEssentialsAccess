# New World Asylum (maps 897 and 898, the two ways into Lin's lair): each cell lies in the dark until its door opens, so
# who is inside stays out of the lists till then. Five doors carry a padlock and take a key two prisoners hand over;
# variable 739, 5 on entering, counts them, and a chained passage gives way after each kind of key.
module PokeAccess
  module RebornAsylum
    MAPS = [897, 898]
    PROGRESS = 739
    CELL = /\A(?:Cell|Blocker\z)/
    # The key each padlocked door takes, by its events: the one that draws the door and those at its sides.
    PADLOCKS = {
      :GOLDKEY => [3, 131, 132, 5, 150, 151], :IVORYKEY => [6, 153, 163, 7, 170, 171], :EBONYKEY => [17, 189]
    }
    # The prisoners who hand over each kind of key, and the count its doors take 739 to; on map 898, 284 is a target.
    KEEPERS = { :GOLDKEY => [[256, 264], 7], :IVORYKEY => [[270, 275], 10], :EBONYKEY => [[283, 284], 13] }
    # The tiles in the dark behind a shut door, from its event: [least x, greatest x, least y, greatest y], by the kind of
    # sheet (asylum3 repeats asylum1), facing and pattern.
    DARK = {
      [1, 2, 0] => [-1, 1, -4, 0], [1, 2, 1] => [-2, 1, -6, 0], [1, 2, 2] => [-1, 1, -4, 0], [1, 2, 3] => [-1, 1, -4, 0],
      [1, 4, 0] => [-1, 0, -5, 0], [1, 4, 1] => [-1, 0, -5, 0], [1, 4, 2] => [-1, 0, -5, 0], [1, 4, 3] => [-1, 0, -5, 0],
      [1, 6, 2] => [-2, 0, -5, 0], [1, 6, 3] => [-1, 1, -5, 0], [1, 8, 0] => [-1, 1, -4, 0], [1, 8, 1] => [-1, 0, -4, 0],
      [1, 8, 2] => [0, 2, -5, 0], [2, 2, 0] => [0, 1, -4, -1], [2, 2, 1] => [-1, 1, -4, -1], [2, 2, 2] => [0, 1, -4, -1],
      [2, 2, 3] => [-1, 1, -4, -1], [2, 4, 0] => [0, 1, -4, -1], [2, 4, 1] => [-1, 1, -4, -1],
      [2, 4, 2] => [-1, 1, -5, -1], [2, 4, 3] => [-2, 1, -5, -1], [2, 6, 0] => [-1, 2, -4, -1],
      [2, 6, 1] => [-1, 2, -5, -1]
    }

    # The box of tiles a shut door leaves in the dark, [least x, greatest x, least y, greatest y], or nil for any other
    # event.
    def self.dark(ev)
      kind = { "asylum1" => 1, "asylum2" => 2, "asylum3" => 1 }[ev.character_name.to_s]
      box = kind && DARK[[kind, ev.direction, ev.pattern]]
      box && [ev.x + box[0], ev.x + box[1], ev.y + box[2], ev.y + box[3]]
    end

    # True for someone in a cell still dark.
    def self.unseen?(ev)
      return false unless MAPS.include?(($game_map.map_id rescue nil)) && !dark(ev)
      return false if ev.character_name.to_s.empty?
      ($game_map.events || {}).values.any? do |door|
        box = dark(door)
        box && ev.x.between?(box[0], box[1]) && ev.y.between?(box[2], box[3])
      end
    end

    # A cell door: shut, with a padlock, and with the assist the key it takes; nil for whoever stands where a door was.
    def self.label(ev)
      return nil if PokeAccess::RebornPeople.person_sheet?(ev.character_name.to_s)
      key = (PADLOCKS.find { |_k, ids| ids.include?(ev.id) } || [])[0]
      return :rbn_as_cell unless key
      return :rbn_as_padlock unless PokeAccess::Puzzles.assist?
      [:rbn_as_padlock_key, { :key => PokeAccess::Data.item_name(key) }]
    end

    # The kind of key the next chained passage waits for, or nil once all three gave way.
    def self.wanted
      now = $game_variables[PROGRESS].to_i
      [:GOLDKEY, :IVORYKEY, :EBONYKEY].find { |key| now < KEEPERS[key][1] }
    end

    # Whether an event draws someone still there, not a thing of the room.
    def self.prisoner?(ev)
      sheet = ev.character_name.to_s
      !sheet.empty? && !PokeAccess::RebornThings.thing_sheet?(sheet)
    end

    # With the assist, which key opens the doors that count now and who still has one to give.
    def self.hint
      key = wanted
      return nil unless key
      left = KEEPERS[key][0].map { |id| $game_map.events[id] }.compact.select { |ev| prisoner?(ev) }
      name = PokeAccess::Data.item_name(key)
      return [:rbn_as_hint_doors, { :key => name }] if left.empty?
      [:rbn_as_hint, { :key => name, :who => left.map { |ev| PokeAccess::Locator.plain_name(ev) }.join(", ") }]
    end
  end
end

PokeAccess::Game.define("reborn") do
  asylum = PokeAccess::RebornAsylum
  mechanic(:state, asylum::MAPS) do
    auto
    name asylum::CELL, lambda { |ev| asylum.label(ev) }, :grouped => true
    name(/\AChain\d/, :rbn_as_chain)
    hide(/./, :when => lambda { |ev| asylum.unseen?(ev) && !PokeAccess::Puzzles.assist? })
    hint lambda { asylum.hint }
    active { PokeAccess::Puzzles.assist? && !asylum.wanted.nil? }
    solved(nil, :quiet => true) { asylum.wanted.nil? }
  end
end
