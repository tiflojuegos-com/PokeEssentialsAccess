module PokeAccess
  # Gen-6 data provider (PB* tables and pbGetMessage), registered only on gen-6. Resolvers stay raw:
  # PokeAccess::Data.resolve rescues every call.
  module DataG6
    # A PBStats number (HP, Attack, Defense, Speed, Sp. Atk, Sp. Def, accuracy, evasion) => i18n key.
    STAT_KEYS = [:st_hp, :st_atk, :st_def, :st_speed, :st_spatk, :st_spdef, :st_accuracy, :st_evasion]

    def self.move_name(id);        named(PBMoves, :getName, id); end
    # A move symbol's numeric id, through the PBMoves constant or getID.
    def self.move_id(sym);         (PBMoves.const_get(sym) rescue nil) || getID(PBMoves, sym); end
    def self.move_power(id);       PBMoveData.new(id).basedamage; end
    def self.move_accuracy(id);    PBMoveData.new(id).accuracy; end
    def self.move_total_pp(id);    PBMoveData.new(id).totalpp; end
    def self.move_type_name(id);   type_name(PBMoveData.new(id).type); end
    def self.move_category(id);    PBMoveData.new(id).category; end
    def self.move_description(id); pbGetMessage(MessageTypes::MoveDescriptions, id); end
    def self.type_name(id);        PBTypes.getName(id); end
    def self.item_name(id);        named(PBItems, :getName, id); end
    def self.item_description(id); pbGetMessage(MessageTypes::ItemDescriptions, id); end
    def self.species_name(id);     named(PBSpecies, :getName, id); end
    def self.ability_name(id);     PBAbilities.getName(id); end
    def self.ability_description(id); pbGetMessage(MessageTypes::AbilityDescs, id); end
    def self.nature_name(id);      PBNatures.getName(id); end
    def self.status_name(st);      PokeAccess::Config.status_names[st]; end

    # An item's plural; its plain name where an old table keeps no plurals.
    def self.item_name_plural(id)
      PBItems.respond_to?(:getNamePlural) ? named(PBItems, :getNamePlural, id) : item_name(id)
    end

    # A stat's name; the mod's word where an old PBStats holds the numbers alone.
    def self.stat_name(s)
      return PBStats.getName(s) if PBStats.respond_to?(:getName)
      k = s.is_a?(Integer) && s >= 0 ? STAT_KEYS[s] : nil
      k ? PokeAccess::I18n.t(k) : nil
    end

    # The move a machine item teaches, 0 for any other item: the game's pbGetMachine where it has one (v18 keeps no
    # $ItemData), else its item table.
    def self.machine_move(id)
      defined?(pbGetMachine) ? pbGetMachine(id) : $ItemData[id][ITEMMACHINE]
    end

    # The species pokedex entry as [name, category, dex_text] from the gen-6 message tables.
    def self.species_entry(id)
      [PBSpecies.getName(id), (pbGetMessage(MessageTypes::Kinds, id) rescue nil),
       (pbGetMessage(MessageTypes::Entries, id) rescue nil)]
    end

    # A Pokemon's form name as the gen-6 Pokedex gives it: its MultipleForms getFormName (a regional form), else its
    # entry in the species' FormNames list, which can name the first form too, or a row of its own (own_form_name); nil
    # for a form with no name.
    def self.form_name(pk)
      own = (MultipleForms.call("getFormName", pk) rescue nil) if defined?(MultipleForms)
      return own.to_s unless own.to_s.strip.empty?
      return nil unless defined?(MessageTypes::FormNames)
      form = pk.form.to_i
      name = pbGetMessage(MessageTypes::FormNames, pk.species).to_s.split(",")[form].to_s.strip
      name = own_form_name(pk.species, form) if name.empty?
      name.empty? ? nil : name
    end

    # A form's name where FormNames keeps each form in a row of its own (v17 and v18); "" without such a row.
    def self.own_form_name(species, form)
      row = defined?(pbGetFSpeciesFromForm) ? pbGetFSpeciesFromForm(species, form) : species
      row == species ? "" : pbGetMessage(MessageTypes::FormNames, row).to_s.strip
    end

    # The spoken type names of a pokemon, from its gen-6 numeric type1/type2.
    def self.pokemon_types(pk)
      [type_name(pk.type1), (pk.type2 != pk.type1 ? type_name(pk.type2) : nil)].compact
    end

    # The spoken type names of a species (a form's own id too): from v18's species data where the game has it, else
    # from the gen-6 dex data.
    def self.species_types(id)
      t1, t2 = defined?(pbLoadSpeciesData) ? species_data_types(id) : dex_data_types(id)
      [type_name(t1), (t2 && t2 != t1 ? type_name(t2) : nil)].compact
    end

    # A species' two type ids in v18's species data, the second nil for a single type.
    def self.species_data_types(id)
      row = pbLoadSpeciesData[number(PBSpecies, id)] || []
      [row[SpeciesType1] || 0, row[SpeciesType2]]
    end

    # A species' two type ids read from the gen-6 dex data the way the engine reads them.
    def self.dex_data_types(id)
      d = pbOpenDexData
      begin
        pbDexDataOffset(d, id, 8)
        [d.fgetb, d.fgetb]
      ensure
        d.close
      end
    end

    # The name of a trainer class, by number or by the name of its PBTrainers constant; nil for a class the
    # game does not have.
    def self.trainer_type_name(id)
      unless id.is_a?(Integer)
        return nil unless id.to_s =~ /\A[A-Z]\w*\z/ && PBTrainers.const_defined?(id.to_s)
        id = PBTrainers.const_get(id.to_s)
        return nil unless id.is_a?(Integer)
      end
      PBTrainers.getName(id)
    end

    # A PB table's name for id through reader: as the table answers it, which an engine with symbol ids (Reborn's) does
    # for a symbol; else, when the table rejects a symbol or a string, through its numeric id (see number).
    def self.named(table, reader, id)
      return table.send(reader, id) if id.is_a?(Integer)
      name = (table.send(reader, id) rescue nil)
      return name unless name.nil? || name.to_s.empty?
      n = number(table, id)
      n ? table.send(reader, n) : nil
    end

    # A PB table's numeric id for id: itself when it is a number, else its constant (a symbol such as :MEW, as a
    # profile writes it), else nil, which the table rejects and resolve turns into no name; the game's getID answers 0
    # for a symbol it lacks, and that is no id either.
    def self.number(table, id)
      return id if id.is_a?(Integer)
      n = (table.const_get(id.to_s) rescue nil) || (getID(table, id.to_sym) rescue nil)
      n == 0 ? nil : n
    end

    # An item symbol parsed from an event script as [numeric id, name], through the PBItems constant or getID.
    def self.item_id(sym)
      id = (PBItems.const_get(sym) rescue nil)
      id = (getID(PBItems, sym.to_sym) rescue nil) if id.nil?
      [id, (id ? (PBItems.getName(id) rescue nil) : nil)]
    end
  end
end

PokeAccess::Data.register(10, PokeAccess::DataG6) if defined?(PBMoves) && !defined?(GameData::Species)
