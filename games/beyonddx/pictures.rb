module PokeAccess
  # Beyond DX's one picture with no words that tells something: Selska Colony's Team Rocket map (Map102, events 12 and
  # 13), the Town Map's galaxy with an R over each planet where Team Rocket is suspected. Said as the Town Map paints
  # those squares under its cursor, read from the game's own data as PokemonRegionMapScene reads it.
  module BeyondPictures
    # The squares mapRocket.png marks with an R, on the Town Map's grid of region 0, top to bottom.
    ROCKET_SQUARES = [[9, 3], [22, 3], [17, 6], [12, 7], [17, 10], [23, 11], [18, 16]]

    # What the Rocket map shows, or nil where no marked square has a name.
    def self.rocket_map
      names = ROCKET_SQUARES.map { |sq| place(sq[0], sq[1]) }.compact
      names.empty? ? nil : PokeAccess::I18n.t(:bdx_rocket_map, :list => names.join("; "))
    end

    # The square at x, y as the Town Map paints it under its cursor: its name (pbGetMapLocation) and its detail
    # (pbGetMapDetails, the city); nil where it has no point.
    def self.place(x, y)
      loc = town_points.find { |p| p[0] == x && p[1] == y }
      return nil unless loc
      name = pbGetMessageFromHash(MessageTypes::PlaceNames, loc[2]).to_s
      detail = loc[3] ? pbGetMessageFromHash(MessageTypes::PlaceDescriptions, loc[3]).to_s : ""
      detail.empty? ? name : "#{name}, #{detail}"
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Region 0's points from Data/townmap.dat, each [x, y, name, ...], loaded once as the region map loads them: inside
    # pbRgssOpen's block, which returns nil.
    def self.town_points
      return @town_points if @town_points
      data = nil
      pbRgssOpen("Data/townmap.dat", "rb") { |f| data = Marshal.load(f) }
      @town_points = (data[0][2] rescue nil) || []
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end
  end
end

PokeAccess::PictureCues.register do |name, _args|
  if name == "mapRocket"
    t = PokeAccess::BeyondPictures.rocket_map
    PokeAccess.speak(t, false) if t
  end
end
