# Infinite Fusion's alternative sprites page (Pokedex page 3), walked by left and right outside drawPage: which
# sprite, of how many from medium, its artist at full, whether it is in use and, while the chooser picks which ones the
# wild Pokemon may take, whether its species' blacklist keeps it out.
module PokeAccess
  module IFSpritesPage
    # The line for the sprite in the middle, from the page's own state and the artist it painted.
    def self.text(scene, rows)
      list = PokeAccess.ivar(scene, :@available)
      i = PokeAccess.ivar(scene, :@selected_index)
      return nil unless list.is_a?(Array) && i.is_a?(Integer) && !list.empty?
      whole = PokeAccess::I18n.t(:if_sprite_pos, :n => i + 1, :m => list.length)
      head = PokeAccess::Verbosity.keep?(:positions, :medium) ? whole : PokeAccess::I18n.t(:if_sprite_n, :n => i + 1)
      artist = (rows || []).map { |r| PokeAccess.clean(r.to_s) }.reject { |r| r.empty? }.join(", ")
      main = (scene.is_main_sprite rescue false) ? PokeAccess::I18n.t(:if_sprite_main) : nil
      marked = blacklisting?(scene) && PokeAccess.ivar(scene, :@selecting_sprites)
      out = marked ? PokeAccess::I18n.t(state_key(scene, list[i])) : nil
      PokeAccess::Info.set_info(:text, PokeAccess::Verbosity.full_line([whole, artist, main, out]))
      PokeAccess::Verbosity.line(:dex_page, [[head, :brief], [artist, :full], [main, :brief], [out, :brief]])
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether the chooser is, or would open, on the blacklist, where alone the icons of what is in or out are drawn.
    def self.blacklisting?(scene)
      PokeAccess.ivar(scene, :@selecting_blacklist) && ($PokemonSystem.random_sprites rescue false) ? true : false
    end

    # The key of the icon a sprite shows while the chooser is on the blacklist.
    def self.state_key(scene, sprite)
      blocked?(scene, sprite) ? :if_sprite_excluded : :if_sprite_allowed
    end

    # Whether a sprite is on its species' blacklist ($PokemonSystem.sprites_blacklist: alt letters by the species
    # getSpecies gives, as the page keeps it); false with none kept.
    def self.blocked?(scene, sprite)
      bl = ($PokemonSystem.sprites_blacklist rescue nil)
      return false unless bl.is_a?(Hash)
      letters = bl[(getSpecies(PokeAccess.ivar(scene, :@species)).species rescue nil)]
      letters.is_a?(Array) && letters.include?((sprite.alt_letter rescue nil))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # Says the selected sprite's state after a toggle on the blacklist, which only its icon shows.
    def self.toggled(scene)
      list = PokeAccess.ivar(scene, :@available)
      i = PokeAccess.ivar(scene, :@selected_index)
      return unless list.is_a?(Array) && i.is_a?(Integer) && list[i]
      PokeAccess.speak(PokeAccess::I18n.t(state_key(scene, list[i])), true)
    end

    # Whether drawing a page arrives at it (from another page or species); a redraw in place is no arrival.
    def self.arrive(scene, page)
      now = [page, PokeAccess.ivar(scene, :@species)]
      was = PokeAccess.ivar(scene, :@access_if_drawn)
      scene.instance_variable_set(:@access_if_drawn, now)
      was != now
    end

    # Runs the sprite chooser (pbChooseAlt, the confirm key on the page, or up and down on an entry opened from the
    # summary), said on the way in, since left and right now change the sprite, not the page, down's with the state of
    # the sprite it opens on; and on the way out, unless the pick closed the whole entry. With a single sprite the game
    # only buzzes.
    def self.choosing(scene)
      list = PokeAccess.ivar(scene, :@available)
      return yield if list.is_a?(Array) && list.length <= 1
      say_mode(scene, true)
      begin
        yield
      ensure
        PokeAccess::Cursor.reset(scene, :if_blacklist)
        PokeAccess.speak(PokeAccess::I18n.t(:if_sprite_chosen), false) unless PokeAccess.ivar(scene, :@endscene)
      end
    end

    # Says what the chooser does: change the sprite in use, or pick which ones the wild Pokemon may take.
    def self.say_mode(scene, interrupt)
      on = blacklisting?(scene)
      PokeAccess::Cursor.store(scene, :if_blacklist, on)
      PokeAccess.speak(PokeAccess::I18n.t(on ? :if_sprite_blacklist : :if_sprite_choosing), interrupt)
      list = PokeAccess.ivar(scene, :@available)
      sprite = list.is_a?(Array) ? list[PokeAccess.ivar(scene, :@selected_index).to_i] : nil
      PokeAccess.speak(PokeAccess::I18n.t(state_key(scene, sprite)), false) if on && sprite
    end

    # Says the chooser's mode again as up leaves the blacklist inside its loop.
    def self.poll_mode(scene)
      return if PokeAccess::Cursor.pending?(scene, :if_blacklist)
      say_mode(scene, true) if PokeAccess::Cursor.current(scene, :if_blacklist) != blacklisting?(scene)
    end

    # Captures a paint of the middle sprite, in place of the shared entry reader's capture, and says it if the sprite,
    # its artist or its use changed: the blacklist's state gone as the chooser closes is no news.
    def self.capture(scene)
      PokeAccess::PaintCapture.arm(:if_sprites)
      begin
        yield
      ensure
        rows = PokeAccess::PaintCapture.take(:if_sprites)
        t = text(scene, rows)
        key = [PokeAccess.ivar(scene, :@selected_index), rows, (scene.is_main_sprite rescue false)]
        PokeAccess.speak(t, true) if t && PokeAccess::Cursor.changed?(scene, :if_sprite, key)
      end
    end
  end
