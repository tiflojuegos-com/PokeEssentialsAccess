# TDW Berry Planting Improvements: what it draws on a berry plant besides its stage and its soil, the weeds around it, the
# pests that make it sway faster and the mulch laid on a plot with nothing planted yet, said with the plant's state.
module PokeAccess
  module BerryPlanting
    # The words for what is drawn on a plot, from its data (BerryPlantData).
    def self.marks(plant)
      return [] if plant.nil?
      planted = plant.planted?
      out = []
      out.push(PokeAccess::I18n.t(:berry_weeds)) if planted && plant.weeds
      out.push(PokeAccess::I18n.t(:berry_pests)) if planted && plant.pests
      out.push(PokeAccess::I18n.t(:berry_mulched)) if !planted && plant.mulch_id
      out
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end
  end
end

PokeAccess::Hooks.override(PokeAccess::Berry, :state_suffix) do |_m, original, args|
  marks = PokeAccess::BerryPlanting.marks((args[0].variable rescue nil))
  marks.unshift(original.call.to_s).join(", ")
end
