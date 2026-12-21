module PokeAccess
  # Pokegear theme selector (LinKazamine's plugin): sprite buttons over @commands, [image, name] pairs. Picking one
  # applies it and opens the selector again under it, the focus back on the first; the applied theme shows only in the
  # screen's look, so the reopened selector says it before its focus.
  module PokegearTheme
    @applied = nil

    # Says the focused theme when it changes, led once by the theme just applied.
    def self.poll(scene)
      PokeAccess::Menus.poll_sprite_menu(scene, :@commands, :pgtheme_last) do |entry|
        name = (entry[1] rescue nil)
        applied = @applied
        @applied = nil
        applied ? PokeAccess.sentences([PokeAccess::I18n.t(:pgtheme_applied, :name => applied), name]) : name
      end
    end

    # Keeps the name of the option the selector's loop returned (ret, its index; -1 when left), whose effect applies it.
    def self.picked(scene, ret)
      cmds = PokeAccess.ivar(scene, :@commands)
      @applied = ret.is_a?(Integer) && ret >= 0 && cmds.is_a?(Array) ? (cmds[ret][1] rescue nil) : nil
    end
  end
end

# Reads the focused theme name when it changes, from pbUpdate (every frame).
PokeAccess::Hooks.after_hook("PokemonPokegearTheme_Scene", :pbUpdate, :optional => true) do |scene, _r, _a|
  PokeAccess::PokegearTheme.poll(scene)
end
# The selector's loop, around rather than after it, so the reader of its focus keeps running inside.
PokeAccess::Hooks.around_hook("PokemonPokegearTheme_Scene", :pbScene, :optional => true) do |scene, nxt, _a|
  ret = nxt.call
  PokeAccess::PokegearTheme.picked(scene, ret)
  ret
end
