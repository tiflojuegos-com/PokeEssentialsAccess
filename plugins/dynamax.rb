module PokeAccess
  # Dynamax plugins (ZUD, the Deluxe Battle Kit's): the G-Max Factor mark on every summary page, the Dynamax meter
  # on the stats page or, beside BW Summary Screen, on the memo page, the PC panel's factor mark where
  # STORAGE_GMAX_FACTOR is set, and ZUD's databox icons; both method spellings are asked.
  module Dynamax
    # Whether the G-Max Factor mark is drawn for this Pokemon.
    def self.factor?(pk)
      return false if undrawn?(pk)
      v = (pk.gmax_factor? rescue nil)
      v = (pk.gmaxFactor? rescue nil) if v.nil?
      v ? true : false
    end

    # Whether ZUD's v20 release draws nothing of Dynamax for this Pokemon: an Eternatus.
    def self.undrawn?(pk)
      PokeAccess::Engine.has?("PokemonSummary_Scene#zud_drawPageTwo") && (pk.isSpecies?(:ETERNATUS) rescue false)
    end

    # Whether the summary draws the meter on its memo page, as both plugins do where BW Summary Screen is installed.
    def self.on_memo?
      PluginManager.installed?("BW Summary Screen") ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # The Dynamax level as the meter shows it, or nil where none is drawn: only for a Pokemon that can
    # Dynamax, and under the kit only while its no-Dynamax switch is off (ZUD draws it regardless).
    def self.meter(pk)
      kit = pk.respond_to?(:dynamax_able?)
      able = kit ? (pk.dynamax_able? rescue nil) : (pk.dynamaxAble? rescue nil)
      return nil if !able || undrawn?(pk)
      return nil if kit && switched_off?
      PokeAccess::I18n.t(:dmax_level, :n => (pk.dynamax_lvl rescue 0).to_i)
    end

    # Whether the kit's switch against Dynamax is on.
    def self.switched_off?
      off = (::Settings::NO_DYNAMAX rescue nil)
      off ? ($game_switches[off] rescue false) : false
    end

    class << self
      # The move being learnt while the summary asks which one to forget: its rows are the moves themselves.
      attr_accessor :learning
    end

    # The Max Move ZUD's summary paints in a move's place while the Pokemon is Dynamaxed, as [its data, the power written
    # beside it]; nil where the move shows as itself.
    def self.max_move(pk, move)
      return nil if learning || !PokeAccess::Engine.has?("PokemonSummary_Scene#_ZUD_DrawMoveSel")
      return nil unless pk.respond_to?(:get_maxmove) && pk.dynamax? && pk.compat_maxmove?(move)
      data = GameData::Move.get(pk.get_maxmove(move, move.category))
      [data, data.base_damage == 1 ? pbMaxMoveBaseDamage(move.id, data.id) : (data.base_damage == 0 ? 0 : move.base_damage)]
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A focused move of the summary as its page paints it for a Dynamaxed Pokemon: the Max Move's name, type and power over
    # the move's own category, pp and description (described_move); nil where the move shows as itself.
    def self.move_detail(pk, move)
      shown, power = max_move(pk, move)
      return nil unless shown
      PokeAccess::MoveInfo.leveled(:summary_move, shown.name, PokeAccess::SummaryGameData.type_name(shown.type), power.to_i,
                                   shown.accuracy == 0 ? 0 : move.accuracy,
                                   :cat => PokeAccess::MoveInfo.category_word(move.category), :pp => move.pp,
                                   :total_pp => move.total_pp,
                                   :desc => PokeAccess::SummaryGameData.described_move(move, shown).description)
    end
  end
end

PokeAccess::Hooks.override(PokeAccess::Summary, :header_icons, :tag => "dynamax") do |_m, original, args|
  icons = original.call
  PokeAccess::Dynamax.factor?(args[0]) ? [icons, PokeAccess::I18n.t(:dmax_factor)].reject { |s| s.to_s.empty? }.join(", ") : icons
end

PokeAccess::Hooks.before_hook(PokeAccess::SummaryV21::SCENE, :drawSelectedMove, :optional => true) do |_scene, args|
  PokeAccess::Dynamax.learning = args[0]
end

PokeAccess::Hooks.override(PokeAccess::SummaryGameData, :stats_extras, :tag => "dynamax") do |_m, original, args|
  meter = PokeAccess::Dynamax.on_memo? ? nil : PokeAccess::Dynamax.meter(args[0])
  original.call + [meter].compact
end

PokeAccess::Hooks.override(PokeAccess::SummaryGameData, :memo_extras, :tag => "dynamax") do |_m, original, args|
  meter = PokeAccess::Dynamax.on_memo? ? PokeAccess::Dynamax.meter(args[0]) : nil
  meter ? (original.call || []) + [meter] : original.call
end

PokeAccess::Hooks.override(PokeAccess::SummaryGameData, :move_detail, :tag => "dynamax") do |_m, original, args|
  (args[1] && PokeAccess::Dynamax.move_detail(args[0], args[1])) || original.call
end

PokeAccess::Hooks.override(PokeAccess::Party, :pc_details, :tag => "dynamax") do |_m, original, args|
  shows = (::Settings::STORAGE_GMAX_FACTOR rescue false)
  (shows && PokeAccess::Dynamax.factor?(args[0])) ? original.call + [PokeAccess::I18n.t(:dmax_factor)] : original.call
end

# The icons ZUD's databox draws beside a Dynamaxed or Ultra Burst battler's name.
PokeAccess::Battle.icon_mark(/\Aicon_dynamax\z/i, :bt_m_dynamax)
PokeAccess::Battle.icon_mark(/\Aicon_ultra\z/i, :bt_m_ultra)
