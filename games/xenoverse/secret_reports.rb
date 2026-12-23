module PokeAccess
  # The secret reports (0253, SecretReportScreen): a list of pages in a command window beside the diary's title and how
  # many of its pages were found, and, over each page read, the picture of that page, whose drawing is described before
  # its text.
  module XenoverseReports
    # Says what the screen paints beside the list as it opens: the title and the pages found and there are.
    def self.opened(rows)
      PokeAccess.speak(PokeAccess.sentences(rows.map { |row| PokeAccess.clean(row[0].to_s) }), false)
    end

    # Says the drawing on a page of Tamara's diary, queued ahead of its text.
    def self.page(scene, id)
      return unless (PokeAccess.ivar(scene, :@reports)[:id] rescue nil) == :TamaraReports && (0..10).include?(id)
      PokeAccess.speak(PokeAccess::I18n.t("xenoverse_diary_#{id}".to_sym), false)
    end
  end

  # The crafting table (0200, ItemCrafterScene, from the Item Crafter): the item to make (left and right), what each of
  # its two materials asks and how many the bag holds, and Create and Exit under it (@select 3, 2 and 1).
  module XenoverseCrafting
    # The focus's key and line, as text paints them; nil while the item shown is not the one chosen yet.
    def self.focus(scene, _opening = nil)
      items = PokeAccess.ivar(scene, :@items)
      index = PokeAccess.ivar(scene, :@item)
      select = PokeAccess.ivar(scene, :@select)
      return nil unless items.is_a?(Array) && index.is_a?(Integer) && items[index]
      rows = PokeAccess::XenoversePainted.of_sprite(PokeAccess.sprite(scene, "overlay"))
      name = PokeAccess::Data.item_name(items[index]).to_s
      start = rows.rindex(name)
      return nil unless start && rows.length >= start + 4
      return [select, rows[select == 2 ? -2 : -1]] unless select == 3
      line = PokeAccess::Verbosity.list_entry(name, index + 1, items.length)
      text = PokeAccess.sentences([line].concat(rows[start + 1..-3]))
      [[index, rows], text]
    end
  end
end

PokeAccess::SceneWatcher.wire("ItemCrafterScene", :action, PokeAccess::XenoverseCursorScreen.new(:xenoverse_crafting) do |scene, opening|
  PokeAccess::XenoverseCrafting.focus(scene, opening)
end)
PokeAccess::Game.define("xenoverse") do
  on_paint("SecretReportScreen", :setUpScreen) { |_scene, rows, _a| PokeAccess::XenoverseReports.opened(rows) }
  before("SecretReportScreen", :readPage) { |scene, args| PokeAccess::XenoverseReports.page(scene, args[0]) }
end
