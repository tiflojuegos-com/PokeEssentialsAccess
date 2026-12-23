# Grueling Gold's summary keeps five pages and moves the last two: the page Modular UI Scenes files as the moves paints
# the effort and individual values with the ability ("STATS", drawPageFour in the game's 02_UI.rb), and the one filed as
# the ribbons, which the game never shows, the moves ("MOVES", drawPageFive).
module PokeAccess
  module GgSummary
    # The STATS page: each stat's effort and individual value, the nature's effect its colours show, and the ability with
    # its description, or what the page paints where there is none.
    # param painted the strings the page painted
    def self.values_text(pk, painted)
      rows = []
      GameData::Stat.each_main do |s|
        rows.push(PokeAccess::I18n.t(:sm_eviv_row, :stat => s.name, :ev => pk.ev[s.id].to_i, :iv => pk.iv[s.id].to_i))
      end
      nature = PokeAccess::Summary.nature_effect_line(pk)
      ability = PokeAccess::Summary.ability_line(pk, painted) || no_ability(painted)
      PokeAccess.sentences([PokeAccess::I18n.t(:sm_stats), rows, nature, ability].flatten.compact)
    end

    # The two lines the page paints for a Pokemon with no ability, or nil.
    def self.no_ability(painted)
      at = Array(painted).index { |l| l.to_s =~ /\ANo Ability/ }
      at && PokeAccess.sentences(painted.select { |l| l.to_s =~ /\A(?:No Ability|Try changing)/ })
    end
  end
end

PokeAccess::Game.define("gruelinggold") do
  override("PokeAccess::SummaryGameData", :page_text) do |mod, original, args|
    scene, _page, _memo, painted = args
    pk = PokeAccess.ivar(scene, :@pokemon)
    case PokeAccess.ivar(scene, :@page_id)
    when :page_moves then PokeAccess::GgSummary.values_text(pk, painted)
    when :page_ribbons then mod.moves_text(pk)
    else original.call
    end
  end
end
