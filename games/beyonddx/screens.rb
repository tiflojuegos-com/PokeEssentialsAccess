module PokeAccess
  # Beyond DX's rewrites of stock gen-6 pages: the summary's fifth page shows effort and individual values with a
  # judgement of the latter instead of the ribbons (0144_PScreen_Summary.rb); the Pokedex entry drops the area page, so
  # its second page is the forms one and its third a data page whose base stats are bars, and its first draws the body
  # shape's icon (0142_PScreen_PokedexEntry.rb); the trainer card paints the level cap in the badge row
  # (0147_PScreen_TrainerCard.rb); the controls help names its key pictures help_Zkey and so on (0067_Scene_Controls.rb).
  module BeyondScreens
    # The base stats in the dex data's order (HP, Attack, Defense, Speed, Sp. Atk, Sp. Def), by the row the data page
    # draws each one on.
    DEX_STAT_ROWS = [0, 1, 2, 5, 3, 4]
    # The words of the body shapes the info page's icon_shapes draws, by the dex data's shape byte (1 to 14).
    SHAPES = [nil, :bdx_shape_head, :bdx_shape_serpentine, :bdx_shape_fins, :bdx_shape_head_arms, :bdx_shape_head_base,
              :bdx_shape_bipedal_tail, :bdx_shape_head_legs, :bdx_shape_quadruped, :bdx_shape_wings,
              :bdx_shape_multiped, :bdx_shape_multibody, :bdx_shape_bipedal, :bdx_shape_multiwinged,
              :bdx_shape_insectoid]
    # The height pbDrawTrainerCardFront paints the badge row at, where the level cap follows the last badge held.
    CARD_BADGE_ROW = 310
    # The controls help's letters that are no RGSS button: the game's speed key and its F5 key.
    HELP_KEYS = { "V" => :bdx_speed, "F" => :bdx_habitats }

    # Keeps the lines drawPageFive painted: each stat with its "EV/IV" pair, then the judgement.
    def self.keep_values(rows)
      @values = PokeAccess::PaintCapture.lines(rows)
    end

    # The fifth page as painted, headed by what its picture names; nil before it was drawn.
    def self.values_text
      lines = @values || []
      return nil if lines.empty?
      "#{PokeAccess::I18n.t(:bdx_sm_values)}. #{lines.join(', ')}"
    end

    # The entry page the game drew, where the stock reading falls short: the info page with its body shape for 1, the
    # forms page for 2, the data page for 3; the block gives core's reading, which the rest keeps.
    def self.dex_page(mod, scene, page)
      return yield unless scene.respond_to?(:drawPageData)
      case page
      when 1 then with_shape(scene, yield)
      when 2
        pair = mod.species_and_name(scene)
        pair ? mod.forms_text(pair[1], pair[0], mod.painted) : yield
      when 3 then data_text(scene, mod.painted_rows) || yield
      else yield
      end
    end

    # The info page's reading with the body shape its icon shows, from the medium level on, and whole on the info key.
    def self.with_shape(scene, text)
      shape = shape_text(scene)
      return text if text.nil? || shape.nil?
      whole = PokeAccess::Info.info_text
      PokeAccess::Info.set_info(:text, "#{whole}, #{shape}", "#{whole}, #{shape}") if whole
      PokeAccess::Verbosity.keep?(:dex_page, :medium) ? "#{text}, #{shape}" : text
    end

    # The body shape drawPageInfo draws as an icon for an owned species (the dex data's byte at offset 17), as words;
    # nil for one only seen, which shows none.
    def self.shape_text(scene)
      species = PokeAccess.ivar(scene, :@species)
      return nil unless species && $Trainer.owned[species]
      dex = pbOpenDexData
      begin
        pbDexDataOffset(dex, pbGetFSpeciesFromForm(species, PokeAccess.ivar(scene, :@form).to_i), 17)
        key = SHAPES[dex.fgetb]
      ensure
        dex.close
      end
      key ? PokeAccess::I18n.t(:bdx_dex_shape, :shape => PokeAccess::I18n.t(key)) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The key a controls help picture named help_<letter>key shows, as the player has it now; nil for another picture.
    def self.help_key(file)
      return nil unless File.basename(file.to_s) =~ /\Ahelp_([A-Z])key\z/i
      letter = $1.upcase
      PokeAccess::KeyHints.key(HELP_KEYS[letter] || PokeAccess::KeyHints::RGSS_LETTERS[letter], letter)
    end

    # Hands the trainer card's paint on to the capture reading it, the bare level cap in the badge row labelled.
    def self.card_front(rows)
      (rows || []).each do |text, source, x, y|
        t = (y == CARD_BADGE_ROW && text.to_s =~ /\A\d+\z/) ? PokeAccess::I18n.t(:bdx_level_cap, :n => text.to_s) : text
        PokeAccess::PaintCapture.note(t, source, x, y)
      end
    end

    # The data page from the texts it painted in reading order: each stat label with its bar's base stat, or with the
    # question marks it paints beside each label for a species not caught; then the colour and gender sentence.
    def self.data_text(scene, rows)
      return nil if rows.nil? || rows.empty?
      texts = rows.map { |r| PokeAccess.clean(r.to_s) }
      stats = base_stats(scene)
      lines = []
      if stats
        texts[0, 6].each_with_index { |l, i| lines.push("#{l} #{stats[i]}") }
        rest = texts[6..-1] || []
      else
        texts.each_slice(2) { |pair| lines.push(pair.join(" ")) }
        rest = []
      end
      PokeAccess.sentences(rest.dup.unshift(lines.join(", ")))
    end

    # The six base stats the data page draws as bars, in its row order; nil for a species not caught, whose bars it
    # leaves out.
    def self.base_stats(scene)
      species = PokeAccess.ivar(scene, :@species)
      return nil unless species && $Trainer.owned[species]
      dex = pbOpenDexData
      begin
        pbDexDataOffset(dex, pbGetFSpeciesFromForm(species, PokeAccess.ivar(scene, :@form).to_i), 10)
        read = []
        6.times { read.push(dex.fgetb) }
      ensure
        dex.close
      end
      out = []
      read.each_with_index { |v, i| out[DEX_STAT_ROWS[i]] = v }
      out
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

