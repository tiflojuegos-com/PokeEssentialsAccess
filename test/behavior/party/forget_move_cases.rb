# Shared cases of summary_forget_test and forget_move_gd_test: the summary's move cursor and the move-to-forget loop
# (Summary.move_detail, Summary.forget_loop), which each engine's scene draws and runs alike.
module ForgetMoveCases
  # Defines the shared cases on base, the test class of one engine's pass, over its scene and screen classes. learn is a
  # move to learn as the engine gives it, none its way to say there is none. base answers pika (a Pokemon of several
  # moves and two types), typeless (it with types the data does not know), detail(pk, slot) and draw(scene, pk, slot).
  def self.define(base, scene_class, screen_class, learn, none)
    base.class_eval do
      define_method(:scene_class) { scene_class }
      define_method(:open_screen) { |scene| screen_class.new(scene) }

      test "learning a move says the first move in full, then the move to learn, that one is to be forgotten and the moves" do
        pk = pika
        open_screen(scene_class.new).pbStartForgetScreen([pk], 0, learn)
        assert_equal [[typed(pk, 0), true], [prompt(pk, learn), false]], SpeakCapture.log
      end

      test "the move deleter, with no move to learn, still asks which move to forget" do
        pk = pika
        open_screen(scene_class.new).pbStartForgetScreen([pk], 0, none)
        assert_equal [prompt(pk, nil), false], SpeakCapture.log.last
      end

      test "an Ether's move choice says the moves after its question, and nothing of forgetting" do
        pk = pika
        open_screen(scene_class.new).pbStartChooseMoveScreen([pk], 0, "Restore which move?")
        assert_equal [[typed(pk, 0), true], [PokeAccess::Summary.moves_text(pk), false]], SpeakCapture.log
      end

      test "asked again after a refused HM, says the first move, the one the loop is on again, and keeps it on the info key" do
        pk = pika
        scene = scene_with_picks([[1, 1], [0, 0]])
        screen = open_screen(scene)
        screen.hm_slots = [1]
        screen.pbStartForgetScreen([pk], 0, learn)
        assert_equal PokeAccess::Info.move_info(pk.moves[0]), PokeAccess::Info.info_text
        assert_equal [[detail(pk, 1), true], [landed(prompt(pk, learn), pk), false]], SpeakCapture.log[2..-1]
      end

      test "asked again after B under an Ether's question, says the first move, the one the loop is on again" do
        pk = pika
        open_screen(scene_with_picks([[1, -1], [0, 0]])).pbStartChooseMoveScreen([pk], 0, "Restore which move?")
        assert_equal [landed(PokeAccess::Summary.moves_text(pk), pk), false], SpeakCapture.log.last
      end

      test "a second time the same scene is opened to forget a move is a first time" do
        pk = pika
        scene = scene_class.new
        2.times { open_screen(scene).pbStartForgetScreen([pk], 0, none) }
        assert_equal [prompt(pk, nil), false], SpeakCapture.log.last
      end

      test "says the Pokemon's types before the first detail only" do
        pk = pika
        scene = scene_class.new
        scene.pbStartForgetScene([pk], 0, learn)
        draw(scene, pk, 1)
        assert_equal [[typed(pk, 0), true], [detail(pk, 1), true]], SpeakCapture.log
      end

      test "the move cursor says the Pokemon's types before its first detail each time it opens" do
        pk = pika
        scene = scene_class.new
        scene.pokemon = pk
        2.times do
          scene.pbMoveSelection
          draw(scene, pk, 0)
          draw(scene, pk, 1)
        end
        once = [[typed(pk, 0), true], [detail(pk, 1), true]]
        assert_equal once + once, SpeakCapture.log
      end

      test "a Pokemon whose types the data does not know has its first detail said alone" do
        pk = typeless
        scene_class.new.pbStartForgetScene([pk], 0, learn)
        assert_equal [[detail(pk, 0), true]], SpeakCapture.log
      end

      private

      # A scene whose loop takes these picks: for each time it is asked, the slot browsed to and what it answers.
      define_method(:scene_with_picks) do |picks|
        scene = scene_class.new
        scene.forget_picks = picks
        scene
      end

      # A detail after the types of pk.
      define_method(:typed) do |pk, slot|
        types = PokeAccess::Data.pokemon_types(pk).join(" ")
        PokeAccess.sentences([PokeAccess::I18n.t(:sum_type, :t => types), detail(pk, slot)])
      end

      # The forget prompt for pk: the move to learn (none for nil), that one is to be forgotten, and the moves.
      define_method(:prompt) do |pk, move|
        name = move ? PokeAccess::I18n.t(:sm_learn, :move => PokeAccess::Data.move_name(move)) : nil
        PokeAccess.sentences([name, PokeAccess::I18n.t(:sm_choose_forget), PokeAccess::Summary.moves_text(pk)])
      end

      # A prompt that ends on the first move of pk.
      define_method(:landed) do |text, pk|
        PokeAccess.sentences([text, "#{PokeAccess::I18n.t(:sm_position, :n => 1)}, #{PokeAccess::Summary.move_slot_name(pk, 0)}"])
      end
    end
  end
end
