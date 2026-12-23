module PokeAccess
  # The two teams of an online trade, drawn as icons under a painted heading each and walked with one selector: what a
  # slot says, the partner's team as it arrives and an offer turned down, for the readers of such a screen.
  module TradeTeams
    # Runs what paints the two headings, the player's first, and keeps them for the lines that name a team.
    def self.headed(scene)
      result = nil
      rows = PokeAccess::PaintCapture.sample { result = yield }
      scene.instance_variable_set(:@access_trade_headings, rows.map { |r| PokeAccess.clean(r[0]) })
      result
    end

    # The heading painted over a team (0 the player's, 1 the partner's), or nil before it is painted.
    def self.heading(scene, side)
      (PokeAccess.ivar(scene, :@access_trade_headings) || [])[side]
    end

    # Says the slot the selector stands on once per change, the first queued, and leaves it on the info key. The block
    # gives it as [what its icon shows, its team as heading takes it, its place there, that team's places], nil off both.
    def self.read(scene, index)
      PokeAccess::Cursor.announce(scene, :trade_slot, index, true, false) do
        text = line(scene, yield)
        PokeAccess::Info.set_info(:text, text) if text
        text
      end
    end

    # A slot's line: what its icon shows, its team's heading, then its place while positions are said.
    def self.line(scene, slot)
      return nil unless slot
      icon, side, place, places = slot
      [icon, heading(scene, side), PokeAccess::Verbosity.position(place, places)].compact.join(", ")
    end

    # Says, queued, the partner's team as its icons are drawn: its heading, then what each icon shows.
    def self.arrived(scene, icons)
      return if icons.empty?
      PokeAccess.speak([heading(scene, 1)].concat(icons).compact.join(", "), false)
    end

    # Runs the menu the accept key opens on a slot (the block): with something said in it and no Pokemon offered, the slot
    # is said again, queued, and back on the info key.
    # param reader the screen's reader, whose read(scene) says the slot
    def self.asking(scene, reader)
      before = PokeAccess.spoken_seq
      result = yield
      return result if PokeAccess.spoken_seq == before || PokeAccess.ivar(scene, :@pokemonselected)
      PokeAccess::Cursor.reset(scene, :trade_slot)
      reader.read(scene)
      result
    end

    # An offer turned down, whose panels leave the screen with no message: said queued, and the slot again after it.
    def self.declined(scene)
      PokeAccess.speak(PokeAccess::I18n.t(:online_trade_declined), false)
      PokeAccess::Cursor.reset(scene, :trade_slot)
    end
  end
end
