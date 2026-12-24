# What Realidea's battle paints over the battlers instead of saying it, and the panels M opens. The figure of every hp
# change floats over whoever it happens to, foes included, and how well a move does ("¡Muy eficaz!", "Poco eficaz...")
# floats with it, the stock messages being commented out (PokeBattle_Scene#pbHPChanged). M shows the battler's stat
# stages over the command menu and the focused move's data over the fight menu (@infostatvisible, @infovisible).
module PokeAccess
  module ReaBattle
    TAG = :rea_battle_panel
    # pbDamageAnimation's effectiveness => the words pbHPChanged floats over the hit.
    WORDS = { 1 => "Poco eficaz...", 2 => "¡Muy eficaz!" }

    # Keeps how well the hit about to lower a battler's hp does.
    def self.hit(scene, effect)
      scene.instance_variable_set(:@access_rea_effect, effect)
    end

    # The words the hp change floats, once per hit and only as the hp goes down; the game's own _INTL call, so a game
    # running in English says them in English.
    def self.effect(scene, pkmn, oldhp)
      word = WORDS[PokeAccess.ivar(scene, :@access_rea_effect)]
      hit(scene, nil)
      return unless word && pkmn.hp < oldhp
      PokeAccess.speak((_INTL(word) rescue word), false)
    end

    # Each battle frame: arms the capture as a panel opens, or as the move under the open one changes, and says the
    # panel on the next frame, once the loop has painted it.
    def self.panel(scene)
      tell_key(scene)
      say(scene) if PokeAccess::PaintCapture.pending?(TAG)
      kind = shown(scene)
      return unless PokeAccess::Cursor.changed?(scene, :rea_panel, kind)
      PokeAccess::PaintCapture.take(TAG)
      PokeAccess::PaintCapture.arm(TAG) if kind
    end

    # The key the box beside each menu paints ("[M] STAT INFO", "[M] MOV INFO"), once a battle for each, queued.
    def self.tell_key(scene)
      return unless PokeAccess::Verbosity.hints?
      key = nil
      key = :rea_key_stats if (PokeAccess.sprite(scene, "commandwindow").visible rescue false)
      key = :rea_key_move if (PokeAccess.sprite(scene, "fightwindow").visible rescue false)
      return if key.nil? || PokeAccess.ivar(scene, :"@access_#{key}")
      scene.instance_variable_set(:"@access_#{key}", true)
      PokeAccess.speak(PokeAccess::KeyHints.localize(PokeAccess::I18n.t(key)), false)
    end

    # The panel M has open, as what the reader keys on: the stages, a move's data with its place, or nil.
    def self.shown(scene)
      win = PokeAccess.sprite(scene, "fightwindow")
      return [:move, (win.index rescue nil)] if PokeAccess.ivar(scene, :@infovisible) && (win.visible rescue false)
      cmd = PokeAccess.sprite(scene, "commandwindow")
      return [:stages] if PokeAccess.ivar(scene, :@infostatvisible) && (cmd.visible rescue false)
      nil
    end

    # Says the panel as painted, top to bottom; the move's one with the category its picture shows.
    def self.say(scene)
      rows = PokeAccess::PaintCapture.take_laid_out(TAG, :dtex)
      lines = rows.map { |r| r.to_s.split("\n") }.flatten.map { |l| PokeAccess.clean(l) }.reject { |l| l.empty? }
      kind = shown(scene)
      return if kind.nil? || lines.empty?
      word = kind[0] == :move ? category(scene) : nil
      lines.insert(2, word) if word
      PokeAccess.speak(kind[0] == :move ? PokeAccess.sentences(lines) : lines.join(", "), kind[0] == :stages)
    end

    # The category word of the move under the cursor.
    def self.category(scene)
      win = PokeAccess.sprite(scene, "fightwindow")
      move = (PokeAccess.ivar(win, :@battler) || (win.battler rescue nil)).moves[win.index]
      PokeAccess::MoveInfo.category_word(PokeAccess::MoveInfo.category_of(move))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("realidea") do
  override("PokeAccess::Battle", :foe_change_painted?) { |_mod, _original, _args| true }
  before("PokeBattle_Scene", :pbDamageAnimation, :optional => true) { |s, a| PokeAccess::ReaBattle.hit(s, a[1]) }
  before("PokeBattle_Scene", :pbHPChanged, :optional => true) { |s, a| PokeAccess::ReaBattle.effect(s, a[0], a[1]) }
  after("PokeBattle_Scene", :pbFrameUpdate, :optional => true, :hook_container => true) do |s, _r, _a|
    PokeAccess::ReaBattle.panel(s)
  end
end
