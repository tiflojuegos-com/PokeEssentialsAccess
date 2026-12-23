# Armonia photo gallery (AlbumScene), on each showPage: the page, how many of its 4 photos are unlocked and what each
# one shows, by its place on the page, while descriptions are said; the info key keeps them.
module PokeAccess
  module ArmoniaAlbum
    # The places of a page in the order of AlbumScene::POSITIONS.
    PLACES = [:arm_album_top_left, :arm_album_top_right, :arm_album_bottom_left, :arm_album_bottom_right]

    # The page's heading: its number, with the total while positions are said, and the photos it shows.
    def self.heading(page, count)
      total = (::ALBUM_PAGES rescue nil)
      pg = if total && PokeAccess::Verbosity.keep?(:positions, :medium)
             PokeAccess::I18n.t(:alb_page, :n => page + 1, :tot => total)
           else
             PokeAccess::I18n.t(:alb_page_bare, :n => page + 1)
           end
      PokeAccess::I18n.t(:alb_gallery, :page => pg, :n => count)
    end

    # The photos a page shows, each with its place and what it shows.
    def self.photos(page)
      rows = []
      PLACES.each_with_index do |place, slot|
        index = page * PLACES.length + slot
        next unless ($game_switches[::ALBUM_SWITCHES[index]] rescue false)
        rows.push(PokeAccess::I18n.t(place, :photo => PokeAccess::ArmoniaPictures.photo(index + 1)))
      end
      rows
    end

    # Says the page and keeps it whole for the info key.
    def self.announce(page)
      rows = photos(page)
      head = heading(page, rows.length)
      whole = PokeAccess.sentences([head].concat(rows))
      PokeAccess::Info.set_info(:text, whole)
      PokeAccess.speak(PokeAccess::Verbosity.descriptions? ? whole : head, true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("armonia") do
  after("AlbumScene", :showPage) { |_scene, _result, args| PokeAccess::ArmoniaAlbum.announce(args[0].to_i) }
  after("AlbumScene", :show, :hook_container => true) { |_scene, _result, _args| PokeAccess::Info.clear_text }
end
