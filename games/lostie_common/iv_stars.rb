# The IV star the stats page draws beside each stat: empty up to a low threshold, low and high up to the next two,
# perfect above (Z's and Opalo's pbDisplayIVStars: 6, 16 and 25); said in the page's order, speed last.
module PokeAccess
  module IVStars
    @limits = [25, 16, 6]

    # Sets the values a stat has to pass for the perfect, high and low stars, for a page drawn at other thresholds.
    def self.limits(perfect, high, low)
      @limits = [perfect, high, low]
    end

    # The star a value earns, by the page's own thresholds.
    def self.star(iv)
      return :iv_star_perfect if iv > @limits[0]
      return :iv_star_high if iv > @limits[1]
      return :iv_star_low if iv > @limits[2]
      :iv_star_empty
    end

    # Every stat with its star, as one sentence.
    def self.text(pk)
      rows = PokeAccess::Summary::STAT_ROWS.map do |i, k|
        "#{PokeAccess::I18n.t(k)} #{PokeAccess::I18n.t(star((pk.iv[i] rescue 0).to_i))}"
      end
      PokeAccess::I18n.t(:iv_stars, :list => rows.join(", "))
    end
  end
end

PokeAccess::Game.define("lostie_common") do
  override("PokeAccess::SummaryGen6", :stats_extras) do |_mod, original, args|
    original.call + [PokeAccess::IVStars.text(args[0])]
  end
end
