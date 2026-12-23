module PokeAccess
  # The online lobby (0254_OnlineBattles, OnlineLobby): the list of players waiting (@selectionIndex) and, to its right,
  # five buttons (@buttonSelectionIndex), with the server's running message, the avatar picker, the settings, and the
  # team picker of a battle (OnlinePartySelection), whose panels are numbered in the order they are chosen.
  module XenoverseOnline
    BUTTONS = [nil, "Battle", "Trade", "Settings", "Leave"]
    # The settings' buttons, each label with the note the message window shows for it.
    SETTINGS = [["Battle Background", "Pick a battle background for your battles."],
                ["Battle Music", "Pick a battle BGM for your battles."],
                ["Save Rental Team", "Creates a rental team using your current party."],
                ["Pick Rental Team", "Set the code for the Rental Team you wish to use."],
                ["Use Rental Team", "Using Rental Team: {1}"]]
    RENTAL_CODE = "Your Rental code is: {1}\nCAREFUL! You won't see this again, so write it down!"
    BACKGROUND = /\/Battlebg([^\/]+)\z/
    # The picture beside a player => the word for their state.
    STATES = { "waiting" => :xenoverse_lobby_waiting, "matchmaking" => :xenoverse_lobby_matchmaking,
               "matched" => :xenoverse_lobby_matched, "trading" => :xenoverse_lobby_trading,
               "blocked" => :xenoverse_lobby_blocked }

    # Says the player under the list's selector: ID, name and state.
    def self.player(lobby)
      list = PokeAccess.ivar(lobby, :@playerList)
      index = PokeAccess.ivar(lobby, :@selectionIndex)
      return say(PokeAccess::I18n.t(:xenoverse_lobby_empty)) unless list.is_a?(Array) && !list.empty?
      row = list[index.to_i]
      return unless row
      key = STATES[row[3].to_s]
      vars = { :id => format("%05d", row[0].to_i), :name => row[1], :status => key ? PokeAccess::I18n.t(key) : row[3] }
      say(PokeAccess::Verbosity.list_entry(PokeAccess::I18n.t(:xenoverse_lobby_player, vars), index.to_i + 1, list.length))
    end

    # Says the button the cursor stands on.
    def self.button(lobby)
      index = PokeAccess.ivar(lobby, :@buttonSelectionIndex)
      return unless index.is_a?(Integer) && index >= 0 && index < BUTTONS.length
      label = BUTTONS[index] ? _INTL(BUTTONS[index]) : PokeAccess::I18n.t(:xenoverse_lobby_avatar)
      say(PokeAccess::Verbosity.list_entry(label, index + 1, BUTTONS.length))
    end

    # Says the status bar's line as the lobby comes back to its list, then where the cursor stands, and the first time
    # how to move about and the key pictured under the list.
    def self.status(lobby, text)
      PokeAccess.speak_clean(text.to_s, false)
      @queued = true
      place(lobby)
      first = !@greeted.equal?(lobby)
      @greeted = lobby
      PokeAccess.speak(PokeAccess::I18n.t(:xenoverse_lobby_help, :key => "F5"), false) if first && PokeAccess::Verbosity.hints?
    ensure
      @queued = nil
    end

    # Says where the cursor stands: a button, or the player in the list.
    def self.place(lobby)
      PokeAccess.ivar(lobby, :@buttonSelectionEnabled) ? button(lobby) : player(lobby)
    end

    # Runs a frame of the open lobby (CableClub.handle_enlist), then says where the cursor stands if a question, a message
    # or the settings came over it and left it there.
    def self.enlisted
      result = yield
      club = PokeAccess.const_at("CableClub")
      if @covered && @greeted && PokeAccess.ivar(club, :@state) == :enlisted && !PokeAccess.ivar(club, :@closeOnline)
        place(@greeted)
      end
      result
    end

    # Forgets the lobby as it closes.
    def self.left
      @greeted = nil
    end

    # Notes, before the list is painted, whether it is a new one that F5 brought and not the same one scrolled.
    def self.listing(lobby, list)
      old = PokeAccess.ivar(lobby, :@playerList)
      @refreshed = !list.equal?(old) && old.is_a?(Array) && !PokeAccess.ivar(lobby, :@buttonSelectionEnabled)
    end

    # Says the row under the selector once a refreshed list is painted, but for the lobby's first, which status follows.
    def self.listed(lobby)
      player(lobby) if @refreshed && @greeted.equal?(lobby)
      @refreshed = nil
    end

    # Says a line of the lobby and leaves it to the info key.
    def self.say(text)
      @covered = false
      PokeAccess::Info.set_info(:text, text)
      PokeAccess.speak(text, !@queued)
    end

    # Says the server's message, queued, when it is not the one the lobby already shows (@lastServerMessage).
    def self.server(lobby, text)
      line = PokeAccess.clean(text.to_s)
      return if line.empty? || text == PokeAccess.ivar(lobby, :@lastServerMessage)
      PokeAccess.speak(line, false)
    end

    # Runs the settings, whose buttons and pictures the message window and the bitmaps loaded meanwhile tell.
    def self.settings
      @settings, @background = true, nil
      yield
    ensure
      @settings, @background, @setting, @picking = nil, nil, nil, nil
      @covered = true
    end

    # Notes that a message comes over the lobby. In the settings, says a setting's label ahead of the note about to show for
    # it, and spells the rental code, shown only once.
    def self.message(text)
      @covered = true
      return unless @settings
      row = setting(text)
      if row
        label = PokeAccess::Verbosity.list_entry(_INTL(SETTINGS[row][0]), row + 1, SETTINGS.length)
        @setting = PokeAccess.sentences([label, PokeAccess.clean(text)])
        PokeAccess::Info.set_info(:text, @setting)
        return PokeAccess.speak(label, true)
      end
      code = rental_code(text)
      PokeAccess.after_next_line(PokeAccess::I18n.t(:xenoverse_spelled, :text => code.split("").join(", "))) if code
    end

    # Says the setting under the cursor again as what was opened from it closes without showing its note anew.
    def self.setting_again
      say(@setting) if @settings && @setting
    end

    # The place of the setting a note belongs to, or nil.
    def self.setting(text)
      SETTINGS.index { |_label, note| %w[Yes No].any? { |word| _INTL(note, _INTL(word)) == text } }
    end

    # The code a message hands over as the player's rental team, or nil.
    def self.rental_code(text)
      before, after = _INTL(RENTAL_CODE, "\001").split("\001")
      return nil unless after && text.index(before) == 0 && text[-after.length, after.length] == after
      text[before.length, text.length - before.length - after.length]
    end

    # Notes the battle background a settings bitmap shows, and says it when it is not the first, which waits hidden.
    def self.background_loaded(path)
      name = @settings ? path.to_s[BACKGROUND, 1] : nil
      return unless name
      first, @background = @background.nil?, name
      background unless first
    end

    # Says the background once its picture fades in over the settings, and its setting as it fades out, both told by that
    # fade's own easing from those of the buttons and of a rental team's screen.
    def self.fading(args)
      return unless @settings && @background && args[1, 2] == [10, :ease_in_cubic]
      @picking = args[0] == 255
      @picking ? background : setting_again
    end

    # Says the background again, once the player does not take the one in sight and goes on choosing.
    def self.background_kept(chosen)
      background if @picking && chosen != 0
    end

    # Says the background on screen: its picture's name and its place among those the player can pick.
    def self.background
      list = PokeAccess.const_at("CableClub").getOnlineBattleBackList
      index = list.index(@background)
      say(PokeAccess::I18n.t(:list_entry, :name => @background, :n => index + 1, :tot => list.length)) if index
    end

    # Says the place of the battle music the settings play, which no text names.
    def self.music(name)
      return unless @settings && name.is_a?(String)
      list = PokeAccess.const_at("CableClub").getOnlineBGMList
      index = list.index(name)
      say(PokeAccess::I18n.t(:list_pos, :i => index + 1, :n => list.length)) if index
    end

    # Runs the avatar picker, whose name and class are painted anew for each avatar.
    def self.avatars
      @avatars = true
      yield
    ensure
      @avatars = nil
    end

    # Says what the avatar picker paints: an avatar's first row on its own, the rest of that frame after it.
    def self.avatar_painted(rows)
      return unless @avatars && rows.is_a?(Array)
      text = PokeAccess.sentences(rows.select { |r| r.is_a?(Array) }.map { |r| PokeAccess.clean(r[0].to_s) })
      return if text.empty?
      frame = (Graphics.frame_count rescue 0)
      PokeAccess.speak(text, frame != @avatar_frame)
      @avatar_frame = frame
    end

    # What a Pokémon's icon tells in the lobby: an egg, else its species.
    def self.icon_name(pokemon)
      PokeAccess::Summary.egg?(pokemon) ? _INTL("Egg") : PokeAccess::Data.species_name(pokemon.species).to_s
    end

    # Says whose team the lobby's top bar shows and its icons, a shiny one's with its mark.
    def self.partner(party)
      return unless party.is_a?(Array) && !party.empty?
      names = party.compact.map do |pk|
        shiny = !PokeAccess::Summary.egg?(pk) && PokeAccess::Party.shiny?(pk)
        shiny ? "#{icon_name(pk)} #{PokeAccess::I18n.t(:pk_shiny)}" : icon_name(pk)
      end
      trainer = PokeAccess.ivar(PokeAccess.const_at("CableClub"), :@partner_name)
      PokeAccess.speak(PokeAccess::I18n.t(:xenoverse_named, :name => trainer, :text => names.join(", ")), false)
    end

    # Says a waiting line once however often its dots are painted, and again after any other line; the message reader is
    # told each painting was said.
    def self.dots(message, frame)
      now = (Graphics.frame_count rescue 0)
      PokeAccess.speak_clean(message, false, :dialogue) unless @dots == message && now - @dots_at < 30
      @dots, @dots_at = message, now
      PokeAccess.say_dialogue_skip(message + "...".slice(0..(frame / 8) % 3) + "\\^")
    end

    # The panel under the team picker's cursor: the Pokémon, its place in the order chosen or, painted where its HP would
    # be, that it cannot enter (@annot), and how many are chosen of those asked for; as it opens, after its title and
    # before the keys it pictures.
    def self.team(scene, opening = nil)
      party = PokeAccess.ivar(scene, :@party)
      index = PokeAccess.ivar(scene, :@selectionIndex)
      chosen = PokeAccess.ivar(scene, :@selected)
      return nil unless party.is_a?(Array) && index.is_a?(Integer) && party[index] && chosen.is_a?(Array)
      place = chosen.index(party[index])
      state = place ? PokeAccess::I18n.t(:xenoverse_team_chosen, :n => place + 1) : nil
      barred = (PokeAccess.ivar(scene, :@statuses)[index] == 2 ? PokeAccess.ivar(scene, :@annot)[index] : nil rescue nil)
      line = [PokeAccess::Party.member_line(party[index], :annotation => barred, :status_always => false), state].compact.join(", ")
      line = PokeAccess::Verbosity.list_entry(line, index + 1, party.length)
      count = PokeAccess::I18n.t(:xenoverse_team_count, :n => chosen.length, :tot => PokeAccess.ivar(scene, :@max_select))
      text = PokeAccess.sentences([line, count])
      [[index, place], opening ? team_opening(scene, text) : text]
    end

    # The team picker's painted title, then the panel, then the keys pictured: Confirm's and the one for the rival's team.
    def self.team_opening(scene, text)
      painted = PokeAccess::XenoversePainted
      title = painted.of_sprite(PokeAccess.sprite(scene, "todo")).first
      confirm = painted.of_sprite(PokeAccess.sprite(scene, "lowerbar")).first
      rival = PokeAccess::I18n.t(:xenoverse_named, :name => "F5", :text => PokeAccess::I18n.t(:xenoverse_team_rival))
      line = painted.with_hint(PokeAccess.sentences([title, text]), [[confirm, :a, "Z"]])
      PokeAccess::Verbosity.with_hint(line, rival)
    end

    # Says the rival's name and team as F5 slides it in, which shows each Pokémon's species.
    def self.rival(scene)
      party = PokeAccess.ivar(scene, :@enemyparty)
      return unless party.is_a?(Array)
      names = party.compact.map { |pk| icon_name(pk) }
      name = PokeAccess.ivar(scene, :@enemyname).to_s
      PokeAccess.speak(PokeAccess::I18n.t(:xenoverse_named, :name => name, :text => names.join(", ")), true)
    end
  end
