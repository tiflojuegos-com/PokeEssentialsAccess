# Relict's in-battle Arcy Plate selector, drawn to a bitmap: rewriteArcyPlates(plates, index) runs on open and on
# every move, and the focused plate's name and type are read, the first one followed by the key that closes it. Its
# "[D Key]" prompt, painted beside the command and fight menus' prompts while a plate is in the bag, is said once a
# round as a key hint.
module PokeAccess
  module RelictPlates
    # The line the selector paints over a plate to close it: what the key does and the key ("[Cancelar: X]").
    CANCEL = /\A\[(.+?)\s*:\s*(\S+)\]\z/

    # Says the plate prompt once per round while it shows, with the key the player uses for it now: visible, drawn
    # (opacity 0 with no plate in the bag) and at its place on screen (a battle's first slide-in leaves it off it).
    def self.prompt(scene)
      sp = PokeAccess.sprite(scene, "plate")
      return unless sp && (sp.visible rescue false) && (sp.opacity rescue 0).to_i > 0
      return if (sp.x rescue 0).to_i < 0
      round = (PokeAccess.ivar(scene, :@battle).turnCount rescue nil)
      return if round.nil? || PokeAccess.ivar(scene, :@pa_plate_round) == round
      scene.instance_variable_set(:@pa_plate_round, round)
      return unless PokeAccess::Verbosity.hints?
      PokeAccess.speak(PokeAccess::I18n.t(:rel_plates_hint, :key => PokeAccess::KeyHints.key(:z, "D")), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The selector opens: the same plate as last time reads again, and the key that closes it follows.
    def self.opened(scene)
      PokeAccess::Cursor.reset(scene, :plate_idx)
      @opening = true
    end

    # The plate the cursor moved to, by name and type, the key that closes the selector queued behind the first.
    # param rows what the selector painted
    def self.focused(scene, rows, plates, index)
      return unless plates.is_a?(Array) && index && index >= 0 && index < plates.length
      return unless PokeAccess::Cursor.changed?(scene, :plate_idx, index)
      PokeAccess.speak_clean(plate_line(plates[index]), true)
      hint = @opening ? cancel_hint(rows) : nil
      @opening = false
      PokeAccess.speak(hint, false) if hint
    end

    # A plate's name and the type it gives.
    def self.plate_line(item)
      name = (GameData::Item.get(item).name rescue item.to_s)
      type = ::PLATE_TYPES[item]
      type ? "#{name}, #{GameData::Type.get(type).name}" : name
    end

    # The painted line that closes the selector, with the key the player uses for it now; nil while hints are left out.
    def self.cancel_hint(rows)
      return nil unless PokeAccess::Verbosity.hints?
      line = (rows || []).map { |r| CANCEL.match(PokeAccess.clean(r[0].to_s)) }.compact.first
      line && PokeAccess::I18n.t(:hint_label_key, :label => line[1], :key => PokeAccess::KeyHints.key(:b, line[2]))
    end

    # The selector closed, or its uses were spent and it never showed.
    def self.closed
      @opening = false
      @closed = true
    end

    # Runs a frame of the fight menu's extra keys: back from the selector opened there, the move under the cursor is
    # said again, queued. The command menu opens anew by itself.
    def self.over_moves(menu)
      @closed = false
      result = yield
      PokeAccess::BattleScene.read_menu(menu, false) if @closed
      result
    end
  end
end

PokeAccess::Game.define("relict") do
  before("Battle::Scene", :pbActivateArcyPlates) { |scene, _a| PokeAccess::RelictPlates.opened(scene) }
  after("Battle::Scene", :pbActivateArcyPlates, :hook_container => true) { |_s, _r, _a| PokeAccess::RelictPlates.closed }
  around("Battle::Scene", :pbFightMenu_Extra) do |_s, nxt, args|
    PokeAccess::RelictPlates.over_moves(args[2]) { nxt.call }
  end
  on_paint("Battle::Scene", :rewriteArcyPlates) do |scene, rows, args|
    PokeAccess::RelictPlates.focused(scene, rows, args[0], args[1])
  end
  # A container: the prompt's first appearance in a round slides in over a loop of pbUpdate.
  after("Battle::Scene", :pbRefreshUIPrompt, :hook_container => true) { |scene, _r, _a| PokeAccess::RelictPlates.prompt(scene) }
end