end

PokeAccess::Game.define("infinitefusion_common") do
  # Page 3 is this page, not the vanilla forms page: the shared entry reader leaves it to the hooks below.
  override("PokeAccess::PokedexInfoV21", :page_id) do |_mod, original, args|
    args[1] == 3 ? :page_other : original.call
  end
  # drawPage: arriving on page 3 (or a new species on it) is read afresh, resetting the shared reader's page slot;
  # arriving at another page drops the sprite the info key held.
  around("PokemonPokedexInfo_Scene", :drawPage, :optional => true) do |scene, nxt, args|
    arrived = PokeAccess::IFSpritesPage.arrive(scene, args[0].to_i)
    PokeAccess::Info.clear_text if arrived && args[0].to_i != 3
    next nxt.call unless args[0].to_i == 3
    if arrived
      PokeAccess::Cursor.reset(scene, :if_sprite)
      PokeAccess::Cursor.reset(scene, :pdx_page)
    end
    PokeAccess::IFSpritesPage.capture(scene) { nxt.call }
  end
  # Left and right on the page, outside drawPage.
  around("PokemonPokedexInfo_Scene", :update_displayed, :optional => true) do |scene, nxt, _a|
    PokeAccess::IFSpritesPage.capture(scene) { nxt.call }
  end
  # The sprite chooser's own loop, its left and right read by update_displayed above and its change of mode by pbUpdate.
  around("PokemonPokedexInfo_Scene", :pbChooseAlt, :optional => true) do |scene, nxt, _a|
    PokeAccess::IFSpritesPage.choosing(scene) { nxt.call }
  end
  after("PokemonPokedexInfo_Scene", :pbUpdate, :optional => true, :hook_container => true) do |scene, _r, _a|
    PokeAccess::IFSpritesPage.poll_mode(scene)
  end
  # The blacklist toggle, run unguarded as the refusal it may show is a message.
  after("PokemonPokedexInfo_Scene", :toggle_sprite_blacklist, :optional => true, :hook_container => true) do |s, _r, _a|
    PokeAccess::IFSpritesPage.toggled(s)
  end
end