end

module PokeAccess
  # The waiting lines an online battle writes straight onto its message box ("Waiting for the other player..."), said
  # once each when the wait lasts.
  module XenoverseOnlineWait
    PATIENCE = 40
    LINES = ["Waiting", "Waiting for the other player"]
    @line, @frames = nil, 0

    # Follows a battle while it waits; a wait may hold another.
    def self.during(battle)
      (@waits ||= []).push(battle)
      yield
    ensure
      @waits.pop
      @line, @frames = nil, 0
    end

    # Says the line in the box once it has stood there, whatever its dots.
    def self.poll
      return if @waits.nil? || @waits.empty?
      line = waiting_line(@waits.last)
      @line, @frames = line, 0 unless line == @line
      @frames += 1
      PokeAccess.speak(line, false, :battle) if line && @frames == PATIENCE
    end

    # The box's text without its dots when it is a waiting line, else nil.
    def self.waiting_line(battle)
      sprites = (PokeAccess.ivar(battle, :@scene).sprites rescue nil)
      text = sprites ? (sprites["messagewindow"].text rescue nil).to_s.sub(/\.+\s*\z/, "") : ""
      LINES.any? { |line| text == line || text == _INTL(line) } ? text : nil
    end
  end
end

team = PokeAccess::XenoverseCursorScreen.new(:xenoverse_online_team) do |scene, opening|
  PokeAccess::XenoverseOnline.team(scene, opening)
