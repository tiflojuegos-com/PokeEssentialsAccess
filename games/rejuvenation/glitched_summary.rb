module PokeAccess
  # The summary of Rejuvenation's glitched Pokemon, whose trainer and memo pages the game paints again every frame with
  # another date, ID or place: each page is said once as it is turned to, a date that never settles in the words the
  # game's own reader has for it.
  module RejuvGlitchedSummary
    # A date as the memo paints it ("Jan. 12, 2304"), at the head of its line or sentence.
    DATE = /[^\s.]+\.? \d{1,2}, \d{4}\.?/

    # Whether the page changes while it stands.
    def self.restless?(pk, page)
      case page
      when 1 then !pk.personalID(true).is_a?(Numeric) || (pk.fakeOT || pk.flickerID ? true : false)
      when 2 then (pk.flickerLocation || undated?(pk)) ? true : false
      else false
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # Whether the memo paints a date drawn at random.
    def self.undated?(pk)
      pk.timeReceived == :Glitched || (pk.obtainMode == 1 && pk.timeEggHatched == :Glitched)
    end

    # Whether that page of that Pokemon is the one last said.
    def self.said?(scene, pk, page)
      last = PokeAccess.ivar(scene, :@access_page_key)
      last.is_a?(Array) && last[0] == pk.object_id && last[1] == page
    end

    # The memo with each date drawn at random in words, a true one left as painted.
    def self.settled(pk, page, text)
      return text unless page == 2 && undated?(pk)
      dates = [pk.timeReceived, pk.obtainMode == 1 ? pk.timeEggHatched : nil]
      random = dates.select { |d| d == :Glitched || d.is_a?(Time) }.map { |d| d == :Glitched }
      text.to_s.gsub(DATE) { |date| random.shift ? "#{_INTL('Time received is unreadable')}." : date }
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  override("PokeAccess::Summary", :speak_page) do |_mod, original, args|
    scene, pk, page, text = args
    if PokeAccess::RejuvGlitchedSummary.restless?(pk, page)
      next nil if PokeAccess::RejuvGlitchedSummary.said?(scene, pk, page)
      args[3] = PokeAccess::RejuvGlitchedSummary.settled(pk, page, text)
    end
    original.call
  end
end
