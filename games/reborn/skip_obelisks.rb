# Reborn's obelisks (White Shard events, one left unnamed, drawn obelisk2) offer to skip the puzzle of their map when
# touched. They stand only with the blindstep or nopuzzles password (switches 2226 and 2227), which their first page
# checks or a page of each asks for, or with the puzzle already done in another save. Named for what they do; with the
# puzzle assist, a map whose obelisk waits for a password says so on arriving.
module PokeAccess
  module RebornObelisks
    NAME = /White Shard/
    SHEET = "obelisk2"
    BLINDSTEP = 2226
    NO_PUZZLES = 2227
    PASSWORDS = [BLINDSTEP, NO_PUZZLES]

    # The name of an obelisk, or nil for any other event.
    def self.name_of(ev)
      return nil unless ev.character_name.to_s == SHEET
      PokeAccess::I18n.t(:reb_obelisk)
    end

    # True for an obelisk's event, by its name or, on the one the editor left unnamed, by the sheet one of its pages wears.
    def self.obelisk?(ev)
      return true if ev.name.to_s =~ NAME
      ev.name.to_s.strip.empty? && PokeAccess::World::Mechanics::Links.pages(ev).any? { |pg| pg.graphic.character_name == SHEET }
    end

    # The password switches an obelisk of this map waits for, its puzzle not done, by its first page while that one shows
    # or, with no page to show, by the pages each would open; nil for any other event or with one of them on.
    def self.waiting_for(ev)
      return nil unless obelisk?(ev)
      links = PokeAccess::World::Mechanics::Links
      pages = links.pages(ev)
      live = pages.reverse.find { |pg| links.holds?(pg.condition, ev, {}) }
      return nil unless live.nil? || (live.equal?(pages[0]) && live.trigger == 3)
      asked = live ? checked_by(live) : opening(pages, ev)
      asked.empty? || asked.any? { |s| $game_switches[s] } ? nil : asked
    end

    # The password switches a page checks as it runs.
    def self.checked_by(page)
      asked = (page.list || []).select { |c| c.code == 111 && c.parameters[0] == 0 }.map { |c| c.parameters[1] }
      asked.select { |s| PASSWORDS.include?(s) }
    end

    # The password switches that would each open one of an obelisk's pages as things stand.
    def self.opening(pages, ev)
      PASSWORDS.select do |s|
        over = { [:switch, s] => true }
        pages.any? { |pg| PokeAccess::World::Mechanics::Links.holds?(pg.condition, ev, over) }
      end
    end

    # With the assist, says on arriving that the map's puzzle can be skipped and by which password.
    def self.arrival
      return unless PokeAccess::Puzzles.assist?
      checks = ($game_map.events || {}).values.map { |ev| waiting_for(ev) }.compact.first
      return unless checks
      PokeAccess.speak(PokeAccess::I18n.t(checks.include?(NO_PUZZLES) ? :reb_obelisk_hint : :reb_obelisk_hint_blindstep), false)
    end
  end
end

PokeAccess::Game.define("reborn") do
  event_name { |ev| PokeAccess::RebornObelisks.name_of(ev) }
end

# After the map's name, so the notice follows it.
PokeAccess::Events.on(:map_named) { PokeAccess::RebornObelisks.arrival }
