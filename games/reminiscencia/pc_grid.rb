# Reminiscencia's PC box is eight slots wide over seven rows: the columns are the game's NUMROWS, which is the
# horizontal stride its cursor moves by (the names are swapped in its script). Its panel (pbUpdateOverlay in 1350
# PScreen_Storage_NEW) writes no ability, and draws a bar of the Pokemon's HP and the icon of its status.
module PokeAccess
  module ReminStorage
    # A stored Pokemon's details as the panel shows them, as [text, level] pairs: the shiny star, the types, the item,
    # the bar's share and the status; a fainted one is told by its line.
    def self.details(pk)
      party = PokeAccess::Party
      out = []
      out.push([party.shiny_word(pk), :full]) if party.shiny?(pk)
      types = PokeAccess::Data.pokemon_types(pk)
      out.push([PokeAccess::I18n.t(:pc_types, :t => types.join(" ")), :full]) unless types.empty?
      item = party.item_shown(pk)
      out.push([item ? PokeAccess::I18n.t(:pc_item, :i => item) : PokeAccess::I18n.t(:pc_no_item), :medium])
      [party.hp_share(pk), party.status_word((pk.status rescue nil))].compact.each { |text| out.push([text, :full]) }
      out
    end
  end
end

PokeAccess::Game.define("reminiscencia") do
  override("PokeAccess::Party", :box_columns) do |_mod, original, _args|
    n = (PokeAccess.const_at("NUMROWS") rescue nil)
    (n.is_a?(Integer) && n > 0) ? n : original.call
  end
  override("PokeAccess::Party", :pc_details) { |_mod, _original, args| PokeAccess::ReminStorage.details(args[0]) }
end
