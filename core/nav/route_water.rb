module PokeAccess
  # Pathfinder, across water: for a target out of walking reach, a search with surfing allowed (Routes::Launch) finds
  # where its way leaves the ground the player walks to for water (Routes::Regions on foot; while they are still being
  # walked, the water's edge), the shore to walk to and push off from. Afloat, that ground is the water and what it
  # comes ashore on, so a way that lands and pushes off again is planned a crossing at a time, each from where the last
  # one ends.
  module Pathfinder
    # The tiles a surf ends on near (tx,ty): the tile itself and the four beside it.
    SURF_AROUND = [[0, 0], [0, -1], [0, 1], [-1, 0], [1, 0]]
    # How many launches are kept.
    LAUNCHES = 16
    # How long, in seconds, a plan may spend telling whether the map has water; the map frames go on from where it stops.
    WATER_READ = 0.025

    @launches = []
    @surf_company = nil

    # The first launch on the way to (tx,ty) as [shore x, shore y, facing], afloat the first past coming ashore, or nil
    # when surfing gets nowhere near it or the party may not surf here (surf_allowed?). One its search finished is kept
    # while what it depends on stands (launch_key): a walker's step leaves it. Include a required waterfall climb before
    # a later push-off when asked for field actions and the player is afloat.
    def self.surf_plan(tx, ty, include_field = false)
      return nil unless surf_allowed?
      return nil if World::Terrain.water_on_map?(PokeAccess.clock + WATER_READ) == false
      tiles = SURF_AROUND.map { |dx, dy| [tx + dx, ty + dy] }
      return nil if Routes::Regions.water.status(tiles, Routes.pkey(tx, ty))[0] == :no
      foot = Routes::Regions.foot
      key = launch_key(tx, ty, foot) + [include_field]
      hit = @launches.assoc(key)
      return hit[1] && hit[1].dup if hit
      searching do |op|
        cuts = op.cuts
        l = launch(Routes::Goal.new(tiles, tx, ty), foot, include_field)
        keep_launch(key, l) if op.cuts == cuts
        l
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether the player may push off onto water from (x,y), the free camera's or its trail's tile: the party may surf
    # here (surf_allowed?) and they are not afloat, unless (x,y) is ground a way afloat has come ashore on
    # (World::Probe.dry?).
    def self.may_surf?(x = nil, y = nil)
      return false if ($PokemonGlobal.surfing rescue false) && (x.nil? || !World::Probe.dry?(x, y))
      surf_allowed?
    end

    # Whether the party may surf on this map: not known unable to, and not on a map ridden by bicycle alone.
    def self.surf_allowed?
      return false if PokeAccess::FieldMoves.can?(:SURF) == false
      !PokeAccess::MapMeta.always_bicycle?(($game_map.map_id rescue 0))
    end

    # The launch toward goal, searched with the walkers the regions lend through lent too
    # (Routes::Regions.lendable_walkers), so that where they stand is no part of it, from the ground walked to
    # (walked_ground?).
    def self.launch(goal, foot, include_field = false)
      cost = Routes::CostModel.new((PokeAccess::Config.route_style rescue :shortest))
      afloat = ($PokemonGlobal.surfing rescue false)
      PokeAccess::World::Probe.lend_through(Routes::Regions.lendable_walkers) do
        Routes::Launch.toward(goal, cost, include_field && afloat) { |x, y| walked_ground?(x, y, foot) }
      end
    end

    # Whether (x,y) is walked to before any push-off: when the regions on foot (afloat, the water and the ground it
    # comes ashore on), walked whole, reach it, else when it is no water; afloat, only dry ground (World::Probe.dry?),
    # so water a surfer moves on to by other means, as up a waterfall, is never a push-off.
    def self.walked_ground?(x, y, foot = Routes::Regions.foot)
      return false if ($PokemonGlobal.surfing rescue false) && !World::Probe.dry?(x, y)
      foot.done? ? foot.known([[x, y]])[0] == :yes : !Routes::Moves.surf_water?(x, y)
    end

    # What a launch toward (tx,ty) depends on: the target, the player's tile and bridge level, the map, the vehicle
    # and the event pages (event_epoch), any change of the events but a walker's the regions lend through
    # (water_event_change), the route style, and whether the regions on foot it reads (foot) are walked whole.
    def self.launch_key(tx, ty, foot)
      [tx, ty, $game_player.x, $game_player.y, bridge_level, event_epoch, @water_events.to_i,
       (PokeAccess::Config.route_style rescue nil), foot.done?]
    end

    # Counts a change of the events (World::Events.on_change) unless it is a walker the regions lend through coming,
    # going or taking a step (Routes::Regions.lent?), which a launch lends through too.
    def self.water_event_change(tiles, r, how)
      return if how != :change && PokeAccess::World::Events.mover?(r) && Routes::Regions.lent?(r, tiles)
      @water_events = @water_events.to_i + 1
    end

    # Keeps a launch, the oldest dropped past LAUNCHES.
    def self.keep_launch(key, l)
      @launches.push([key, l])
      @launches.shift while @launches.length > LAUNCHES
    end

    # Drops the kept launches (new tiles, a reset).
    def self.forget_launches; @launches = []; end

    # True unless the game keeps the player from surfing while someone walks along with them, as its pbSurf does: while
    # a dependent event follows (pbHasDependentEvents?, up to Essentials 19), but where its profile says otherwise
    # (surf_company), else by can_ride_vehicle_with_follower? (from v20); true in a game with neither.
    def self.surf_with_company?
      kind, lets = @surf_company
      return true if kind == :anyone
      pl = $game_player
      if pl.respond_to?(:pbHasDependentEvents?)
        return true unless pl.pbHasDependentEvents?
        return lets && lets.call ? true : false
      end
      return true unless pl.respond_to?(:can_ride_vehicle_with_follower?)
      pl.can_ride_vehicle_with_follower? ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      true
    end

    # Declares the check the game's own pbSurf makes for surfing with someone along where it is not its version's:
    # :anyone, none; :dependents, the version's own, unless the block, when given, answers true.
    def self.surf_company(kind, &lets)
      @surf_company = [Declared.word("surf_company", kind, [:anyone, :dependents]), lets]
    end
  end
end

PokeAccess::World::Events.on_change { |tiles, r, how| PokeAccess::Pathfinder.water_event_change(tiles, r, how) }
PokeAccess::World::Epoch.on(:tiles) { PokeAccess::Pathfinder.forget_launches }
PokeAccess::World::Epoch.on(:reset) { PokeAccess::Pathfinder.forget_launches }
