# Theodore's quest for Magearna (Quest15, Theodore in map 113): five machine parts with no graphic, each an item ball
# event that adds to variable 99 and turns its self switch A on, in Sunshade Cave, Route 9, Glacio Cave, Route 10.2 and
# Route 12. Nothing shows where they lie, so they stay out of the lists save with the assist, by the game's own item
# name; the parts found are counted as they are picked up, and with the assist Theodore's flat names the maps of those
# still missing. The count leaves the info key to the rest of the map.
module PokeAccess
  module NightmareParts
    THEODORE = 113
    FOUND = 99
    PARTS = { 32 => 23, 64 => 21, 68 => 10, 71 => 17, 81 => 22 }
    # The item the parts are, and the one Theodore shows.
    ITEM = :MACHINEPART

    # True once the part of map is picked up.
    def self.found?(map)
      $game_self_switches[[map, PARTS[map], "A"]] ? true : false
    end

    # The hint naming the maps of the parts still missing, or nil with none missing.
    def self.missing_hint
      maps = PARTS.keys.sort.reject { |map| found?(map) }
      return nil if maps.empty?
      [:nmr_pz_parts_hint, { :maps => maps.map { |map| PokeAccess::Locator.map_name(map) }.join(", ") }]
    end
  end
end

PokeAccess::Game.define("nightmare") do
  parts = PokeAccess::NightmareParts
  parts::PARTS.each do |map, id|
    mechanic(:state, map, :part => :magearna_part) do
      auto
      name id, lambda { |_ev| PokeAccess::Data.item_name(parts::ITEM) }, :assist => true,
           :when => lambda { |_ev| !parts.found?(map) }
      hide id, :when => lambda { |_ev| !PokeAccess::Puzzles.assist? }
      count :nmr_pz_parts, :var => parts::FOUND, :of => parts::PARTS.length, :hide_zero => true
      active { false }
    end
  end
  mechanic(:state, parts::THEODORE, :part => :magearna_part) do
    auto
    count :nmr_pz_parts, :var => parts::FOUND, :of => parts::PARTS.length, :hide_zero => true, :announce => false
    phase lambda { PokeAccess::Puzzles.assist? && parts.missing_hint }, :quiet => true,
          :hint => lambda { parts.missing_hint }
  end
end
