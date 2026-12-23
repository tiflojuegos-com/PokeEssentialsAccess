module PokeAccess
  # Reminiscencia's Pokocho maker (class Poffin), which the game stirs with the mouse alone, circling with a button down:
  # here Right held stirs clockwise and Left the other way. Said: its keys as it opens, the turn its arrow asks for, the
  # fire as it grows, its START and DONE pictures, its warnings as the pot burns or overflows, and the results once.
  module ReminPokocho
    # The degrees the spoon turns in a frame of a held key, and its distance from the middle of the pot, inside the
    # rim (Poffin::RadiusCore, 125).
    TURN = 6
    REACH = 100

    # Where the mouse would be while a key stirs, as posMouse answers it, or nil.
    def self.spoon; @spoon; end

    # One frame of the pot: moves the spoon round with the key held, Right clockwise on the screen, or lets go of it.
    def self.stir
      way = Input.press?(Input::RIGHT) ? 1 : (Input.press?(Input::LEFT) ? -1 : 0)
      @spoon = way == 0 ? nil : turned(way)
    end

    # The spoon a step further round the middle of the pot (CirclePoffin's origin).
    def self.turned(way)
      @angle = ((@angle || 0) + way * TURN) % 360
      rad = @angle * Math::PI / 180
      [CirclePoffin::OXp + (REACH * Math.cos(rad)).round, CirclePoffin::OYp + (REACH * Math.sin(rad)).round]
    end

    # The way the arrow asks to stir, when it is not the one it asked for last (@guide, 0 clockwise).
    def self.arrow(scene)
      way = PokeAccess.ivar(scene, :@guide)
      return unless PokeAccess::Cursor.changed?(scene, :rem_pokocho_way, way)
      PokeAccess.speak(PokeAccess::I18n.t(way == 0 ? :rem_pokocho_right : :rem_pokocho_left), false)
    end

    # The fire's size, as it grows past the first.
    def self.fire(scene)
      level = PokeAccess.ivar(scene, :@level).to_i
      return unless PokeAccess::Cursor.changed?(scene, :rem_pokocho_fire, level) && level > 1
      PokeAccess.speak(PokeAccess::I18n.t(:rem_pokocho_fire, :n => level), false)
    end

    # Seconds a warning is not said again for: a pot that spills over paints it again several times a second.
    WARN_REPEAT = 2.0

    # Says a warning of the pot's, cutting in, unless it is the one said less than WARN_REPEAT ago.
    # param pairs the rows drawTextAnnouncement painted (PaintCapture.sample)
    def self.warning(scene, pairs)
      t = PokeAccess::PaintCapture.lines(pairs).join(". ")
      last, at = PokeAccess.ivar(scene, :@access_warned)
      return if t == last && PokeAccess.clock - at < WARN_REPEAT
      scene.instance_variable_set(:@access_warned, [t, PokeAccess.clock])
      PokeAccess.speak(t, true)
    end

    # Says a results table when it differs from the last one said for this maker.
    # param pairs the rows showResult painted (PaintCapture.sample)
    def self.results(scene, pairs)
      t = PokeAccess::PaintCapture.lines(pairs).join(". ")
      PokeAccess.speak(t, false) if !t.empty? && PokeAccess::Cursor.changed?(scene, :rem_pokocho, t)
    end
  end
end

PokeAccess::Game.define("reminiscencia") do
  after("Poffin", :createScene, :optional => true) do |_s, _r, _a|
    PokeAccess.speak(PokeAccess::I18n.t(:rem_pokocho_keys), true)
  end
  before("Poffin", :play, :optional => true) { |_s, _a| PokeAccess::ReminPokocho.stir }
  around("Poffin", :posMouse, :optional => true) { |_s, nxt, _a| PokeAccess::ReminPokocho.spoon || nxt.call }
  around("Poffin", :holdMouse?, :optional => true) { |_s, nxt, _a| PokeAccess::ReminPokocho.spoon ? true : nxt.call }
  after("Poffin", :createArrow, :optional => true) { |scene, _r, _a| PokeAccess::ReminPokocho.arrow(scene) }
  after("Poffin", :nextLevel, :optional => true) { |scene, _r, _a| PokeAccess::ReminPokocho.fire(scene) }
  after("Poffin", :announceStart, :optional => true) do |_s, _r, _a|
    PokeAccess.speak(PokeAccess::I18n.t(:rem_pokocho_start), true)
  end
  before("Poffin", :announceFinish, :optional => true) do |_s, _a|
    PokeAccess.speak(PokeAccess::I18n.t(:rem_pokocho_done), true)
  end
  on_paint("Poffin", :drawTextAnnouncement, :optional => true) do |scene, pairs, _a|
    PokeAccess::ReminPokocho.warning(scene, pairs)
  end
  on_paint("Poffin", :showResult, :optional => true) do |scene, pairs, _a|
    PokeAccess::ReminPokocho.results(scene, pairs)
  end
end
