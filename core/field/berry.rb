module PokeAccess
  # Berry-plant state for the locator's target name. The growth data sits on the plant event's variable, a
  # BerryPlantData (modern) or a plain array (gen-6); stages 1 planted .. 5+ ready, moisture 0 dry/1 damp/2 wet.
  module Berry
    STAGE = { 1 => :berry_planted, 2 => :berry_sprouted, 3 => :berry_taller,
              4 => :berry_flowering, 5 => :berry_ready }
    MOIST = { 0 => :berry_dry, 1 => :berry_damp, 2 => :berry_wet }

    # The sheet of a plant drawn ripe with its berry ("berrytreeORANBERRY", "berrytree_ORANBERRY"), as the ones the
    # maps leave ready to pick are.
    RIPE_SHEET_RE = /\Aberrytree_?([A-Za-z]+BERRY)\z/i

    # The call that plants and tends, which a berry the map leaves ready to pick has not.
    PLANT_CALL = /\bpbBerryPlant\b/

    # The sheet of an event that draws nothing: none, or the blank one some maps give theirs.
    BLANK_SHEET_RE = /\A(?:invisible)?\z/i

    # What a berry event is called, bare ground to plant in or the plant, with its state.
    def self.label(ev)
      PokeAccess::I18n.t(patch?(ev) ? :loc_berry_patch : :loc_berry_plant) + state_suffix(ev)
    end

    # Whether nothing grows in a berry event the player can plant: no plant drawn nor kept in its variable.
    def self.patch?(ev)
      return false unless ev.character_name.to_s =~ BLANK_SHEET_RE && state_parts((ev.variable rescue nil)).empty?
      PokeAccess::Locator.script_call_find(ev) { |s| s =~ PLANT_CALL } ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # The suffix appended to a berry plant's name (", stage, berry, moisture", or the berry its sheet draws), or ""
    # when unplanted or unreadable.
    def self.state_suffix(ev)
      parts = state_parts((ev.variable rescue nil))
      parts = [sheet_berry((ev.character_name rescue nil).to_s)].compact if parts.empty?
      parts.empty? ? "" : ", " + parts.join(", ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      ""
    end

    # A plant's state as spoken parts (stage, berry, moisture), from either storage shape; empty when unplanted.
    def self.state_parts(d)
      stage, item, moist, newmech = read(d)
      return [] if stage.nil? || stage <= 0
      parts = [PokeAccess::I18n.t(STAGE[stage > 5 ? 5 : stage] || :berry_planted)]
      bn = berry_name(item); parts.push(bn) if bn
      parts.push(PokeAccess::I18n.t(MOIST[moist])) if newmech && moist && MOIST[moist]
      parts
    end

    # Normalizes the two storage shapes to [stage, berry_id, moisture_stage, new_mechanics?]; nil stage
    # when the slot is unplanted or unrecognised.
    def self.read(d)
      return [nil, nil, nil, false] if d.nil?
      if d.respond_to?(:growth_stage)
        return [nil, nil, nil, false] unless (d.planted? rescue false)
        nm = (d.new_mechanics rescue false)
        [d.growth_stage.to_i, (d.berry_id rescue nil), (nm ? (d.moisture_stage rescue nil) : nil), nm]
      elsif d.is_a?(Array) && d[0]
        nm = d.length > 6
        moist = nm ? (d[4].to_i > 50 ? 2 : (d[4].to_i > 0 ? 1 : 0)) : nil
        [d[0].to_i, d[1], moist, nm]
      else
        [nil, nil, nil, false]
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      [nil, nil, nil, false]
    end

    # The name of the berry a plant's sheet draws, or nil.
    def self.sheet_berry(sheet)
      key = sheet =~ RIPE_SHEET_RE ? $1.upcase.to_sym : nil
      name = key ? PokeAccess::Data.item_id(key)[1] : nil
      name && !name.to_s.empty? ? name.to_s : nil
    end

    # The localized berry item name, via the engine's data provider.
    def self.berry_name(item)
      return nil if item.nil? || item == 0
      n = PokeAccess::Data.item_name(item)
      (n && !n.to_s.empty?) ? n : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end
