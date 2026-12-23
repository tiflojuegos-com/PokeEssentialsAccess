# Reminiscencia draws no level in its party, its PC or its summary, so none is said, and its party panel writes its HP
# figures at x 1370, off its bitmap (@hpX, @hpY), so only the bar shows. Out of battle a member's command menu shows the
# run's limits box (EVs, Heart Scales against their cap), said once per screen and again when it changes.
module PokeAccess
  module ReminLevels
    # Core's lines that name a Pokemon with its level, as they read without it; nil for any other key.
    def self.plain(key, vars)
      case key
      when :pc_slot
        PokeAccess::I18n.t(:pty_head_nolv, :name => vars[:name], :sex => "")
      when :pk_glance
        line = PokeAccess::I18n.t(:pty_member_nolv, :name => vars[:name], :sex => "", :hp => vars[:hp], :tot => vars[:tot])
        "#{line}."
      end
    end
  end
end

PokeAccess::Game.define("reminiscencia") do
  override("PokeAccess::Party", :panel_level?) { |_mod, _original, _args| false }
  override("PokeAccess::Party", :panel_hp_figures?) { |_mod, _original, _args| false }
  override("PokeAccess::I18n", :t) do |_mod, original, args|
    PokeAccess::ReminLevels.plain(args[0], args[1]) || original.call
  end

  before("PokemonScreen_Scene", :pbShowCommands, :optional => true) do |scene, args|
    shows = args.length < 4 || args[3]
    if shows && !(defined?($insideBattle) && $insideBattle)
      box = PokeAccess.sprite(scene, "infowindow")
      t = PokeAccess.clean((box.text rescue "").to_s.gsub(/\r?\n/, ". "))
      PokeAccess.speak(t, false) if !t.empty? && PokeAccess::Cursor.changed?(scene, :rem_limits, t)
    end
  end
end
