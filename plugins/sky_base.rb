# What La Base de Sky paints differently from stock Essentials with no class of its own, over screens core reads: the
# purple star (Graphics/UI/shiny_ur) for a super shiny, where any other shiny has the red one, the machine rows of the
# Better Move Relearner it ships, the name box of Bezier's NameBox, the picture of a Mystery Gift and the PC's search. A
# game on an earlier release of the base (Revival) lacks the star, the tags, the gift's own function and the search.
module PokeAccess
  module SkyBase
    # The word the relearner paints for each machine tag, before the game's translation.
    MACHINE_WORDS = { :TM => "MT", :HM => "MO" }

    # The speaker NameBox.load wrote in the window it shows beside every message until NameBox.dispose, as any name box
    # says it (PokeAccess.speaker_name), or nil.
    def self.speaker
      box = PokeAccess.const_at("NameBox")
      win = box ? PokeAccess.ivar(box, :@namebox) : nil
      win.nil? || (win.disposed? rescue true) ? nil : PokeAccess.speaker_name((win.text rescue nil))
    end

    # What the picture of a Mystery Gift received ([id, kind, content, name, password], kind 0 for a Pokemon, else how
    # many of an item) shows, which no message names; a profile whose copy names it answers nil.
    def self.gift_shown(gift)
      return PokeAccess::Data.item_name(gift[2]).to_s unless gift[1] == 0
      pk = gift[2]
      return PokeAccess::Party.egg_word(pk) if PokeAccess::Summary.egg?(pk)
      name = PokeAccess::Data.species_name(pk.species).to_s
      PokeAccess::Party.shiny?(pk) ? "#{name}, #{PokeAccess::Party.shiny_word(pk)}" : name
    end
  end

  # The PC's search by name, which jumps to the box chosen and fades every Pokemon there that does not match: after the
  # jump, the box's name and the ones left bright, with their row and column, are said.
  module SkyPCSearch
    def self.start(scene)
      @scene = scene
      @jumped = false
    end

    def self.stop
      @scene = nil
    end

    def self.jumped
      @jumped = true if @scene
    end

    # From the frame poller: the frames of the fade run pbWait, so they pass here.
    def self.poll
      return if @scene.nil? || !@jumped
      @jumped = false
      storage = PokeAccess.ivar(@scene, :@storage)
      box = PokeAccess.sprite(@scene, "box")
      return unless storage && box
      cur = storage.currentBox
      bright = []
      storage.maxPokemon(cur).times do |i|
        pk = storage[cur, i]
        bright.push([i, pk]) if pk && box.getPokemon(i).opacity >= 255
      end
      PokeAccess.speak(hits_text((storage[cur].name rescue nil), bright), false) unless bright.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The box, then each match with its row and column.
    def self.hits_text(box_name, hits)
      cols = PokeAccess::Party.box_columns
      list = hits.map { |i, pk| "#{pk.name}#{PokeAccess::I18n.t(:pc_pos, :row => i / cols + 1, :col => i % cols + 1)}" }
      line = PokeAccess::I18n.t(:pc_search_hits, :list => list.join("; "))
      box_name.to_s.empty? ? line : "#{PokeAccess.clean(box_name.to_s)}. #{line}"
    end
  end
end

# The word for the star says which of the two is painted.
PokeAccess::Hooks.override(PokeAccess::Party, :shiny_word, :tag => "sky_base") do |_mod, original, args|
  (args[0].super_shiny? rescue false) ? PokeAccess::I18n.t(:pk_super_shiny) : original.call
end

# The battle box draws the same purple star beside a super shiny's name.
PokeAccess::Battle.icon_mark(/\Ashiny_ur\z/i, :pk_super_shiny)

# The relearner paints a machine row's :TM and :HM tags as the words its _INTL gives "MT" and "MO"; said the same way,
# so an English build says what it paints.
PokeAccess::Hooks.override(PokeAccess::UIV21, :entry_label, :tag => "sky_base") do |_mod, original, args|
  word = PokeAccess::SkyBase::MACHINE_WORDS[(args[0][1] rescue nil)]
  word ? PokeAccess.clean((_INTL(word) rescue word).to_s) : original.call
end

# That name leads each message said.
PokeAccess.message_speakers.push(lambda { PokeAccess::SkyBase.speaker })

# A Mystery Gift comes down the screen (pbReceiveGiftAnimation(gift, trainer, ...)) before its message.
PokeAccess::Hooks.wrap_kernel("pbReceiveGiftAnimation", "sky_base_gift", :before) do |args, _r|
  shown = PokeAccess::SkyBase.gift_shown(args[0]).to_s
  PokeAccess.speak(shown, false) unless shown.empty?
end

PokeAccess::Hooks.around_hook("PokemonStorageScene", :pbSearch, :optional => true) do |scene, nxt, _a|
  PokeAccess::SkyPCSearch.start(scene)
  begin
    nxt.call
  ensure
    PokeAccess::SkyPCSearch.stop
  end
end
PokeAccess::Hooks.around_hook("PokemonStorageScene", :pbJumpToBox, :optional => true) do |_scene, nxt, _a|
  ret = nxt.call
  PokeAccess::SkyPCSearch.jumped
  ret
end
PokeAccess::Frame.each_pulse { PokeAccess::SkyPCSearch.poll }
