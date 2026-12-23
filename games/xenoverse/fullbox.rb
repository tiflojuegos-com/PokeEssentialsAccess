module PokeAccess
  # The game's message box (0190_Advanced_Fullbox, the fbText of its events): Fullbox.makeSprite gets the rows already
  # resolved, just before the box shows them; who speaks is told by the names on the portraits lit.
  module XenoverseFullbox
    # The names on the visible, active portraits, as a list where several speak at once, "?" names as unknown; empty with
    # none.
    def self.speaker
      return '' unless $fullbox_mugshots.is_a?(Hash)
      names = []
      $fullbox_mugshots.values.flatten.each do |wrapper|
        box = PokeAccess.ivar(wrapper, :@mugname)
        next unless box && box.respond_to?(:visible) && box.respond_to?(:active) && box.respond_to?(:name)
        next unless box.visible && box.active
        name = box.name.to_s.strip
        next if name.empty?
        name = name =~ /\A\?+\z/ ? PokeAccess::I18n.t(:msg_speaker_unknown) : PokeAccess.clean(name)
        names.push(name) unless name.empty?
      end
      PokeAccess::Routes::Text.and_list(names.uniq)
    end

    # Says the box's two rows as dialogue, after its speaker.
    def self.read(args)
      rows = args[0, 2].select { |text| text.is_a?(String) && !text.strip.empty? }
      text = PokeAccess.clean(rows.join(' '))
      return if text.empty?
      name = speaker
      PokeAccess.say_dialogue(name.empty? ? text : PokeAccess::I18n.t(:xenoverse_named, :name => name, :text => text))
    end
  end

  # The box's choices (0191_Advanced_Choice): the constructor keeps only the drawn sprites, so their text is kept before
  # the loop; the cursor is @cursor.
  module XenoverseFullboxChoice
    # Keeps the text of each choice the constructor gets.
    def self.prepare(scene, args)
      @scene = scene
      entries = args[0]
      @labels = entries.is_a?(Array) ? entries.map do |entry|
        text = entry.respond_to?(:text) ? entry.text : nil
        text.is_a?(String) ? PokeAccess.clean(text) : nil
      end : []
      PokeAccess::Cursor.reset(scene, :xenoverse_fullbox_choice)
    end

    # Says the choice under the cursor.
    def self.read(scene)
      return unless @scene.equal?(scene)
      index = PokeAccess.ivar(scene, :@cursor)
      return unless index.is_a?(Integer) && index >= 0 && index < @labels.length
      label = @labels[index]
      return if label.nil? || label.empty?
      PokeAccess::Cursor.announce(scene, :xenoverse_fullbox_choice, [index, label], true, false) do
        PokeAccess::Info.set_info(:text, label, label)
        label
      end
    end

    # Forgets the choices once one is taken or the box goes.
    def self.close(scene)
      return unless @scene.equal?(scene)
      @scene, @labels = nil, []
      PokeAccess::Info.clear_text
    end
  end
end

PokeAccess::Hooks.wrap_singleton("Fullbox", :makeSprite, 'xenoverse_fullbox', :before) do |args, _result|
  PokeAccess::XenoverseFullbox.read(args)
end

PokeAccess::Game.define("xenoverse") do
  before("Fullbox_Choice", :initialize) { |scene, args| PokeAccess::XenoverseFullboxChoice.prepare(scene, args) }
  before("Fullbox_Choice", :loop) { |scene, _args| PokeAccess::XenoverseFullboxChoice.read(scene) }
  after("Fullbox_Choice", :setSelection) { |scene, _result, _args| PokeAccess::XenoverseFullboxChoice.read(scene) }
  before("Fullbox_Choice", :select) { |scene, _args| PokeAccess::XenoverseFullboxChoice.close(scene) }
  before("Fullbox_Choice", :dispose) { |scene, _args| PokeAccess::XenoverseFullboxChoice.close(scene) }
end
