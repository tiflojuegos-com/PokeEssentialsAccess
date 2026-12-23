# Ashen Frost's summary (006_UI_Summary.rb and its EV allocator's Summary.rb) keeps the stock page numbers with other
# things on them: the trainer memo goes on the first page; the second has the nature, the happiness, the stats, the ability
# and the Hidden Power type; the third, each stat with its effort and individual values and the ability again.
module PokeAccess
  module AshenSummary
    # The corner of every page the Pokedex number is painted in: right and bottom edges.
    DEX_CORNER = [100, 45]

    # The text of a page this summary paints its own way, or nil for one that is as the stock one.
    def self.page_text(pk, page, memo, painted, pairs)
      case page
      when 1 then first_page(pk, memo, pairs)
      when 2 then skills_page(pk, painted)
      when 3 then values_page(pk, painted)
      end
    end

    # The stock data sheet, then the memo the page paints under it (a Shadow Pokemon's heart among its lines).
    def self.first_page(pk, memo, pairs)
      info = PokeAccess::SummaryGameData.info_text(pk, dex_number(pairs), nil)
      PokeAccess.sentences([info, PokeAccess::Summary.painted_memo(memo)].compact)
    end

    # The Pokedex number, painted at the top left with its label in the background, or nil.
    def self.dex_number(pairs)
      row = (pairs || []).find do |r|
        r[2].is_a?(Numeric) && r[3].is_a?(Numeric) && r[2] < DEX_CORNER[0] && r[3] < DEX_CORNER[1] &&
          PokeAccess.clean(r[0].to_s) =~ PokeAccess::Summary::DEX_VALUE
      end
      row ? PokeAccess::DexEntry.unknown_marks(PokeAccess.clean(row[0].to_s)) : nil
    end

    # The nature, the happiness and the stats, with what the nature colours, the ability and what plugins draw beside it.
    def self.skills_page(pk, painted)
      t = PokeAccess::I18n
      rows = [t.t(:sm_stats),
              t.t(:sum_stats, :hp => pk.hp, :tot => pk.totalhp, :atk => pk.attack, :def => pk.defense, :spa => pk.spatk,
                              :spd => pk.spdef, :spe => pk.speed),
              t.t(:sm_nature, :n => pk.nature.name), PokeAccess::Summary.nature_effect_line(pk),
              t.t(:ashen_sum_happiness, :n => pk.happiness), PokeAccess::Summary.ability_line(pk, painted)]
      rows.concat(PokeAccess::SummaryGameData.memo_extras(pk) || [])
      PokeAccess.sentences(rows.compact)
    end

    # Each stat with its effort and individual values, as the page's columns have them, the nature's effect its labels show
    # and the ability.
    def self.values_page(pk, painted)
      rows = []
      GameData::Stat.each_main do |s|
        rows.push(PokeAccess::I18n.t(:ashen_sum_values, :stat => s.name, :tot => shown_value(pk, s.id),
                                                        :ev => pk.ev[trained_as(s.id)].to_i, :iv => pk.iv[s.id].to_i))
      end
      rows.push(PokeAccess::Summary.nature_effect_line(pk))
      rows.push(PokeAccess::Summary.ability_line(pk, painted))
      PokeAccess.sentences(rows.compact)
    end

    # A stat as its column prints it: the HP with the maximum behind it.
    def self.shown_value(pk, id)
      id == :HP ? "#{pk.hp}/#{pk.totalhp}" : PokeAccess::SummaryGameData.stat_value(pk, id)
    end

    # The stat whose effort values a row shows: Attack's for Sp. Atk while both train as one.
    def self.trained_as(id)
      id == :SPECIAL_ATTACK && !(::Settings::PURIST_MODE rescue false) ? :ATTACK : id
    end
  end
end

PokeAccess::Game.define("ashenfrost") do
  override("PokeAccess::SummaryGameData", :legacy_page_text) do |_mod, original, args|
    pk, page, memo, painted, _scene, pairs = args
    text = PokeAccess::Summary.egg?(pk) ? nil : PokeAccess::AshenSummary.page_text(pk, page, memo, painted, pairs)
    text || original.call
  end
  # The page with the move cursor draws no types of the Pokemon's own.
  override("PokeAccess::Summary", :detail_types) { |_mod, _original, _args| [] }
end
