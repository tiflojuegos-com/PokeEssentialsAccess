# What Realidea's pictures hold where the picture is all there is to see: the canvases of the Art Gallery (map 136), each
# an event with no graphic of its own beside the card that gives its title, and the drawing in the Museum's bin.
PokeAccess::Game.define("realidea") do
  picture_texts "Cuadro3" => :rea_pic_christmas, "Cuadro13" => :rea_pic_gafas, "Cuadro15" => :rea_pic_alba,
                "Cuadro17" => :rea_pic_haya, "Cuadro18" => :rea_pic_alba_mew, "Cuadro19" => :rea_pic_deino,
                "Cuadro20" => :rea_pic_meadew, "Cuadro21" => :rea_pic_abi, "Cuadro22" => :rea_pic_roserade,
                "Cuadro23" => :rea_pic_gulliby, "Cuadro25" => :rea_pic_fatima, "Cuadro26" => :rea_pic_dante,
                "dibujorandom" => :rea_pic_drawing
  name_event(:rea_painting, :map => 136, :event => [1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 28, 29, 31, 33, 35,
                                                         37, 39, 41, 43, 45, 47])
end
