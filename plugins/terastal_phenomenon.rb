# Terastal Phenomenon by Lucidious89 and its successor [DBK] Terastallization: the Tera Type icon pbDisplayTeraType paints
# on the summary's first page and in the PC's panel, each where its settings turn it on, and the one the fight menu's
# button takes once pressed (Terastal Phenomenon's alone). ZUD's has no such icon. A terastallized battler's databox
# paints the same strip in place of its Mega icon.
module PokeAccess
  module TerastalPhenomenon
    # The Pokemon's Tera Type in words, or nil where it has none to say.
    def self.mark(pk)
      type = (pk.tera_type rescue nil)
      name = type ? PokeAccess::Data.type_name(type) : nil
      name && !name.to_s.empty? ? PokeAccess::I18n.t(:ss2_adv_tera, :t => name) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Battle.icon_mark(/\Atera_types\z/i, :bt_m_tera)

# The button's picture turns to the battler's Tera Type as it is pressed: said after the button and the move.
PokeAccess::Hooks.around_hook("Battle::Scene", :pbFightMenu_RefreshMechanic, :optional => true) do |_scene, nxt, args|
  mechanic, _index, menu = args
  pressed = mechanic == :tera && menu.mode == 2
  ret = nxt.call
  if mechanic == :tera && !pressed && menu.mode == 2
    PokeAccess.speak(PokeAccess::TerastalPhenomenon.mark(menu.battler), false)
  end
  ret
end

PokeAccess::Hooks.override(PokeAccess::Summary, :header_icons, :tag => "terastal_phenomenon") do |_m, original, args|
  icons = original.call
  shows = (::Settings::SUMMARY_TERA_TYPES rescue false)
  mark = shows ? PokeAccess::TerastalPhenomenon.mark(args[0]) : nil
  mark ? [icons, mark].reject { |s| s.to_s.empty? }.join(", ") : icons
end

PokeAccess::Hooks.override(PokeAccess::Party, :pc_details, :tag => "terastal_phenomenon") do |_m, original, args|
  shows = (::Settings::STORAGE_TERA_TYPES rescue false)
  mark = shows ? PokeAccess::TerastalPhenomenon.mark(args[0]) : nil
  mark ? original.call + [mark] : original.call
end
