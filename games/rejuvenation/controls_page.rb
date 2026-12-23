module PokeAccess
  # Rejuvenation's controls screen (DefaultControlsScene): the game's own reader words a page line by line, but says
  # only its heading, and its Ctrl with up and down moves a cursor it never sets. The rest of the page is said behind
  # the heading and the cursor starts on it, on each page turned to. It opens over the battle's menus, the party and the
  # boxes, whose info key it gives back.
  module RejuvControls
    # The page's lines as the game's reader words them, the heading first.
    def self.lines(scene)
      texts = PokeAccess.ivar(scene, :@texts)
      return [] unless texts.is_a?(Array)
      out = []
      texts.each_index do |i|
        point(scene, i)
        PokeAccess::OwnVoiceRV.heard { scene.send(:ttsCurrentLine) }.each { |l| out.push(PokeAccess.clean(l)) }
      end
      out.reject { |l| l.empty? }
    ensure
      point(scene, 0)
    end

    # The cursor its keys move and the one its reader follows.
    CURSORS = [:@index, :@ttsIndex]

    # Puts both cursors on a line.
    def self.point(scene, i)
      CURSORS.each { |iv| scene.instance_variable_set(iv, i) }
    end

    # Says the page just drawn behind its heading, and keeps it whole for the info key.
    def self.page(scene)
      all = lines(scene)
      return if all.empty?
      PokeAccess::Info.set_info(:text, PokeAccess.sentences(all))
      PokeAccess.speak(PokeAccess.sentences(all[1..-1]), false)
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  around("DefaultControlsScene", :pbRender, :optional => true) { |_scene, nxt, _a| PokeAccess::Info.kept { nxt.call } }

  around("DefaultControlsScene", :drawPage, :optional => true) do |scene, nxt, _a|
    PokeAccess::RejuvControls.point(scene, 0)
    ret = nxt.call
    PokeAccess::RejuvControls.page(scene)
    ret
  end

  before("DefaultControlsScene", :ttsCurrentLine, :optional => true) do |scene, _a|
    PokeAccess::RejuvControls.point(scene, PokeAccess.ivar_i(scene, :@index))
  end
end