end
PokeAccess::SceneWatcher.wire("OnlinePartySelection", :run, team)
PokeAccess::Game.define("xenoverse") do
  online = PokeAccess::XenoverseOnline
  after("OnlineLobby", :moveSelector) { |lobby, _r, _a| online.player(lobby) }
  after("OnlineLobby", :enableSelector) { |lobby, _r, _a| online.player(lobby) }
  after("OnlineLobby", :buttonSelection) { |lobby, _r, _a| online.button(lobby) }
  after("OnlineLobby", :setButtonSelection) { |lobby, _r, args| online.button(lobby) if args[0] }
  before("OnlineLobby", :updateServerMessage) { |lobby, args| online.server(lobby, args[0]) }
  after("OnlineLobby", :updateStatus) { |lobby, _r, args| online.status(lobby, args[0]) }
  before("OnlineLobby", :pbDisplayAvaiblePlayerList) { |lobby, args| online.listing(lobby, args[0]) }
  after("OnlineLobby", :pbDisplayAvaiblePlayerList) { |lobby, _r, _a| online.listed(lobby) }
  after("OnlineLobby", :displayParty) { |_lobby, _r, args| online.partner(args[0]) }
  around("OnlineLobby", :openSettings) { |_lobby, original, _args| online.settings { original.call } }
  kernel("pbMessageDisplay", :before) { |args, _r| online.message(args[1]) }
  kernel("pbBitmap", :after) { |args, _r| online.background_loaded(args[0]) }
  kernel("pbBGMPlay", :before) { |args, _r| online.music(args[0]) }
  before("EAMSprite", :fade) { |_sprite, args| online.fading(args) }
  kernel("pbMessage", :after) { |_args, _r| online.setting_again }
  kernel("pbEnterText", :after) { |_args, text| online.setting_again if text.to_s.empty? }
  override("CableClub", :handle_enlist) { |_club, original, _args| online.enlisted { original.call } }
  override("CableClub", :pbMessageDisplayDots) do |_club, original, args|
    online.dots(args[1], args[2])
    original.call
  end
  around("OnlineLobby", :pbAvatarSelectionScreen) { |_lobby, original, _args| online.avatars { original.call } }
  kernel("pbDrawTextPositions", :after) { |args, _r| online.avatar_painted(args[1]) }
  clear_info_on("OnlineLobby", :dispose)
  after("OnlineLobby", :dispose) { |_lobby, _r, _a| online.left }
  before("OnlinePartySelection", :moveParties) { |scene, args| args[0] ? online.rival(scene) : team.again }
  # The panel again once its commands, what they opened or a question over it is done with.
  after("OnlinePartySelection", :updateStatuses) { |_scene, _r, _a| team.again }
  after("OnlinePartySelection", :pbDisplay, :hook_container => true) { |_scene, _r, _a| team.again }
  after("OnlinePartySelection", :pbShowCommands, :hook_container => true) { |_scene, chosen, _a| team.again if chosen == -1 }
  kernel("pbShowCommands", :after) do |_args, chosen|
    team.again unless chosen == 0
    online.background_kept(chosen)
  end

  wait = PokeAccess::XenoverseOnlineWait
  [:pbAwaitReadiness, :pbSwitchInBetween, :pbDefaultChooseEnemyCommand].each do |meth|
    around("PokeBattle_CableClub", meth) { |battle, original, _args| wait.during(battle) { original.call } }
  end
  poll_each_frame { wait.poll }
end