# Its options box holds the focused row's help from the first one on, which is what the box opens with.
PokeAccess::Game.define("beyonddx") do
  # The party panel draws the ball each member was caught in (0143_PScreen_Party), where the stock one draws one for all.
  override("PokeAccess::Party", :panel_marks) do |_mod, original, args|
    ball = PokeAccess::Summary.ball_name(args[0])
    ball ? original.call.dup.push(PokeAccess::I18n.t(:sum_ball, :b => ball)) : original.call
  end

  before("PokemonOption_Scene", :pbStartScene) { |scene, _a| scene.instance_variable_set(:@access_help_ok, true) }
  on_paint("PokemonSummary_Scene", :drawPageFive) { |_scene, rows, _a| PokeAccess::BeyondScreens.keep_values(rows) }
  override("PokeAccess::SummaryGen6", :ribbons_text) { |_mod, _original, _args| PokeAccess::BeyondScreens.values_text }
  override("PokeAccess::PokedexInfoV21", :page_text) do |mod, original, args|
    PokeAccess::BeyondScreens.dex_page(mod, args[0], args[1]) { original.call }
  end
  override("PokeAccess::ControlsHelp", :picture_key) do |_mod, original, args|
    PokeAccess::BeyondScreens.help_key(args[0]) || original.call
  end
  around("PokemonTrainerCard_Scene", :pbDrawTrainerCardFront) do |_scene, nxt, _a|
    ret = nil
    rows = PokeAccess::PaintCapture.sample { ret = nxt.call }
    PokeAccess::BeyondScreens.card_front(rows)
    ret
  end
end
