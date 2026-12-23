module PokeAccess
  # A Pokémon's page in the Pokédex (0218_DEX_INFO, DexInfo): its number and name, whether the shiny one or which of the
  # seen forms is on show (Y and the arrows change them), its kind, types (painted as icons), size and description, the
  # times it was defeated in the Retromon chain, and the keys the page paints. The habitat map (0219_DEX_NEST, DexNest)
  # lights the places the species is found in by day or by night, which the arrows switch.
  module XenoversePokedex
    # Where updatePokemonInfo paints each row, by its y; the description from DESCRIPTION_Y on.
    NAME_Y = 28
    KIND_Y = 79
    HEIGHT_Y = 141
    WEIGHT_Y = 166
    DESCRIPTION_Y = 220
    SHINY_Y = 346
    # The y the Retromon count is painted at.
    DEFEATED_Y = 20

    # Says the page updatePokemonInfo just painted.
    def self.page(info, rows)
      painted = lambda { |y| known(PokeAccess::XenoverseCaughtPokemon.row_text(rows, y)) }
      return if painted.call(NAME_Y).empty?
      labelled = lambda { |label, value| PokeAccess::I18n.t(:xenoverse_named, :name => label, :text => value) }
      kind = painted.call(KIND_Y)
      parts = [painted.call(NAME_Y), version(info), kind == PokeAccess::I18n.t(:dex_unknown) ? nil : kind]
      types = types(info)
      parts.push(labelled.call(_INTL("Type"), types.join(", "))) unless types.empty?
      parts.push(labelled.call(_INTL("Height"), painted.call(HEIGHT_Y)), labelled.call(_INTL("Weight"), painted.call(WEIGHT_Y)))
      parts.push(painted.call(DEFEATED_Y))
      description = rows.select { |row| row[3].is_a?(Numeric) && row[3] >= DESCRIPTION_Y && row[3] != SHINY_Y }
      parts.push(PokeAccess::PaintCapture.laid_out(description).join(" "))
      text = PokeAccess.sentences(parts.reject { |part| part.to_s.empty? })
      PokeAccess::Info.set_info(:text, text)
      @page = text
      hints = [[painted.call(SHINY_Y), :y, "S"], [_INTL("Habitat"), :a, "Z"]]
      PokeAccess.speak(PokeAccess::XenoversePainted.with_hint(text, hints), true)
    end

    # A painted value, by its word where the page paints question marks for a species not caught, which a screen reader drops.
    def self.known(text)
      text =~ /\?{3,}/ ? PokeAccess::I18n.t(:dex_unknown) : text
    end

    # Says the page again as the habitat map over it closes.
    def self.again
      return if @page.nil?
      PokeAccess::Info.set_info(:text, @page)
      PokeAccess.speak(@page, true)
    end

    # Which version of the Pokémon stands on the page: the shiny one, and the form shown among those seen.
    def self.version(info)
      parts = []
      parts.push(PokeAccess::Party.shiny_word(nil)) if PokeAccess.ivar(info, :@shiny)
      forms = PokeAccess.ivar(info, :@forms)
      index = PokeAccess.ivar(info, :@formIndex)
      if forms.is_a?(Array) && forms.length > 1 && index.is_a?(Integer)
        parts.push(PokeAccess::I18n.t(:xenoverse_dex_form, :n => index + 1, :tot => forms.length))
      end
      parts.join(", ")
    end

    # The type names of the form shown, which the page draws for a caught species alone.
    def self.types(info)
      species = PokeAccess.ivar(info, :@species)
      return [] unless ($Trainer.owned[species] rescue false)
      ids = PokeAccess::DataG6.dex_data_types(species)
      form = (PokeAccess.ivar(info, :@forms)[PokeAccess.ivar(info, :@formIndex)] rescue nil)
      own = form && form != 0 ? (PokeAccess.ivar(info, :@formDescriptions)["#{species}_#{form}"] rescue nil) : nil
      ids = [own.type1 || ids[0], own.type2 || ids[1]] if own
      ids.uniq.map { |id| PokeAccess::Data.type_name(id).to_s }.reject { |name| name.empty? }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # Says the habitat map: day or night, then the places it lights or the word it paints for none.
    def self.habitat(nest, day)
      squares = lit(nest, day)
      region = PokeAccess.ivar(nest, :@region)
      points = (PokeAccess.ivar(nest, :@mapdata)[region][2] rescue nil) || []
      places = PokeAccess::DexEntry.places_at(points, squares)
      none = squares.empty? ? PokeAccess::XenoversePainted.of_sprite(PokeAccess.sprite(nest, "unknown")).first : nil
      time = PokeAccess::I18n.t(day ? :xenoverse_habitat_day : :xenoverse_habitat_night)
      text = PokeAccess.sentences([time, none || places.join(", ")].reject { |part| part.to_s.empty? })
      PokeAccess::Info.set_info(:text, text)
      PokeAccess.speak(text, true)
    end

    # The town map squares loadEncounters lights, as [x, y]: the maps whose encounters hold the species at that time, on
    # the region shown and not behind a switch still off.
    def self.lit(nest, day)
      species = PokeAccess.ivar(nest, :@species)
      region = PokeAccess.ivar(nest, :@region)
      locs = (PokeAccess.ivar(nest, :@mapdata)[region][2] rescue nil) || []
      data = PokeAccess::PokedexInfoG6
      squares = []
      encounters = data.encounters
      encounters.keys.sort.each do |map|
        types = encounters[map][1]
        next unless day ? pbFindEncounterDay(types, species) : pbFindEncounterNight(types, species)
        place = data.position(map)
        next unless place && place[0] == region
        next if locs.any? { |loc| loc[0] == place[1] && loc[1] == place[2] && loc[7] && !$game_switches[loc[7]] }
        squares.concat(covered(place, data.size(map)))
      end
      squares.uniq
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # The squares a map takes on the town map from its place, by its size and shape, or its one square.
    def self.covered(place, size)
      return [[place[1], place[2]]] unless size && size[0] && size[0] > 0
      out = []
      size[1].to_s.split("").each_with_index do |cell, i|
        out.push([place[1] + i % size[0], place[2] + i / size[0]]) if cell.to_i > 0
      end
      out
    end
  end
end

PokeAccess::Game.define("xenoverse") do
  on_paint("DexInfo", :updatePokemonInfo) { |info, rows, _a| PokeAccess::XenoversePokedex.page(info, rows) }
  after("DexNest", :loadEncounters, :hook_container => true) do |nest, _r, args|
    PokeAccess::XenoversePokedex.habitat(nest, args.empty? || args[0])
  end
  after("DexNest", :close) { |_nest, _r, _a| PokeAccess::XenoversePokedex.again }
  clear_info_on("DexInfo", :close)
end
