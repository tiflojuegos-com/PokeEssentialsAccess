# The Tesseract zones: floor sensors with no graphic turn switch 172 on where the HM Tesseract or the Time Caller works,
# and off around them; used there, the map's own event moves the player to another time. Nothing on the screen tells one,
# so only the assist does. ZONE_MAPS holds the maps with such sensors, not those that turn it on at a door out.
module PokeAccess
  module ZOTesseract
    ZONE = 172
    ZONE_MAPS = [97, 119, 132, 173, 246, 257, 299, 302, 404, 406, 459, 480, 482, 484, 485, 647, 764]
  end
end

PokeAccess::Game.define("zetaomicron") do
  ts = PokeAccess::ZOTesseract
  mechanic(:state, ts::ZONE_MAPS, :part => :tesseract) do
    auto
    watch :switch => ts::ZONE, :say => :zo_tesseract_zone, :assist => true
  end
end
