module PokeAccess
  # The PULSE Dex's pages as the game's own reader says them (own_voice.rb relays it), a PULSE form's types and ability,
  # which that reader spells as their symbols ("ARENATRAP"), by their names.
  module RebornPulseDex
    # Runs the reading of a page (ttsPulse) and says its lines with the names in.
    # param pulse the page's key in the game's PULSEDATA
    def self.said(pulse)
      lines = PokeAccess::OwnVoiceRV.heard { yield }
      lines.each { |line| PokeAccess::OwnVoiceRV.relay(named(pulse, line)) }
    end

    # A page's line with the form's type and ability symbols changed to their names.
    def self.named(pulse, line)
      mon = $cache.pkmn[PULSEDATA[pulse][:species], PULSEDATA[pulse][:form]]
      names = [mon.Type1, mon.Type2].compact.map { |t| [t, PokeAccess::DataRV.type_name(t)] }
      names.push([mon.Abilities[0], PokeAccess::DataRV.ability_name(mon.Abilities[0])])
      names.inject(line) { |text, pair| pair[1] ? text.gsub(/\b#{pair[0]}\b/) { pair[1] } : text }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      line
    end
  end
end

PokeAccess::Game.define("reborn") do
  kernel("ttsPulse", :around) { |args, nxt| PokeAccess::RebornPulseDex.said(args[0]) { nxt.call } }
end
