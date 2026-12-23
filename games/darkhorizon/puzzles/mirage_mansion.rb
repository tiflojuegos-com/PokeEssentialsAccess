# Mirage Mansion's library (postgame): five events add one to var 31 (maps 151 to 153: two pages on 151, the May 1994 page on
# 152 that brings a ghost to fight and another page there, and the library's page; map 150's opening scene zeroes it), and from
# five on only the middle bookshelf of the three (map 153, event 3) answers; pulling its book opens the secret door (switch 187).
# The page in Trudly's storeroom (map 151, event 19) lies behind two crates (events 16 and 17) that go once var 31 reaches 4.
# Every page and the shelf are in a room of their own, entered only from the hall (map 150). A page read stays where it was
# and reads the same, so which are left is the assist's.
module PokeAccess
  module DHMirage
    HALL = 150
    SCENE = 316
    OPEN = 187
    COUNTED = [[151, 15], [152, 23], [152, 24], [153, 24], [151, 19]]
    STOREROOM = [151, 19]
    CRATES = [16, 17]
    SHELF = 3
    ROOMS = [
      [:hall, HALL, nil, { 3 => :south_west, 5 => :office, 6 => :storeroom, 7 => :south_east, 8 => :north_west, 9 => :library }],
      [:office, 151, [0, 18], { 2 => :hall }], [:storeroom, 151, [21, 40], { 3 => :hall }],
      [:south_west, 152, [0, 15], { 2 => :hall }], [:south_east, 152, [18, 40], { 3 => :hall }],
      [:north_west, 153, [0, 18], { 7 => :hall }], [:library, 153, [21, 40], { 8 => :hall }]
    ]
    PAGES = lambda { [:dh_pz_pages_hint, { :n => left }] }
    GOALS = { [151, 15] => [:office, 15, PAGES], [151, 19] => [:storeroom, 19, PAGES], [152, 23] => [:south_east, 23, PAGES],
              [152, 24] => [:south_west, 24, PAGES], [153, 24] => [:north_west, 24, PAGES],
              :shelf => [:library, SHELF, :dh_pz_book_hint] }

    # True when the page of event e of map m is still unread.
    def self.unread?(m, e)
      !$game_self_switches[[m, e, "A"]]
    end

    # True while the crates still close the way to the storeroom's page.
    def self.boxed?
      $game_variables[31] < 4
    end

    # True when nothing closes the way to the page of event e of map m.
    def self.reached?(m, e)
      !([m, e] == STOREROOM && boxed?)
    end

    # True while the page of event e of map m is listed: in reach until the door opens and, with the assist, unread.
    def self.listed?(m, e)
      !$game_switches[OPEN] && reached?(m, e) && (!PokeAccess::Puzzles.assist? || unread?(m, e))
    end

    # The counted events not done yet.
    def self.left
      COUNTED.select { |m, e| unread?(m, e) }.length
    end

    # What comes next (GOALS): a page of the room the player is in, then the others in reach, and the shelf with none left.
    def self.goal(_room)
      return nil if $game_switches[OPEN] || !$game_switches[SCENE]
      pages = COUNTED.select { |m, e| unread?(m, e) && reached?(m, e) }
      left == 0 ? :shelf : pages.find { |m, _e| m == $game_map.map_id } || pages[0]
    end

    # The bookshelf's name: with the assist, the one that answers once the five are done.
    def self.shelf(ev)
      PokeAccess::Puzzles.assist? && ev.id == SHELF && left == 0 ? :dh_pz_shelf_book : :dh_pz_shelf
    end

    # The events of map that are journal pages.
    def self.notes(map)
      COUNTED.select { |m, _e| m == map }.map { |_m, e| e }
    end
  end
end

PokeAccess::Game.define("darkhorizon") do
  mirage = PokeAccess::DHMirage
  PokeAccess::DHWays.new(mirage::ROOMS, mirage::GOALS) { |room| mirage.goal(room) }.declare(self)

  hall = mirage::HALL
  [hall, 151, 152].each do |map|
    mechanic(:state, map) do
      auto
      pages = PokeAccess::DHMirage.notes(map)
      name pages, :dh_pz_journal_page, :when => lambda { |ev| PokeAccess::DHMirage.listed?(map, ev.id) } unless pages.empty?
      name PokeAccess::DHMirage::CRATES, :dh_pz_crates, :grouped => true, :when => lambda { |_ev| PokeAccess::DHMirage.boxed? } if map == 151
      watch :var => 31, :number => true, :label => :dh_pz_journal_pages
      active { map != hall || $game_switches[PokeAccess::DHMirage::SCENE] }
      solved { $game_switches[PokeAccess::DHMirage::OPEN] }
    end
  end
  mechanic(:state, 153, :part => :journal) do
    auto
    name PokeAccess::DHMirage.notes(153), :dh_pz_journal_page, :when => lambda { |ev| PokeAccess::DHMirage.listed?(153, ev.id) }
    watch :var => 31, :number => true, :label => :dh_pz_journal_pages
    solved { $game_switches[PokeAccess::DHMirage::OPEN] }
  end
  mechanic(:state, 153, :part => :library) do
    auto
    name [3, 4, 5], lambda { |ev| PokeAccess::DHMirage.shelf(ev) }, :when => lambda { |ev| ev.id == PokeAccess::DHMirage::SHELF || !PokeAccess::Puzzles.assist? }
    hide [4, 5], :assist => true
  end
end
