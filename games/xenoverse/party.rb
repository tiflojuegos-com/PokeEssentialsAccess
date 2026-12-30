module PokeAccess
  # The party's command list (0222_NewParty): a column of sprites ("cmd0"...) over the commands pbShowCommands gets,
  # with the cursor at @index, not a command window.
  module XenoverseParty
    # Runs the command list: T goes on with the Pokemon it is painted over and Ctrl+T says its question and the command
    # focused, as in every party (Info.asked_over).
    def self.commands(scene, args)
      previous = @modal
      @modal = { :scene => scene, :commands => args[1] }
      PokeAccess::Info.kept do
        PokeAccess::Info.set_info(:pokemon, args[4]) if args[4]
        PokeAccess::Info.asked_over(PokeAccess.clean(args[0].to_s)) { yield }
      end
    ensure
      current = @modal
      @modal = previous
      PokeAccess::Cursor.reset(current, :xenoverse_party_command) if current
    end

    # The word painted beside the key that ends a choice of several Pokemon.
    def self.confirm_word(scene)
      PokeAccess::XenoversePainted.of_sprite(PokeAccess.sprite(scene, "confirm")).first
    end

    # Says, as a choice of several opens, the key pictured beside its Confirm, which no slot stands for.
    def self.several(scene)
      hint = PokeAccess::XenoversePainted.hint([[confirm_word(scene), :a, "Z"]])
      PokeAccess.speak(hint, false) if PokeAccess::Verbosity.hints?
    end

    # Whether a Pokemon wears the Retro mark: one of the Retrodex's species (RETRODEX), which an egg hides.
    def self.retro?(pk)
      return false if pk.nil? || PokeAccess::Summary.egg?(pk) || !defined?(::RETRODEX)
      ::RETRODEX.include?(pk.species)
    end

    # The form mark the summary draws for a starter or Sabolt: its Terrestrial, Xenoverse or Astro form, or nil.
    def self.form_mark(pk)
      own = [:SHYLEON, :TRISHOUT, :SHULONG, :SABOLT].find { |name| (PBSpecies.const_get(name) rescue nil) == pk.species }
      return nil unless own && (1..3).include?(pk.form) && !(own == :SABOLT && pk.form == 3)
      PokeAccess::I18n.t("xenoverse_form_#{pk.form}".to_sym)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Says the command under the cursor.
    def self.poll(scene)
      modal = @modal
      return unless modal && modal[:scene].equal?(scene)
      commands = modal[:commands]
      index = PokeAccess.ivar(scene, :@index)
      sprites = PokeAccess.ivar(scene, :@cmds)
      return unless commands.is_a?(Array) && index.is_a?(Integer) && index >= 0 && index < commands.length
      sprite = sprites.is_a?(Hash) ? sprites["cmd#{index}"] : nil
      return unless sprite && !(sprite.disposed? rescue false)
      text = PokeAccess.clean(commands[index].to_s)
      return if text.empty?
      PokeAccess::Cursor.announce(modal, :xenoverse_party_command, [index, text], true, false) do
        PokeAccess::Info.option(text)
        text
      end
    end
  end
end

PokeAccess::Game.define("xenoverse") do
  ["PokemonScreen_Scene", "OnlinePartySelection"].each do |screen|
    around(screen, :pbShowCommands) do |scene, original, args|
      PokeAccess::XenoverseParty.commands(scene, args) { original.call }
    end
    after(screen, :updateCmds, :hook_container => true) do |scene, _result, _args|
      PokeAccess::XenoverseParty.poll(scene)
    end
  end
  after("PokemonScreen_Scene", :pbStartScene) { |scene, _r, args| PokeAccess::XenoverseParty.several(scene) if args[3] }
  # With as many chosen as asked for, the cursor leaves the panels for a place with no sprite, where C confirms.
  override("PokeAccess::Party", :party_button) do |_mod, original, args|
    original.call || (PokeAccess::XenoverseParty.confirm_word(args[0]) if args[1] == 6)
  end
  # The panel keeps its status icon under the word a machine or a choice of several writes over its HP.
  override("PokeAccess::Party", :member_line) do |_mod, original, args|
    args[1] = { :status_always => true }.merge!(args[1] || {})
    original.call
  end
  # The panel draws the star of a shiny member.
  override("PokeAccess::Party", :shiny_drawn?) { |_mod, _original, _args| true }
  override("PokeAccess::Party", :panel_marks) do |_mod, original, args|
    PokeAccess::XenoverseParty.retro?(args[0]) ? original.call.dup.push(PokeAccess::I18n.t(:xenoverse_retro)) : original.call
  end
end
