# Ancient Platinum's copy of Roei's Badgecase UI (BadgeCase_Scene, "Badges" in the pause menu, and the page shown as a
# badge is won), edited to read its own Badges table: the case holds the table's entries as hashes and finds a badge by
# its order or name, and drawBadgePage takes the badge. A grid of pictures with no words, two rows of four, each with a
# page behind confirm once held. The grid says the badge under the cursor, by its name where its page can be opened, held or
# not, and its place; the page says what it paints top to bottom, with the type its icon shows.
module PokeAccess
  module APBadgeCase
    # Heights the page paints its rows at: the type row, whose value is an icon, and the three of the ace Pokemon.
    TYPE_ROW = 118
    ACE_ROWS = [304, 324, 358]

    # The badge under the cursor, named where its page can be opened, held or not and its place, or the page it shows.
    def self.line(entry, index, scene)
      return PokeAccess::Cursor.current(scene, :ap_badge_page) if page?(scene)
      list = PokeAccess.ivar(scene, :@badges)
      held = ::Badges.has?(::Badges.get_badge_from_data(list, index))
      shown = PokeAccess.ivar(scene, :@badges_showed)
      parts = [PokeAccess::I18n.t(held ? :case_held : :case_missing), PokeAccess::I18n.t(:loc_count, :n => index + 1, :total => shown)]
      opens = held || PokeAccess.const_at("BadgecaseSetting::SHOW_UNOBTAINED_BADGES") == true
      (opens ? [PokeAccess.clean(entry[:Name].to_s)] : []).concat(parts).join(", ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # True while the scene shows one badge's page instead of the grid.
    def self.page?(scene)
      PokeAccess.ivar(scene, :@badgepage) == true
    end

    # What has to change for a new read: the place, and grid or page.
    def self.key(scene, index)
      [index, page?(scene)]
    end

    # Keeps the page just painted, its rows by height joined as sentences (the page paints each row's label before its
    # value), the type of the badge under the cursor named after its label where an icon stands for it and the ace
    # Pokemon's label and name as one line.
    def self.painted(scene, rows)
      badge = ::Badges.get_badge_from_data(PokeAccess.ivar(scene, :@badges), PokeAccess.ivar_i(scene, :@badgeindex))
      by_y = {}
      (rows || []).each { |r| (by_y[r[3]] ||= []).push(r) }
      lines = []
      ace = []
      by_y.keys.sort.each do |y|
        cells = by_y[y].map { |r| PokeAccess.clean(r[0]) }.reject { |t| t.empty? }
        cells.push((GameData::Type.get(::Badges.type(badge)).name rescue nil)) if y == TYPE_ROW && cells.length == 1
        ACE_ROWS.include?(y) ? ace.concat(cells) : lines.push(cells.compact.join(" "))
      end
      lines.push(ace.join(" ")) unless ace.empty?
      PokeAccess::Cursor.store(scene, :ap_badge_page, PokeAccess.sentences(lines))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("ancientplatinum") do
  on_paint("BadgeCase_Scene", :drawBadgePage) { |scene, rows, _args| PokeAccess::APBadgeCase.painted(scene, rows) }
  focus_reader("BadgeCase_Scene", :on => :pbUpdate, :index => :@badgeindex, :items => :@badges, :close => :pbEndScene,
                                  :key => proc { |scene, index| PokeAccess::APBadgeCase.key(scene, index) }) do |entry, index, scene|
    PokeAccess::APBadgeCase.line(entry, index, scene)
  end
end
