# The pictures of Dark Horizon's tutorial cards (Tip Cards, 000_Settings.rb), which their text only announces ("A good
# Purify Chamber setup:"): said after the card, in a few words, where descriptions are said.
module PokeAccess
  module DarkHorizonTips
    # The i18n key of each card's picture, by its file name.
    IMAGES = { "tip_Worldmap" => :dh_tip_boat, "tip_Worldmap_Female" => :dh_tip_boat, "tip_TravelLand" => :dh_tip_bike,
               "tip_Colosseum1" => :dh_tip_shop, "tip_Colosseum2" => :dh_tip_three, "tip_PokeSnack1" => :dh_tip_feeder,
               "tip_PokeSnack2" => :dh_tip_lured, "tip_ShadowPokemon1" => :dh_tip_aura,
               "tip_ShadowPokemon2" => :dh_tip_weakened, "tip_ShadowPokemon3" => :dh_tip_abilities,
               "tip_ShadowPokemon4" => :dh_tip_unlock, "tip_PurifyHeartGauge" => :dh_tip_gauge,
               "tip_PurifyFlowBad" => :dh_tip_flow_bad, "tip_PurifyFlowGood" => :dh_tip_flow_good,
               "tip_PurifyExp" => :dh_tip_exp, "tip_PurifyMoves" => :dh_tip_moves }

    # What the focused card's picture shows, or nil for a card with none.
    def self.image_text(scene)
      tip = (PokeAccess.ivar(scene, :@tips) || [])[PokeAccess.ivar_i(scene, :@index)]
      card = tip ? (PokeAccess.const_at("Settings::TIP_CARDS_CONFIGURATION") || {})[tip] : nil
      key = card ? IMAGES[card[:Image]] : nil
      key ? PokeAccess::I18n.t(key) : nil
    end
  end
end

PokeAccess::Game.define("darkhorizon") do
  override(PokeAccess, :tip_card_text) do |_mod, original, args|
    text = original.call
    image = text && PokeAccess::Verbosity.descriptions? ? PokeAccess::DarkHorizonTips.image_text(args[0]) : nil
    image ? PokeAccess.sentences([text, image]) : text
  end
end
