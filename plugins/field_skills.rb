# [MUI] Improved Field Skills: the party menu's own row for them ("HM Skills") is painted in a field move's blue, and is
# the way into their list, no move. Inside it core says each move by its colour, blue or grey.
module PokeAccess
  module FieldSkills
    # The name the plugin's row shows in the party menu, or nil.
    def self.row_name
      name = nil
      MenuHandlers.each(:party_menu) { |option, hash| name = hash["name"] if option == :field_skill }
      name.is_a?(Proc) ? name.call : (name && _INTL(name))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The focused row's plain label when it is the plugin's, or nil.
    def self.own_row(win)
      return nil unless defined?(Window_CommandPokemonColor) && win.is_a?(Window_CommandPokemonColor)
      label = (win.instance_variable_get(:@commands)[win.index] rescue nil)
      label && label == row_name ? label.to_s : nil
    end
  end
end

PokeAccess::Hooks.override(PokeAccess::Menus, :focused_text, :tag => "field_skills") do |_m, original, args|
  PokeAccess::FieldSkills.own_row(args[0]) || original.call
end
