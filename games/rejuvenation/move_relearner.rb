module PokeAccess
  # Rejuvenation's move relearner (MoveRelearnerScene, read by core's MoveRelearnerGen6), whose pages list the TM,
  # tutor, natural and egg moves: the page's label it paints above the list follows the Pokemon's line, with the page's
  # place where left and right turn it, and a page with no moves says the message it paints in the description's place.
  # The page is said again when the portable relearner's questions, asked over it, leave it as it was. As it closes, the
  # info key goes back to what it read before, the party's Pokemon.
  module RejuvRelearner
    # The Pokemon's line with the page's painted label after it.
    def self.head(scene, base)
      label = PokeAccess.clean(PokeAccess.ivar(scene, :@label).to_s)
      return base if label.empty?
      [base, [label, page_place(scene)].compact.join(", ")].compact.join(". ")
    end

    # The page's place among the ones the arrows turn, while positions are said; nil for the relearner's single page,
    # where they do nothing.
    def self.page_place(scene)
      pages = PokeAccess.ivar(scene, :@pages)
      return nil unless pages.is_a?(Array) && pages.length > 1 && PokeAccess::Verbosity.keep?(:positions, :medium)
      at = pages.index(PokeAccess.ivar(scene, :@page))
      at && PokeAccess::I18n.t(:pdx_list_page, :n => at + 1, :tot => pages.length)
    end

    # Runs what confirming on a page does, and says the page again, queued, when it asked its questions and picked no
    # move (the game's -1) without drawing the list anew.
    def self.confirming(scene)
      scene.instance_variable_set(:@access_rj_drawn, false)
      picked = yield
      if picked.is_a?(Array) && picked[1] == -1 && !PokeAccess.ivar(scene, :@access_rj_drawn)
        PokeAccess::Menus.queue_next_read(scene)
        PokeAccess::MoveRelearnerGen6.detail(scene)
      end
      picked
    end

    # Says a page with no moves by its painted message, led by the Pokemon's line as a move is, and keeps it for the
    # info key; false on a page with moves, left to the move's detail.
    def self.empty_page(scene)
      moves = PokeAccess.ivar(scene, :@moves)
      err = PokeAccess.clean(PokeAccess.ivar(scene, :@error).to_s)
      return false unless moves.is_a?(Array) && moves.empty? && !err.empty?
      PokeAccess::Info.set_info(:text, err)
      PokeAccess.speak(PokeAccess::MoveList.led(scene, err), !PokeAccess::Menus.read_queued?(scene))
      true
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  around("MoveRelearnerScreen", :pbStartScreen, :optional => true) { |_screen, nxt, _a| PokeAccess::Info.kept { nxt.call } }

  before("MoveRelearnerScene", :pbDrawMoveList, :optional => true) do |scene, _a|
    scene.instance_variable_set(:@access_rj_drawn, true)
  end

  around("MoveRelearnerScene", :handleRelearnerSelection, :optional => true) do |scene, nxt, _a|
    PokeAccess::RejuvRelearner.confirming(scene) { nxt.call }
  end

  override("PokeAccess::MoveList", :pokemon_head) do |_mod, original, args|
    PokeAccess::RejuvRelearner.head(args[0], original.call)
  end

  override("PokeAccess::MoveRelearnerGen6", :detail) do |_mod, original, args|
    PokeAccess::RejuvRelearner.empty_page(args[0]) ? nil : original.call
  end
end
