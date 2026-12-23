# What Dark Horizon's pictures say of a Shadow Pokemon and its text does not: its icon and sprite tinted purple in the
# party, the bag, the boxes and battle, with a red aura in Hyper Mode, and its heart gauge, a bar that takes the place of
# the experience's in the summary and in the battle databox.
module PokeAccess
  module DarkHorizonShadow
    # Whether a Pokemon is a Shadow Pokemon.
    def self.shadow?(pk)
      !pk.nil? && PokeAccess::Summary.shadow?(pk)
    end

    # The words for a Shadow Pokemon's tint; none for any other.
    def self.marks(pk)
      shadow?(pk) ? [PokeAccess::I18n.t(:perseida_mark_shadow)] : []
    end

    # The share of the heart gauge still full, as its bar fills, or nil.
    def self.gauge(pk)
      return nil unless shadow?(pk)
      now = PokeAccess::PurifyChamber.heart_of(pk)
      top = PokeAccess::PurifyChamber.heart_max(pk).to_i
      return nil if now.nil? || top <= 0
      PokeAccess::I18n.t(:dh_heart_bar, :n => [[now * 100 / top, 0].max, 100].min)
    end

    # What a battler's box and sprite show of it: the tint, and the red one of Hyper Mode.
    def self.battle_marks(b)
      pk = (b.displayPokemon rescue nil) || (b.pokemon rescue nil)
      out = marks(pk)
      out.push(PokeAccess::I18n.t(:dbk_mark_hyper)) if (b.inHyperMode? rescue false)
      out
    end
  end
end

PokeAccess::Game.define("darkhorizon") do
  override("PokeAccess::Party", :member_line) do |_mod, original, args|
    opts = args[1] || {}
    args[1] = opts.dup.merge!(:marks => PokeAccess::DarkHorizonShadow.marks(args[0]).concat(opts[:marks] || []))
    original.call
  end
  override("PokeAccess::Party", :icon_mark_list) do |_mod, original, args|
    PokeAccess::DarkHorizonShadow.marks(args[0]).concat(original.call)
  end
  override("PokeAccess::Party", :icon_tint) { |_mod, _original, args| PokeAccess::DarkHorizonShadow.marks(args[0])[0] }
  override("PokeAccess::Party", :pc_details) do |_mod, original, args|
    PokeAccess::DarkHorizonShadow.marks(args[0]).map { |m| [m, :medium] }.concat(original.call)
  end
  override("PokeAccess::Battle", :shown_marks) do |_mod, original, args|
    PokeAccess::DarkHorizonShadow.battle_marks(args[0]).concat(original.call)
  end
  # The box's bar is the heart gauge for a Shadow Pokemon, and the experience's for any other.
  override("PokeAccess::Battle", :shown_exp) do |_mod, original, args|
    pk = (args[0].pokemon rescue nil)
    next original.call unless PokeAccess::DarkHorizonShadow.shadow?(pk)
    PokeAccess.ivar(args[0], :@pa_exp_bar) == true ? PokeAccess::DarkHorizonShadow.gauge(pk) : nil
  end
  override("PokeAccess::Summary", :heart_of) do |_mod, original, args|
    memo = original.call
    memo ? PokeAccess.sentences([PokeAccess::DarkHorizonShadow.gauge(args[0]), memo].compact) : nil
  end
end
