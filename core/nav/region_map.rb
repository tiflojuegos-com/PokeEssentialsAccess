module PokeAccess
  # Region map / fast travel: pbGetMapLocation(x,y) gives the place name under the cursor, announced on
  # change; pbGetMapDetails(x,y) gives the detail the bar paints beside it (a point of interest), said after the
  # place where descriptions are said and kept for the info key.
  module RegionMap
    # Where inside a square extra_here? looks for paint, in eighths of it: a thin road crosses it off its centre.
    EXTRA_SPOTS = [1, 3, 5, 7]

    # Says the square under the cursor when it or its fly mark changes (a move interrupts, the same square queues),
    # keeps its description for the info key and marks the bottom bar's dedup slot with the name (speak_marked).
    def self.announce(scene, name, x, y)
      return if building?
      first = PokeAccess.ivar(scene, :@access_first_sq).nil?
      scene.instance_variable_set(:@access_first_sq, [x, y]) if first
      scene.instance_variable_set(:@access_player_sq, [x, y]) if first && PokeAccess.ivar(scene, :@access_you_later)
      was = PokeAccess::Cursor.current(scene, :region_map)
      back = PokeAccess::Cursor.again?(scene, :region_map)
      key = [x, y, fly_here?(scene, x, y)]
      t = PokeAccess::Cursor.on_change(scene, :region_map, key) { remember_details(scene, x, y, name) }
      return if t.nil?
      speak_marked(t, !first && !back && !(was.is_a?(Array) && was[0, 2] == [x, y]), name)
      PokeAccess::Cursor.said(scene, :region_map)
    end

    # The square's line: its place, or its coordinates where it has none (a move over blank sea is still heard), the
    # detail beside it where descriptions are said, and the marks drawn on it.
    def self.square_text(scene, name, x, y, detail = details(scene, x, y))
      place = PokeAccess.clean(name.to_s)
      parts = [place.empty? ? PokeAccess::I18n.t(:brm_square, :x => x, :y => y) : place]
      parts.push(detail) if PokeAccess::Verbosity.descriptions?
      parts.compact!
      parts.push(PokeAccess::I18n.t(:brm_fly)) if fly_here?(scene, x, y)
      parts.push(PokeAccess::I18n.t(:rmap_you)) if player_square?(scene, x, y)
      parts.concat(square_marks(scene, x, y))
      parts.join(", ")
    end

    # What a map draws on a square beyond its place, the fly icon and the player's head, as words: an area the game has
    # revealed and the roaming Pokemon there; a profile or plugin whose map draws more adds to it.
    def self.square_marks(scene, x, y)
      marks = extra_here?(scene, x, y) ? [PokeAccess::I18n.t(:rmap_extra)] : []
      marks.concat(roamers(scene).select { |_name, sx, sy| sx == x && sy == y }.map { |name, _sx, _sy| name })
    end

    # The roaming Pokemon a map draws an icon for, as [name, square x, square y]. A stock map draws none; the profile or
    # plugin of one that does overrides this.
    def self.roamers(_scene)
      []
    end

    # The square of an icon that FL's Roaming Icon draws, as Essentials BES's copy of it does: its corner stands half a
    # square before its square's start on the screen, the map centred there, whatever the icon's size.
    def self.roaming_square(scene, icon)
      w, h = square_size(scene)
      map = PokeAccess.sprite(scene, "map").bitmap
      [(icon.x + w / 2 - (Graphics.width - map.width) / 2) / w, (icon.y + h / 2 - (Graphics.height - map.height) / 2) / h]
    end

    # Says, queued, each roaming Pokemon the map draws with its place, as they are in sight from the start.
    def self.say_roamers(scene)
      list = roamers(scene).map { |name, x, y| PokeAccess::I18n.t(:rmap_roamer, :name => name, :place => place(scene, x, y)) }
      PokeAccess.speak(PokeAccess::I18n.t(:rmap_roamers, :list => list.join(", ")), false) unless list.empty?
    end

    # A square's place as the map names it, or its coordinates; asked with the squares unsaid, as asking is what makes
    # announce say one.
    def self.place(scene, x, y)
      name = nil
      building { name = scene.pbGetMapLocation(x, y) }
      name = PokeAccess.clean(name.to_s)
      name.empty? ? PokeAccess::I18n.t(:brm_square, :x => x, :y => y) : name
    end

    # Whether an extra picture of the map covers part of the square: the game's map extras (a hidden island a switch
    # reveals), all drawn on the BitmapSprite named "map2", in step with the map's squares. A sprite of another kind with
    # that name is no such canvas (Armonia's holds a whole second map).
    def self.extra_here?(scene, x, y)
      sprite = PokeAccess.sprite(scene, "map2")
      return false unless sprite && sprite.is_a?(::BitmapSprite)
      w, h = square_size(scene)
      painted_in?(sprite.bitmap, x * w, y * h, w, h)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # Whether a picture covers part of a w by h square whose top left is at (left, top) on bitmap, sampled at the
    # EXTRA_SPOTS of it.
    def self.painted_in?(bitmap, left, top, w, h)
      EXTRA_SPOTS.any? do |a|
        EXTRA_SPOTS.any? { |b| bitmap.get_pixel(left + a * w / 8, top + b * h / 8).alpha > 0 }
      end
    end

    # A map square's size in pixels, under either era's constants.
    def self.square_size(scene)
      k = scene.class
      [(k::SQUARE_WIDTH rescue (k::SQUAREWIDTH rescue 16)), (k::SQUARE_HEIGHT rescue (k::SQUAREHEIGHT rescue 16))]
    end

    # Whether the square is the one the map opened on, where the player's head is drawn; a map screen whose squares
    # repeat across several maps overrides it in its profile.
    def self.player_square?(scene, x, y)
      PokeAccess.ivar(scene, :@access_player_sq) == [x, y]
    end

    # Whether the screen draws the fly icon on this square: in fly mode, on a square whose healing spot was visited.
    def self.fly_here?(scene, x, y)
      pt = PokeAccess.sprite(scene, "point0")
      return false unless pt && (pt.visible rescue true)
      spot = PokeAccess::TownMap.healing_spot(scene, [x, y])
      spot ? PokeAccess::TownMap.visited?(spot) : false
    end

    # Once the map is up: says the player is on the opening square (say_you), then, while key hints are said, the help
    # the screen painted for its fly mode as it opened, where it offers one (fly_mode), then the roaming Pokemon drawn.
    def self.opened(scene)
      say_you(scene)
      help = PokeAccess.ivar(scene, :@access_fly_help)
      scene.instance_variable_set(:@access_fly_help, nil)
      PokeAccess.speak(help, false) if help && PokeAccess::Verbosity.hints?
      say_roamers(scene)
    end

    # With the player's head drawn, marks the opening square as the player's and says so, led by its fly mark if that
    # was drawn after the square was read; before any square is read, leaves it to the first square's line.
    def self.say_you(scene)
      return unless head_drawn?(scene)
      sq = PokeAccess.ivar(scene, :@access_first_sq)
      return scene.instance_variable_set(:@access_you_later, true) unless sq
      scene.instance_variable_set(:@access_player_sq, sq)
      parts = [PokeAccess::I18n.t(:rmap_you)]
      late = PokeAccess::Cursor.current(scene, :region_map) == [sq[0], sq[1], false] && fly_here?(scene, sq[0], sq[1])
      PokeAccess::Cursor.changed?(scene, :region_map, [sq[0], sq[1], true]) if late
      current = PokeAccess::Cursor.current(scene, :region_map)
      if current.is_a?(Array) && current[0, 2] == sq
        remember_details(scene, sq[0], sq[1], PokeAccess.ivar(scene, :@access_square_name))
      end
      parts.unshift(PokeAccess::I18n.t(:brm_fly)) if late
      PokeAccess.speak(parts.join(", "), false)
    end

    # Whether the map draws the player's head; a plugin that keeps its map's sprites elsewhere overrides it.
    def self.head_drawn?(scene)
      PokeAccess.sprite(scene, "player") ? true : false
    end

    # On a repaint that changes the fly mode, the first line of the help painted: said, cutting in, on a switch; kept
    # for opened as the map opens, except on a wall map, whose action button switches nothing.
    def self.fly_mode(scene, painted)
      mode = PokeAccess.ivar(scene, :@mode)
      was = PokeAccess.ivar(scene, :@access_fly_mode)
      scene.instance_variable_set(:@access_fly_mode, mode)
      return if was == mode
      help = Array(painted).map { |r| PokeAccess.clean(r.to_s) }.reject { |r| r.empty? }[0]
      return unless help
      return PokeAccess.speak(help, true) unless was.nil?
      scene.instance_variable_set(:@access_fly_help, help) unless PokeAccess.ivar(scene, :@wallmap)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Runs a map screen's build with its squares and bottom bar unsaid, for a screen that asks for a square's place
    # before it settles (Armonia's second map).
    def self.building
      @building = true
      yield
    ensure
      @building = false
    end

    def self.building?; @building ? true : false; end

    # Speaks a place line and marks the bottom bar's dedup slot with the name that bar will paint (through _INTL).
    # param place the bare place name the bar paints, when the line says more
    def self.speak_marked(raw, interrupt = true, place = nil)
      t = PokeAccess.clean(raw.to_s)
      return if t.empty?
      PokeAccess.speak(t, interrupt)
      bare = place.nil? ? raw : place
      mark = PokeAccess.clean((_INTL(bare) rescue bare).to_s)
      PokeAccess::Cursor.changed?(nil, :regionmap, mark.empty? ? t : mark)
    end

    # The detail the bar paints for a square, cleaned, or nil where it paints none.
    def self.details(scene, x, y)
      d = (scene.pbGetMapDetails(x, y) rescue nil)
      d = PokeAccess.clean(d.to_s) if d
      (d.nil? || d.empty?) ? nil : d
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # T reads the detail alone. Ctrl+T reads the whole square, including its marks and a detail hidden by verbosity.
    def self.remember_details(scene, x, y, name = nil)
      name = place(scene, x, y) if name.nil? && scene.respond_to?(:pbGetMapLocation)
      scene.instance_variable_set(:@access_square_name, name)
      detail = details(scene, x, y)
      line = square_text(scene, name, x, y, detail)
      row = line
      if detail && !PokeAccess::Verbosity.descriptions?
        row = PokeAccess::Verbosity.whole { square_text(scene, name, x, y, detail) }
      end
      PokeAccess::Info.set_info(:text, detail, row)
      line
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Resets the cursor dedup and the square marks and drops the stored description, as the map opens and closes.
    def self.forget(scene)
      PokeAccess::Cursor.reset(scene, :region_map)
      scene.instance_variable_set(:@access_first_sq, nil)
      scene.instance_variable_set(:@access_square_name, nil)
      scene.instance_variable_set(:@access_player_sq, nil)
      scene.instance_variable_set(:@access_you_later, nil)
      scene.instance_variable_set(:@access_fly_mode, nil)
      scene.instance_variable_set(:@access_fly_help, nil)
      PokeAccess::Info.clear_text
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

