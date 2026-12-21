# The Tesseract zones: floor sensors with no graphic turn switch 172 on where the HM Tesseract or the Time Caller works,
# and off around them; used there, the map's own event moves the player to another time. ZONE_MAPS holds the maps whose
# zones are such touch sensors.
module PokeAccess
  module ZOTesseract
    ZONE = 172
    ZONE_MAPS = [97, 119, 132, 134, 173, 246, 257, 299, 302, 404, 406, 419, 420, 421, 422, 423, 424, 455, 459, 470,
                 480, 482, 484, 485, 647, 764]
  end
end

PokeAccess::Game.define("zetaomicron") do
  ts = PokeAccess::ZOTesseract
  mechanic(:state, ts::ZONE_MAPS, :part => :tesseract) do
    auto
    watch :switch => ts::ZONE, :say => :zo_tesseract_zone
  end
end
