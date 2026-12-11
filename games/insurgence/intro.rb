module PokeAccess
  # Insurgence's opening cards (IntroEventScene#openPic, 063_Scene_Intro.rb), intro0 and intro1 in Graphics/Titles,
  # whose text is only in the picture; each card's transcription is said, queued, as it fades in.
  module InsurgenceIntro
    CARDS = { "intro0" => :ins_intro0, "intro1" => :ins_intro1 }

    HAIR_CAPTIONS = [:ins_appearance_blond, :ins_appearance_purple, :ins_appearance_brown]

    # Gen-6 Insurgence shows these choices in a command window while the
    # interpreter is still on Show Choices. Describe its rows for speech.
    def self.appearance_row(win)
      return unless $game_map && $game_map.map_id == 79 && defined?(Window_CommandPokemonEx)
      return unless win.is_a?(Window_CommandPokemonEx)
      commands = PokeAccess.ivar(win, :@commands)
      index = win.index
      return unless commands == ['Left', 'Middle', 'Right'] && index.is_a?(Integer) && index >= 0 && index < commands.length
      interpreter = $game_system && $game_system.map_interpreter
      return unless interpreter && interpreter.running? && PokeAccess.ivar(interpreter, :@event_id) == 15
      ids = PokeAccess::Appearance.directional_choice_ids(interpreter)
      return unless ids == [2, 0, 4] || ids == [3, 1, 5]
      caption = PokeAccess::I18n.t(HAIR_CAPTIONS[index])
      "#{commands[index]}, #{PokeAccess::Appearance.description(ids[index], false)}, #{caption}"
    end

    # The transcription key of the card openPic is about to show, or nil for a picture with none.
    def self.card_key(scene)
      pics = PokeAccess.ivar(scene, :@pics)
      i = PokeAccess.ivar(scene, :@index)
      return nil unless pics.is_a?(Array) && i
      CARDS[pics[i.to_i].to_s]
    end
  end
end

PokeAccess::Game.define("insurgence") do
  # The load screen's FontInstaller.install offers to copy the fonts to Windows and restart through Game.exe, which the
  # mod does not run in; mkxp-z already draws with the game's Fonts folder, so the install is a no-op.
  override("FontInstaller", :install) { |_m, _original, _a| nil }

  override(PokeAccess::Menus, :focused_text) do |_menus, original, args|
    PokeAccess::InsurgenceIntro.appearance_row(args[0]) || original.call
  end

  before("IntroEventScene", :openPic, :optional => true) do |s, _a|
    k = PokeAccess::InsurgenceIntro.card_key(s)
    PokeAccess.speak(PokeAccess::I18n.t(k), false) if k
  end
end