# The region map under both class names (PokemonRegionMapScene, and PokemonRegionMap_Scene of Arcky's plugin and
# some fangames); v22's UI::TownMapVisuals is read by nav/v22/town_map_v22, which says the same line from its data.
PokeAccess::Engine.scene_classes("PokemonRegionMapScene", "PokemonRegionMap_Scene").each do |cn|
  PokeAccess::Hooks.after_hook(cn, :pbGetMapLocation) do |s, ret, args|
    PokeAccess::RegionMap.announce(s, ret, args[0], args[1])
  end
  # Opening and closing tell TownMap the screen is up (J/K/L/I jump between flyable places). The after hook on
  # pbStartScene is a container: the readers inside its build and its fade are to speak, which a guarded one would mute.
  PokeAccess::Hooks.before_hook(cn, :pbStartScene) do |s, _a|
    PokeAccess::RegionMap.forget(s)
    PokeAccess::TownMap.opened(s)
  end
  PokeAccess::Hooks.after_hook(cn, :pbStartScene, :hook_container => true) do |s, _r, _a|
    PokeAccess::RegionMap.opened(s)
  end
  PokeAccess::Hooks.after_hook(cn, :pbEndScene) do |s, _r, _a|
    PokeAccess::RegionMap.forget(s)
    PokeAccess::TownMap.closed(s)
  end
  # The v21 town map's fly mode, switched with the action button: the help it paints is said as it opens and on a
  # switch.
  PokeAccess::Hooks.around_hook(cn, :refresh_fly_screen, :optional => true) do |s, nxt, _a|
    PokeAccess::PaintCapture.arm(:fly_mode)
    begin
      nxt.call
    ensure
      PokeAccess::RegionMap.fly_mode(s, PokeAccess::PaintCapture.take(:fly_mode, :positions))
    end
  end
end
