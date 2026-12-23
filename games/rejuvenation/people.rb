# The people of Rejuvenation's numbered sheets who have no name of their own: the trainer class their sheet fights as, or
# what it draws where it fights nobody. A sheet is told by its whole file name, copy mark and all: "trchar021 (2)" is not
# the one "trchar021" draws.
module PokeAccess
  module RejuvPeople
    # The trainer class the wearers of a sheet fight as, or whose clothes it draws.
    CLASSES = {
      "trchar002 (2)" => :GUITARIST, "trchar005" => :COOLGUY, "trchar006" => :LADY, "trchar006_1" => :LADY,
      "trchar006 (2)" => :FISHERMAN, "trchar007" => :BEAUTY, "trchar009" => :ROCKER, "trchar010" => :BUGCATCHER,
      "trchar011" => :TECH, "trchar013" => :CUEBALL, "trchar013_1" => :CUEBALL, "trchar013_2" => :CUEBALL,
      "trchar015" => :FISHERMAN, "trchar018" => :HIKER, "trchar026" => :HIKER, "trchar020" => :AROMALADY,
      "trchar021" => :LASS, "trchar027" => :SAILOR, "trchar031" => :BLACKBELT, "trchar031_1" => :BLACKBELT,
      "trchar032" => :CRUSHGIRL, "trchar032b" => :CRUSHGIRL, "trchar033" => :CAMPER, "trchar034" => :PICNICKER,
      "trchar035" => :COOLTRAINER_M, "trchar036" => :COOLTRAINER_F, "trchar037" => :YOUNGSTER,
      "trchar039" => :POKEMONRANGER_M, "trchar039_1" => :POKEMONRANGER_M, "trchar040" => :POKEMONRANGER_F,
      "trchar040_1" => :POKEMONRANGER_F, "trchar041" => :TOURIST, "trchar041_1" => :TOURIST, "trchar044" => :OPT,
      "trchar055_2" => :KIMONOGIRL, "trchar056" => :XENGRUNT_M, "trchar056_3" => :XENANALYST_M,
      "trchar056_3_2" => :XENANALYST_M, "trchar057" => :XENGRUNT_F, "trchar057_1" => :XENGRUNT_F,
      "trchar057_3" => :XENANALYST_F, "trchar057_3_2" => :XENANALYST_F, "trchar057_5" => :XENMAGE_F,
      "trchar057_5_2" => :XENMAGE_F, "trchar057_6" => :XENMAGE_M, "trchar057_6_2" => :XENMAGE_M,
      "trchar057_8" => :XENGRUNT_M, "trchar057_9" => :XENGRUNT_F, "trchar058" => :XENGRUNT_M,
      "trchar058_2" => :XENGRUNT_F, "trchar076" => :CHARMER, "trchar089" => :POKEBREEDER_M,
      "trchar089_2" => :POKEBREEDER_F, "trchar097" => :SECURITYBOT, "trchar120" => :RECO_F, "trchar121" => :RECO_M,
      "trchar127" => :DESERTDWELLER_FW, "trchar128" => :DESERTDWELLER_FB, "trchar128_1" => :DESERTDWELLER_FB,
      "trchar129" => :DESERTDWELLER_MW, "trchar130" => :DESERTDWELLER_MB, "trchar146" => :AXISSTUDENT_FB,
      "trchar146_1" => :AXISSTUDENT_FW, "trchar147" => :AXISSTUDENT_MB, "trchar147_1" => :AXISSTUDENT_MW,
      "trchar147_6" => :AXISSTUDENT_MB, "trchar235" => :SCIENTIST, "trchar239_10" => :DEFENSEMECH,
      "trchar241" => :BLADESTAR_F, "trchar241_1" => :BLADESTAR_F, "trchar242" => :BLADESTAR_M,
      "trchar242_1" => :BLADESTAR_M, "trchar242_2" => :BLADESTAR_M, "trchar242_3" => :BLADESTAR_M,
      "trchar243" => :CHANELLER, "trchar244" => :FAIRYGIRL, "trchar248" => :WORKERF, "trchar249" => :WORKERM,
      "trchar270" => :RENEGADEF, "trchar270_2" => :RENEGADEF, "trchar271" => :RENEGADEM, "trcharDark035" => :GHOSTGUY,
      "trcharDark038" => :GHOSTGIRL
    }
    # What the sheets of those who fight nobody draw, by the key of the word for it; one that leaves it in doubt is not
    # listed.
    DRAWN = {
      :loc_look_man => ["trchar013 (2)", "trchar014", "trchar016 (2)", "trchar019", "trchar025", "trchar029", "trchar030",
                        "trchar042 (2)", "trchar043", "trchar048 (2)", "trchar055", "trchar064 (2)", "trchar072",
                        "trchar073", "trchar121_1", "trchar134", "trchar225", "trchar225_1", "trchar228", "trchar229",
                        "trchar231", "trchar231_1", "trchar232", "trchar237", "trchar254"],
      :loc_look_woman => ["trchar005 (2)", "trchar012", "trchar021 (2)", "trchar023", "trchar035_1", "trchar035_2",
                          "trchar036 (2)", "trchar038_1", "trchar038_2", "trchar038_3", "trchar038_4", "trchar055_3",
                          "trchar055_4", "trchar060 (2)", "trchar074", "trchar120_1", "trchar156", "trchar230",
                          "trchar231_2", "trchar235_1", "trchar236", "NPC 22"],
      :loc_look_boy => ["trchar238"],
      :loc_look_girl => ["trchar020 (2)", "trchar038", "trchar042", "trchar056 (2)", "trchar062 (2)", "trchar227",
                         "trchar227_1"],
      :loc_look_little_boy => ["trchar047", "trchar049", "trchar075"],
      :loc_look_little_girl => ["trchar048", "trchar054", "trchar075b"],
      :loc_look_old_man => ["trchar016", "trchar016_1", "trchar017", "trchar028 (2)", "trchar037 (2)"],
      :loc_look_guard => ["NPC 32"]
    }

    # What the wearer of a sheet goes by: its class's title as the game writes it, or the key of the word for what it
    # draws; nil for any other sheet.
    def self.declared(sheet)
      type = CLASSES[sheet]
      return PokeAccess::Locator.trainer_class_name(type) if type
      unless @drawn
        @drawn = {}
        DRAWN.each { |key, sheets| sheets.each { |name| @drawn[name] = key } }
      end
      @drawn[sheet]
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  # Two of Essentials' own sheets of townsfolk are characters here.
  stock_crowd(:except => [8, 21])
  override("PokeAccess::Locator", :declared_sheet) do |_mod, original, args|
    PokeAccess::RejuvPeople.declared(args[0].to_s) || original.call
  end
end
