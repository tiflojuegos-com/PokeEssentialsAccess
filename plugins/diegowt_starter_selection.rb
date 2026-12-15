# DiegoWT's Starter Selection in its current release (DiegoWTsStarterSelection, with pbBallAnimation), one Pokemon a ball:
# three closed Poke Balls in a row, the cursor on the middle one after a first key (pbStartChoosing), moved with left and
# right (pbChoosingScene), each opened on accept to ask about its Pokemon with its types (pbChooseBall), then a Yes and No
# of its own (pbConfirm). The request as the balls appear, the ball under the cursor by where it stands, the question as
# the box shows it and the answer under the cursor.
module PokeAccess
  module DiegoWTStarters
    # Where each ball stands, by its number.
    BALLS = { 1 => :dh_starter_ball_left, 2 => :dh_starter_ball_middle, 3 => :dh_starter_ball_right }

    # The text box's line as painted, without its centring and line-break tags.
    def self.box_text(scene)
      box = PokeAccess.sprite(scene, "textbox")
      box ? PokeAccess.clean((box.text rescue "").to_s) : ""
    end

    # The box's request as the balls appear ("Choose a Pokemon."), queued, with the keys while hints are said.
    def self.opened(scene)
      text = box_text(scene)
      hint = PokeAccess::I18n.t(:dh_starter_keys, :key => PokeAccess::KeyHints.key(:c, "C"))
      PokeAccess.speak(PokeAccess::Verbosity.hints? ? PokeAccess.sentences([text, hint]) : text, false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The ball under the cursor, by where it stands and its place, when it changed; the first read queued.
    def self.moved(scene)
      sel = PokeAccess.ivar(scene, :@select)
      return unless BALLS[sel]
      PokeAccess::Cursor.announce(scene, :diegowt_starter_ball, sel, true, false) do
        t = PokeAccess::Verbosity.list_entry(PokeAccess::I18n.t(BALLS[sel]), sel, BALLS.length)
        PokeAccess::Info.set_info(:text, t, t)
        t
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The opened ball's question as the box shows it (its name and types), queued, with the shine only its colours show;
    # the info key keeps the Pokemon.
    def self.asked(scene)
      pk = PokeAccess.ivar(scene, :@pokemon)
      text = box_text(scene)
      text = PokeAccess.sentences([text, PokeAccess::I18n.t(:pk_shiny)]) if pk && PokeAccess::Party.shiny?(pk)
      PokeAccess::Info.set_info(:pokemon, pk, text) if pk
      PokeAccess.speak(text, false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The answers pbChoiceBoxes painted, kept on the scene for the question's own cursor.
    def self.keep_choices(scene, rows)
      texts = rows.map { |r| PokeAccess.clean(r[0]) }.reject { |t| t.empty? }
      scene.instance_variable_set(:@access_diegowt_choices, texts) unless texts.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

# Only over the current release: the older copies Vitro and Dark Horizon keep share the class and its methods' names,
# and their profiles read them.
if PokeAccess::Engine.has?("DiegoWTsStarterSelection#pbBallAnimation")
  PokeAccess::Hooks.before_hook("DiegoWTsStarterSelection", :pbStartChoosing, :optional => true) do |scene, _a|
    PokeAccess::DiegoWTStarters.opened(scene)
  end

  # pbAnimation runs every frame of the choosing loop.
  PokeAccess::Hooks.after_hook("DiegoWTsStarterSelection", :pbAnimation, :optional => true) do |scene, _r, _a|
    PokeAccess::DiegoWTStarters.moved(scene)
  end

  # pbChoiceBoxes(0) paints the Yes and No; pbChoiceBoxes(1) hides them.
  PokeAccess::Hooks.around_hook("DiegoWTsStarterSelection", :pbChoiceBoxes, :optional => true) do |scene, nxt, args|
    ret = nil
    if args[0] == 0
      PokeAccess::DiegoWTStarters.keep_choices(scene, PokeAccess::PaintCapture.sample { ret = nxt.call })
    else
      ret = nxt.call
    end
    ret
  end

  PokeAccess::Hooks.before_hook("DiegoWTsStarterSelection", :pbConfirm, :optional => true) do |scene, _a|
    PokeAccess::DiegoWTStarters.asked(scene)
  end

  # A No puts the cursor back on the ball, said again; hook_container, as the question's loop runs inside.
  PokeAccess::Hooks.after_hook("DiegoWTsStarterSelection", :pbChooseBall, :optional => true, :hook_container => true) do |scene, _r, _a|
    PokeAccess::Cursor.reset(scene, :diegowt_starter_ball) if PokeAccess.ivar(scene, :@endscene) == 0
  end

  PokeAccess::Hooks.clear_info_on("DiegoWTsStarterSelection", :pbCloseScene)

  # The question's own Yes and No, @choicesel over what pbChoiceBoxes painted.
  PokeAccess::SceneWatcher.reader("DiegoWTsStarterSelection", :pbConfirm, :diegowt_starter_yesno, :optional => true) do |scene|
    labels = PokeAccess.ivar(scene, :@access_diegowt_choices) || []
    sel = PokeAccess.ivar_i(scene, :@choicesel)
    sel > 0 && labels[sel - 1] ? [sel, labels[sel - 1]] : nil
  end
end
