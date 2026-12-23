module PokeAccess
  # The v22 party screen (UI::PartyVisuals): a member as its panel (UI::PartyVisualsPanel) draws it, with pokerus in an
  # empty state slot, an annotation in place of HP, state and shiny star, and the tint of the one a switch, an item's
  # move or Softboiled starts from; past the party, the button at the cursor.
  module PartyV22
    # The line for the slot under the cursor.
    def self.line(vis)
      idx = vis.index
      return PokeAccess::Party.plain_row(button(vis, idx)) if idx.is_a?(Integer) && idx >= (::Settings::MAX_PARTY_SIZE rescue 6)
      ann = PokeAccess::Party.slot_annotation(vis, idx)
      PokeAccess::Party.party_line(PokeAccess.ivar(vis, :@party), idx, ann, true, ann.nil?, origin?(vis, idx))
    end

    # The button at idx: the word it is drawn with, else Cancel, or Confirm in multi-select mode with Cancel after it.
    def self.button(vis, idx)
      painted = PokeAccess.clean(PokeAccess.ivar(PokeAccess.sprite(vis, "pokemon#{idx}"), :@text).to_s)
      return painted unless painted.empty?
      confirm = PokeAccess.ivar(vis, :@multi_select) && idx == (::Settings::MAX_PARTY_SIZE rescue 6)
      PokeAccess::I18n.t(confirm ? :pc_confirm : :pc_cancel)
    end

    # Whether the member at idx is the one picked to go somewhere, whose panel is tinted.
    def self.origin?(vis, idx)
      from = (vis.switch_index rescue nil)
      from.is_a?(Integer) && from >= 0 && from == idx
    end
  end
end

# The cursor's moves inside the choosing loops, and the member under it as each loop starts: on opening, once the caller
# has written its annotations, and after a menu, a switch or an item gave the screen back.
PokeAccess::V22.on_nav("UI::PartyVisuals", :set_index, :looped => true) { |vis| PokeAccess::PartyV22.line(vis) }
PokeAccess::V22.on_loop("UI::PartyVisuals", [:navigate, :navigate_choose_pokemon]) do |vis|
  PokeAccess::PartyV22.line(vis)
end
# The key hint the screen writes ("[Action]: Menu"), once, behind the first member.
PokeAccess::Hooks.before_hook("UI::PartyVisuals", :navigate, :optional => true) do |vis, _args|
  PokeAccess::V22.say_action_hint(vis, (PokeAccess.sprite(vis, :storage_text).text rescue nil))
end if PokeAccess::Engine.has?("UI::PartyVisuals")
