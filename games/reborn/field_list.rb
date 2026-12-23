module PokeAccess
  # Reborn's Field Notes list (Scene_FieldNotes#buildFieldMenu), whose fields sit under four painted headings the cursor
  # steps over: a field is led by its heading when the cursor comes to it from another group.
  module RebornFieldList
    # The row under the cursor, or nil on a heading, which the scene leaves at once.
    def self.row(win, i)
      menu = menu_of(win)
      text = PokeAccess::Menus.generic_focus(win, i)
      return text unless menu && menu[i]
      return nil if menu[i][:skip]
      entered?(win, menu, i) ? "#{heading(menu, i)}, #{PokeAccess::Menus.unknown_row(text)}" : text
    end

    # The menu of the list on show, or nil for another window of its class.
    def self.menu_of(win)
      return nil unless $scene && win.equal?(PokeAccess.sprite($scene, "command_window"))
      menu = PokeAccess.ivar($scene, :@menu)
      menu.is_a?(Array) && menu.all? { |m| m.is_a?(Hash) } ? menu : nil
    end

    # Whether the cursor came to row i from outside its group, kept while it stays there.
    def self.entered?(win, menu, i)
      last, lead = PokeAccess.ivar(win, :@pa_field_row)
      return lead if last == i
      group = heading(menu, i)
      lead = !group.nil? && (last.nil? || heading(menu, last) != group)
      win.instance_variable_set(:@pa_field_row, [i, lead])
      lead
    end

    # The heading a row sits under, or nil for one outside the groups.
    def self.heading(menu, i)
      return nil unless menu[i] && !menu[i][:back]
      above = menu[0, i].reverse.find { |m| m[:skip] }
      above ? PokeAccess.clean(above[:label].to_s) : nil
    end
  end
end

PokeAccess::Game.define("reborn") do
  screen_reader("Window_CommandPokemonWhiteArrow") { |win, i| PokeAccess::RebornFieldList.row(win, i) }
end
