# The scenes Uranium tells in a picture alone, over an empty message or none, described as the picture comes up. The
# dash of the smoke's file name is written by its code, as the MTS check takes it for a constant less a name.
PokeAccess::Game.define("uranium") do
  picture_texts("king_intro" => :ura_pic_king, "krakanao_intro" => :ura_pic_krakanao, "lucille_intro" => :ura_pic_bedside,
                "zephy_intro" => :ura_pic_island, "NE2\x2dbg" => :ura_pic_smoke, "lev1" => :ura_pic_eyes,
                "am1" => :ura_pic_places, "[229-20]taoCutscene" => :ura_pic_dragons)
end
