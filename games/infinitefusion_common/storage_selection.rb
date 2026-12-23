module PokeAccess
  # Infinite Fusion's PC, in both games: the multi-select mode draws a rectangle from its first corner to the cursor
  # (PokemonStorageScene#pbUpdateSelectionRect, redrawn after each move) and a filtered box dims the icons its filter
  # leaves out (PokemonBoxIcon#apply_filter: opacity 80, @enabled false), as the Hoenn Safari's release screen does with
  # every Pokemon not caught on that Safari. Each redraw of the rectangle over a slot says, queued after the slot, how
  # many Pokemon it covers and how many of them are dimmed; one over the box name or a button (a negative selection)
  # says nothing. The rectangle going away (Back, a menu left) is said too; when its Pokemon go into the hand, drawn
  # beside the arrow until they are put down, every slot says how many are there. A dimmed Pokemon's slot says so, in
  # the box and in the party column (Party.slot_marks and Party.party_slot_marks). The rest of that release screen
  # (SafariReleaseStorageScreen, preventive: no 1.3.2 map calls release_caught_pokemon) is the PC the core reads; once
  # the Safari maps ship, check it still opens in multi-select with the catches as its filter.
  module IFStorageSelection
    # The party column's box index, as the game's selection names it (SelectionConstants::BOX_NAME).
    PARTY = -1

    # Says how many Pokemon the rectangle covers now, while a multi-selection is open, and its closing.
    def self.redrawn(scene, box, selected)
      screen = PokeAccess.ivar(scene, :@screen)
      open = (screen.multiSelectRange rescue nil) ? true : false
      was = PokeAccess.ivar(scene, :@access_if_selecting)
      scene.instance_variable_set(:@access_if_selecting, open)
      return PokeAccess.speak(PokeAccess::I18n.t(:if_pc_sel_off), false) if was && !open
      return unless open && selected.is_a?(Integer) && selected >= 0
      storage = PokeAccess.ivar(scene, :@storage)
      held = (screen.getMultiSelection(box, selected) || []).select { |i| pokemon_at(storage, box, i) }
      dim = held.select { |i| dimmed?(scene, box, i) }.length
      t = PokeAccess::I18n
      line = t.t(:if_pc_sel, :n => held.length)
      line = "#{line}, #{t.t(:if_pc_sel_dim, :n => dim)}" if dim > 0
      PokeAccess.speak(line, false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Runs the taking or putting down of a group: a change of what is in hand says the slot under the cursor again,
    # which tells it, in place of the closing of the rectangle taken; a refusal leaves the rectangle open.
    def self.handling(screen)
      scene = PokeAccess.ivar(screen, :@scene)
      was = in_hand(screen)
      selecting = PokeAccess.ivar(scene, :@access_if_selecting)
      scene.instance_variable_set(:@access_if_selecting, false)
      ret = yield
      if in_hand(screen) == was
        scene.instance_variable_set(:@access_if_selecting, selecting)
      else
        PokeAccess::Cursor.reset(scene, :pc_key)
      end
      ret
    end

    # How many Pokemon the hand holds as a group.
    def self.in_hand(screen)
      screen.respond_to?(:multiheldpkmn) ? (screen.multiheldpkmn || []).length : 0
    end

    def self.pokemon_at(storage, box, i)
      box == PARTY ? (storage.party[i] rescue nil) : (storage[box, i] rescue nil)
    end

    # The words a slot's line takes for its icon: unavailable while the filter dims it.
    def self.marks(scene, box, i)
      i.is_a?(Integer) && dimmed?(scene, box, i) ? [PokeAccess::I18n.t(:if_pc_dim)] : []
    end

    # Whether the icon of slot i (in the box shown, or the party column) is dimmed by the screen's filter.
    def self.dimmed?(scene, box, i)
      sprites = PokeAccess.ivar(scene, :@sprites)
      holder = sprites ? sprites[box == PARTY ? "boxparty" : "box"] : nil
      icons = PokeAccess.ivar(holder, :@pokemonsprites)
      icon = icons ? icons[i] : nil
      !icon.nil? && PokeAccess.ivar(icon, :@enabled) == false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end
  end
end

PokeAccess::Game.define("infinitefusion_common") do
  after("PokemonStorageScene", :pbUpdateSelectionRect, :optional => true) do |scene, _r, a|
    PokeAccess::IFStorageSelection.redrawn(scene, a[0], a[1])
  end
  [:pbHoldMulti, :pbPlaceMulti].each do |meth|
    around("PokemonStorageScreen", meth, :optional => true) do |screen, nxt, _a|
      PokeAccess::IFStorageSelection.handling(screen) { nxt.call }
    end
  end
  override("PokeAccess::Party", :slot_line) do |_mod, original, a|
    n = PokeAccess::IFStorageSelection.in_hand(PokeAccess.ivar(a[0], :@screen))
    n > 0 ? "#{original.call}, #{PokeAccess::I18n.t(:if_pc_hand, :n => n)}" : original.call
  end
  override("PokeAccess::Party", :slot_marks) do |_mod, original, a|
    original.call + PokeAccess::IFStorageSelection.marks(a[0], nil, a[1])
  end
  override("PokeAccess::Party", :party_slot_marks) do |_mod, original, a|
    original.call + PokeAccess::IFStorageSelection.marks(a[0], PokeAccess::IFStorageSelection::PARTY, a[1])
  end
end
