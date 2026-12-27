module PokeAccess
  module World
    # The map's terrain as the routes and the cues meet it: the engine's tag asked once per kind of tile (its layers'
    # tile ids) until the map or its tiles change (Epoch), each tag classed once. A bridge tile is kept per height, as
    # the engine reads it as the water below while the player is off the bridge; off the map there is no terrain.
    module Terrain
      # Standard Essentials terrain-tag numbers => stable kind (the same numbering in every era).
      KIND = { 1 => :ledge, 2 => :grass, 3 => :sand, 4 => :rock, 5 => :deep_water, 6 => :still_water,
               7 => :water, 8 => :waterfall, 9 => :waterfall_crest, 10 => :tall_grass,
               11 => :underwater_grass, 12 => :ice, 13 => :neutral, 14 => :soot_grass,
               15 => :bridge, 16 => :puddle }
      # GameData id or PBTerrain name => kind, tried first, as games may renumber the standard tags; the only way to
      # lava, snow, mud and cliffs, which have no standard number.
      IDS = { :Ledge => :ledge, :Grass => :grass, :Sand => :sand, :Rock => :rock,
              :DeepWater => :deep_water, :StillWater => :still_water, :Water => :water,
              :Waterfall => :waterfall, :WaterfallCrest => :waterfall_crest,
              :TallGrass => :tall_grass, :UnderwaterGrass => :underwater_grass, :Ice => :ice,
              :Neutral => :neutral, :SootGrass => :soot_grass, :Bridge => :bridge, :Puddle => :puddle,
              :Lava => :lava, :Snow => :snow, :Mud => :mud, :Cliff => :cliff }
      # Kind => the surface's localization key.
      LABEL = { :tall_grass => :surf_tallgrass, :grass => :surf_grass, :sand => :surf_sand,
                :rock => :surf_rock, :water => :surf_water, :still_water => :surf_water,
                :deep_water => :surf_deepwater, :waterfall => :surf_waterfall,
                :waterfall_crest => :surf_waterfall, :ice => :surf_ice, :bridge => :surf_bridge,
                :puddle => :surf_puddle, :soot_grass => :surf_sootgrass, :underwater_grass => :surf_seaweed,
                :lava => :surf_lava, :snow => :surf_snow, :mud => :surf_mud, :cliff => :surf_cliff,
                :current_up => :surf_water_current_up, :current_down => :surf_water_current_down,
                :current_left => :surf_water_current_left, :current_right => :surf_water_current_right }
      # Essentials 22's water currents: the way a tag pushes (its force_direction) => kind, and kind => direction code.
      CURRENT_KINDS = { :up => :current_up, :down => :current_down, :left => :current_left, :right => :current_right }
      CURRENT_DIRS = { :current_down => 2, :current_left => 4, :current_right => 6, :current_up => 8 }
      GRASS_KINDS = [:grass, :tall_grass, :soot_grass]
      FALLING_KINDS = [:waterfall, :waterfall_crest]
      LIQUID_KINDS = [:water, :still_water, :deep_water, :waterfall, :waterfall_crest, :lava]
      SURF_NUMBERS = [5, 6, 7, 8, 9]

      # The tag tests a class answers, as bits of its cell.
      SURF = 1
      LEDGE = 2
      ICE = 4
      DEEP = 8
      GRASS = 16
      FALLING = 32
      WILD = 64
      CURRENT = 128
      ROLLS = 256

      # A flag a game adds to its tags for wild encounters of its own, past Essentials' land and double ones and a cave's,
      # which covers its whole floor.
      OWN_WILD = /\A@(?!land_|double_|caves?_)(\w+)_wild_encounters\z/

      # Tile ids below this share their kind of tile's tag; a higher one, past any tileset's, is asked on its own.
      ID_SPAN = 8192
      # What RPG Maker XP itself keeps in a map file (see extra_fields?).
      MAP_FIELDS = %w[@tileset_id @width @height @autoplay_bgm @bgm @autoplay_bgs @bgs @encounter_list @encounter_step
                      @data @events].freeze

      @label_rules = []
      @surf_rules = []
      @wild_rules = []

      # Registers a game's own surface labels: the block gets (x, y) and answers a label key for its tiles, false for
      # tiles to name as no surface at all, nil for the rest; the first rule that answers wins over the standard label.
      def self.label_rule(&blk); @label_rules.push(blk); end

      # Registers a game's own surf test for the map it is on: the block gets a tag number and answers true where the
      # game lets the player surf on it now, asked again when the tiles change.
      def self.surf_rule(&blk); @surf_rules.push(blk); end

      # Registers a game's own land encounters for the map it is on: the block gets a tag number and answers true where a
      # step on it can start one, asked again when the tiles change.
      def self.wild_rule(&blk); @wild_rules.push(blk); end

      # Whether the map has any surfable tile, read row by row up to deadline: nil where that comes first, to go on from
      # there; kept until the map or its tiles change. A surf can only cross such tiles (Moves.surf_water?). Up on a bridge,
      # which hides the water below from the engine, any bridge tile counts.
      def self.water_on_map?(deadline = nil)
        Epoch.settle
        return @wet unless @wet.nil?
        d = $game_map.data
        w = $game_map.width
        h = $game_map.height
        up = Engine.bridge_height > 0
        y = @wet_row || 0
        while y < h
          x = 0
          while x < w
            return @wet = true if up ? (cell(x, y) & SURF) != 0 || bridge_at?(x, y) : wet_kind?(d, x, y)
            x += 1
          end
          y += 1
          next unless deadline && y < h && PokeAccess.clock > deadline
          @wet_row = y
          return nil
        end
        @wet = false
      rescue StandardError => e
        PokeAccess.swallowed(e)
        true
      end

      # Drops the tiles read and the classes of their tags, on a map or tiles change: a class may hold for one map alone
      # (its encounters, a game's rule), and Visits keeps the tables of the map left.
      def self.reset!
        @wet = nil
        @wet_row = nil
        @rows = {}
        @alike = {}
        @bridges = {}
        @water = {}
        @w = nil
        @h = nil
        @layers = nil
        @extra_fields = nil
        @bridge_tags = {}
        @classes = {}
        @values = [nil]
        @bits = [0]
        @numbers = [nil]
        @kinds = [nil]
        @flags = {}
        @named = nil
      end

      # True when the map's file holds more than RPG Maker XP's own fields, as an editor's extra layers: its three tile ids
      # may not tell what is on a tile then, and only the game's own terrain_tag knows how to read the rest.
      def self.extra_fields?
        return @extra_fields unless @extra_fields.nil?
        raw = PokeAccess.ivar($game_map, :@map)
        @extra_fields = raw && !(raw.instance_variables.map { |v| v.to_s } - MAP_FIELDS).empty? ? true : false
      end

      # How many tile layers the engine reads: all the map's data holds where the engine reads them all (Essentials 22,
      # which loads maps through Game_Map.load_map_data), else RMXP's three.
      def self.layers
        return @layers if @layers
        n = Game_Map.respond_to?(:load_map_data) ? ($game_map.data.zsize rescue nil) : nil
        @layers = n.is_a?(Integer) && n > 0 ? n : 3
      end

      # True when (x,y) is water with the player off any bridge: each kind of tile is asked once, as read_class shares it.
      def self.wet_kind?(d, x, y)
        memo = @alike[d[x, y, 0].to_i]
        b = d[x, y, 1].to_i
        c = d[x, y, 2].to_i
        i = memo && b < ID_SPAN && c < ID_SPAN ? memo[(c + b * ID_SPAN) * 4] : nil
        (@bits[i || index(x, y, false)] & SURF) != 0
      end

      # What was read of the map's tiles, with the classes it points to, for Visits to keep with the map left.
      def self.saved
        [@rows, @alike, @bridges, @water, @classes, @values, @bits, @numbers, @kinds, @flags, @named, @bridge_tags, @wet]
      end

      # Puts back what saved gave; the map's size is read afresh.
      def self.restore(s)
        @rows, @alike, @bridges, @water, @classes, @values, @bits, @numbers, @kinds, @flags, @named, @bridge_tags, @wet = s
        @wet_row = nil
        @extra_fields = nil
        @w = nil
        @h = nil
      end

      # The tag tests at (x,y) as cell bits (SURF, LEDGE, ICE, DEEP, GRASS, FALLING, WILD, CURRENT, ROLLS); count_bridge
      # reads a bridge tile as the bridge at any height.
      def self.cell(x, y, count_bridge = false)
        Epoch.settle
        @bits[index(x, y, count_bridge)]
      end

      # The stable kind at (x,y) (:water, :ledge...), or nil for none or a tag of the game's own.
      def self.kind(x, y, count_bridge = false)
        Epoch.settle
        @kinds[index(x, y, count_bridge)]
      end

      # The terrain tag's number at (x,y), or nil where the engine has no answer.
      def self.number(x, y, count_bridge = false)
        Epoch.settle
        @numbers[index(x, y, count_bridge)]
      end

      # True on a one-way ledge.
      def self.ledge?(x, y); (cell(x, y) & LEDGE) != 0; end
      # True on ice (a forced slide).
      def self.ice?(x, y); (cell(x, y) & ICE) != 0; end
      # True on surfable water.
      def self.surfable?(x, y, count_bridge = false); (cell(x, y, count_bridge) & SURF) != 0; end
      # True on deep water, the one dived into and surfaced through.
      def self.deep?(x, y); (cell(x, y) & DEEP) != 0; end
      # True on walkable grass (plain, tall or soot).
      def self.grass?(x, y); (cell(x, y) & GRASS) != 0; end
      # True where the game's own test puts land encounters (its grass, and what else it counts, as Desolation's sand).
      def self.wild?(x, y); (cell(x, y) & WILD) != 0; end
      # True on a tag of the game's own, no standard surface, whose steps start wild battles on this map.
      def self.rolls?(x, y); (cell(x, y) & ROLLS) != 0; end
      # True on a waterfall or its crest.
      def self.falling?(x, y); (cell(x, y) & FALLING) != 0; end
      # The direction code a water current at (x,y) pushes the player (Essentials 22), nil off one.
      def self.current(x, y); CURRENT_DIRS[kind(x, y)]; end

      # True when the tag at (x,y) carries a flag a plugin or a game adds to the modern tag object (a current, a
      # climbable rock, a rail, a slide); no gen-6 tag carries one.
      def self.flag?(x, y, name)
        Epoch.settle
        i = index(x, y, false)
        memo = (@flags[name] ||= {})
        v = memo[i]
        v.nil? ? (memo[i] = flag_of(@values[i], name)) : v
      end

      # The surface's localization key at (x,y), or nil: a game's rule first, else the standard label of the tag with
      # bridges counted, else, for a tag the standard names do not cover, water where it is surfed and ground with wild
      # Pokemon where it has them.
      def self.label(x, y)
        Epoch.settle
        @label_rules.each do |rule|
          v = (rule.call(x, y) rescue nil)
          return v || nil unless v.nil?
        end
        i = index(x, y, true)
        known = LABEL[@kinds[i]]
        return known if known
        return :surf_water if (@bits[i] & SURF) != 0
        (@bits[i] & ROLLS) != 0 ? :surf_wild : nil
      end

      # True on water for the sonar: any surface label naming water (still, deep, the fall), kept per tile.
      def self.water?(x, y)
        Epoch.settle
        return false if outside?(x, y)
        row = (@water[y] ||= [])
        v = row[x]
        return v unless v.nil?
        lbl = label(x, y)
        row[x] = !lbl.nil? && !lbl.to_s.index("water").nil?
      end

      # True on water or lava of any kind, or a tag the game lets the player surf on: the one ground a tile nobody can
      # stand on is said as (sludge, a lake out of reach); any other surface there is the tag of a wall (a cliff's face,
      # snow under a house).
      def self.liquid?(x, y)
        LIQUID_KINDS.include?(kind(x, y)) || (cell(x, y) & SURF) != 0
      end

      # The class index of (x,y), read on first sight (read_class); not kept while a tile animation runs there
      # (Epoch.animated?), whose frame is no tile of the map.
      def self.index(x, y, count_bridge)
        return 0 if outside?(x, y)
        row = (@rows[y] ||= [])
        v = (count_bridge ? 2 : 0) + (bridge_at?(x, y) && Engine.bridge_height > 0 ? 1 : 0)
        i = row[x * 4 + v]
        return i unless i.nil?
        i = read_class(x, y, count_bridge, v)
        Epoch.animated?(x, y) ? i : (row[x * 4 + v] = i)
      end

      # The class index of (x,y) in variant v (count_bridge and the bridge height, see index): the engine's tag for the
      # first tile with its three tile ids, shared by the rest; a map read past three layers, or holding more than they
      # tell (extra_fields?), asks every tile.
      def self.read_class(x, y, count_bridge, v)
        d = $game_map.data
        a = d[x, y, 0].to_i
        b = d[x, y, 1].to_i
        c = d[x, y, 2].to_i
        return class_of(Engine.terrain_tag(x, y, count_bridge)) if b >= ID_SPAN || c >= ID_SPAN || layers > 3 || extra_fields?
        memo = (@alike[a] ||= {})
        k = (c + b * ID_SPAN) * 4 + v
        i = memo[k]
        i.nil? ? (memo[k] = class_of(Engine.terrain_tag(x, y, count_bridge))) : i
      rescue StandardError => e
        PokeAccess.swallowed(e)
        class_of(Engine.terrain_tag(x, y, count_bridge))
      end

      # True when (x,y) lies off the map.
      def self.outside?(x, y)
        @w ||= ($game_map.width rescue 0).to_i
        @h ||= ($game_map.height rescue 0).to_i
        x < 0 || y < 0 || x >= @w || y >= @h
      end

      # True when a layer of (x,y) holds a tile the tileset tags as a bridge, kept per tile but while a tile animation
      # runs there; an unreadable map counts as one, so the bridge height is kept in play.
      def self.bridge_at?(x, y)
        return false if outside?(x, y)
        row = (@bridges[y] ||= [])
        v = row[x]
        return v unless v.nil?
        v = layered_bridge?(x, y)
        Epoch.animated?(x, y) ? v : (row[x] = v)
      end

      # Reads every layer of (x,y) for a bridge tile; an unreadable map counts as one.
      def self.layered_bridge?(x, y)
        data = $game_map.data
        tags = $game_map.instance_variable_get(:@terrain_tags)
        return true if data.nil? || tags.nil?
        (0...layers).any? do |i|
          id = data[x, y, i].to_i
          id > 0 && bridge_tag?(tags[id])
        end || (extra_fields? && bridge_tag?(Engine.terrain_tag(x, y, true)))
      rescue StandardError => e
        PokeAccess.swallowed(e)
        true
      end

      # True when a tileset's raw tag is a bridge: the engine's own TerrainTag data where it has it, else its kind; kept
      # per tag.
      def self.bridge_tag?(tag)
        return false if tag.nil? || tag == 0
        v = @bridge_tags[tag]
        return v unless v.nil?
        if defined?(GameData::TerrainTag)
          t = (GameData::TerrainTag.try_get(tag) rescue nil)
          return @bridge_tags[tag] = (t.bridge ? true : false) if t.respond_to?(:bridge)
        end
        @bridge_tags[tag] = kind_of(tag) == :bridge
      end

      # The cell bits of a raw tag value read elsewhere (another map's, through MapMeta).
      def self.tag_bits(t); @bits[class_of(t)]; end

      # The class index of a raw tag value, classed on first sight; 0 for no answer.
      def self.class_of(t)
        return 0 if t.nil?
        i = @classes[t]
        return i if i
        i = @values.length
        @values.push(t)
        @kinds.push(kind_of(t))
        @numbers.push(number_of(t))
        @bits.push(bits_of(t))
        @classes[t] = i
      end

      # The tag tests a raw value answers, as cell bits.
      def self.bits_of(t)
        k = kind_of(t)
        b = 0
        surf = ruled_by?(@surf_rules, t) || probe(t, :can_surf, :isSurfable?, :pbIsSurfableTag?) { |n| SURF_NUMBERS.include?(n) }
        b |= SURF if surf
        b |= LEDGE if probe(t, :ledge, :isLedge?) { |n| n == 1 }
        b |= ICE if probe(t, :ice, :isIce?) { |n| n == 12 }
        b |= DEEP if probe(t, :can_dive, :isDeepWater?) { |n| n == 5 }
        b |= GRASS if GRASS_KINDS.include?(k)
        b |= FALLING if FALLING_KINDS.include?(k)
        b |= CURRENT if CURRENT_DIRS.key?(k)
        own = ruled_by?(@wild_rules, t) || own_wild?(t)
        land = probe(t, :land_wild_encounters, :isGrass?, :pbIsGrassTag?) { |_n| false }
        b |= WILD if GRASS_KINDS.include?(k) || own || land
        b |= ROLLS if k.nil? && (own || (land && land_encounters?))
        b
      end

      # True when a tag carries a wild encounter flag of the game's own (OWN_WILD) and the map has encounters of a kind so
      # named (kind_names).
      def self.own_wild?(t)
        return false if t.is_a?(Integer)
        kinds = t.instance_variables.map { |v| v.to_s =~ OWN_WILD && PokeAccess.ivar(t, v) ? kind_names($1) : nil }.compact
        return false if kinds.empty? || $PokemonEncounters.nil?
        here = false
        GameData::EncounterType.each do |type|
          here ||= kinds.any? { |names| type.id.to_s =~ names } && $PokemonEncounters.has_encounter_type?(type.id)
        end
        here ? true : false
      rescue StandardError => e
        PokeAccess.swallowed(e)
        false
      end

      # The names games give the encounter types of a flag's kind: the kind's own ("HighBridge" for high_bridge), "Sandy" or
      # "SandEncounterStorm" for sand, each at any hour.
      def self.kind_names(kind)
        /\A#{kind.delete("_")}(?:y|Encounter\w*)?(?:Morning|Day|Afternoon|Evening|Night)?\z/i
      end

      # True when the map has the land encounters its grass rolls, by the name each engine asks it.
      def self.land_encounters?
        asked = [:has_land_encounters?, :isGrass?].find { |name| $PokemonEncounters.respond_to?(name) }
        asked && $PokemonEncounters.send(asked) ? true : false
      rescue StandardError => e
        PokeAccess.swallowed(e)
        false
      end

      # One tag test: the modern tag's flag, then the gen-6 PBTerrain helper, then the global one of copies older than
      # v15, then the block over the tag number.
      def self.probe(t, flag, pb_name, global_name = nil)
        return (t.send(flag) ? true : false) if t.respond_to?(flag)
        return (PBTerrain.send(pb_name, t) ? true : false) if defined?(PBTerrain) && PBTerrain.respond_to?(pb_name)
        return (Kernel.send(global_name, t) ? true : false) if global_name && Kernel.respond_to?(global_name, true)
        yield(number_of(t)) ? true : false
      rescue StandardError => e
        PokeAccess.swallowed(e)
        false
      end

      # True when one of a game's rules (surf_rule's or wild_rule's) accepts a raw tag value here.
      def self.ruled_by?(rules, t)
        n = number_of(t)
        rules.any? { |r| (r.call(n) rescue false) }
      end

      # True when a raw value answers a flag a plugin adds to the tag object.
      def self.flag_of(t, name)
        t.respond_to?(name) && t.send(name) ? true : false
      rescue StandardError => e
        PokeAccess.swallowed(e)
        false
      end

      # The number of a raw value: the modern tag's id_number, a gen-6 Integer as it is.
      def self.number_of(t)
        return nil if t.nil?
        return (t.id_number rescue nil) if t.respond_to?(:id_number)
        t.is_a?(Integer) ? t : nil
      end

      # The stable kind of a raw value: a water current by the way it pushes, the tag object's id when it maps, else its
      # number read through the game's PBTerrain names. The Integer guard is for 1.8.7, where Object#id exists and warns.
      def self.kind_of(t)
        return nil if t.nil?
        k = t.is_a?(Integer) ? nil : current_kind(t)
        return k if k
        if !t.is_a?(Integer) && t.respond_to?(:id)
          k = IDS[(t.id rescue nil)]
          return k if k
        end
        n = number_of(t)
        named = named_kinds
        named.key?(n) ? named[n] : KIND[n]
      end

      # The kind of a tag object that is a water current (Essentials 22's water_current), by the way it pushes; nil for
      # any other.
      def self.current_kind(t)
        return nil unless t.respond_to?(:water_current) && t.water_current
        CURRENT_KINDS[(t.force_direction rescue nil)]
      rescue StandardError => e
        PokeAccess.swallowed(e)
        nil
      end

      # number => kind by the game's PBTerrain constant names: a number given another name maps to nil (Insurgence's 4
      # is RockClimb), and a standard name wins over another on the same number; empty with no PBTerrain.
      def self.named_kinds
        return @named if @named
        pairs = defined?(PBTerrain) ? PBTerrain.constants.map { |c| [c, (PBTerrain.const_get(c) rescue nil)] } : []
        @named = kinds_of_names(pairs)
      rescue StandardError => e
        PokeAccess.swallowed(e)
        @named = {}
      end

      # number => kind for [constant name, value] pairs, in whatever order the engine lists them (see named_kinds): the
      # standard kind of the number first, then the first kind named.
      def self.kinds_of_names(pairs)
        out = {}
        pairs.each do |c, n|
          next unless n.is_a?(Integer)
          k = IDS[c.to_sym]
          next if out.key?(n) && (k.nil? || (!out[n].nil? && k != KIND[n]))
          out[n] = k
        end
        out
      end

      reset!
    end
  end
end

[:tiles, :reset].each { |epoch| PokeAccess::World::Epoch.on(epoch) { PokeAccess::World::Terrain.reset! } }
PokeAccess::World::Visits.keeper(lambda { PokeAccess::World::Terrain.saved },
                                 lambda { |s| PokeAccess::World::Terrain.restore(s) })
