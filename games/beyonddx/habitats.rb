module PokeAccess
  # Beyond DX's Habitat List (0223_Habitat List.rb), opened with Input::F5 from the Pokedex list once a habitat is
  # recorded: the list of visited places (Window_HabitatList), each row a place's name beside a coloured box per kind of
  # encounter with a ball in it once all its species are seen or caught, and a stamp once the place is complete; and a
  # place's pages (HabitatDetailScene), one per kind, its species as icons that show only once seen.
  module BeyondHabitats
    # The spoken name of each kind of encounter, whose box or tab icon is a picture (the cave kind draws the grass ones).
    KINDS = { :grass => :bdx_hab_grass, :place => :bdx_hab_place, :surf => :bdx_hab_surf, :fish => :bdx_hab_fish }

    # The order the kinds are drawn in, where the game's HabitatConfig is missing.
    ORDER = [:grass, :place, :surf, :fish]

    # The kinds a habitat's encounters hold, in the order the game draws them.
    def self.kinds(encounters)
      order = defined?(::HabitatConfig::TypeOrder) ? ::HabitatConfig::TypeOrder : ORDER
      order.select { |k| encounters.respond_to?(:key?) && encounters.key?(k) }
    end

    # What a kind's ball shows: new (the alert ball), all caught, all seen, or no ball yet.
    def self.state(enc)
      return PokeAccess::I18n.t(:bdx_hab_new) if enc[:alert]
      return PokeAccess::I18n.t(:bdx_hab_all_caught) if enc[:owned]
      return PokeAccess::I18n.t(:bdx_hab_all_seen) if enc[:seen]
      PokeAccess::I18n.t(:bdx_hab_none)
    end

    # A place's name as the game paints it.
    def self.place_name(map_id)
      PokeAccess.clean(pbGetMessage(MessageTypes::MapNames, map_id).to_s)
    end

    # A list row: the place, each kind's box with its ball, and the stamp of a completed place.
    def self.row(win, i)
      cmd = (PokeAccess.ivar(win, :@commands) || [])[i]
      return nil unless cmd.is_a?(Array)
      encs = cmd[2] || {}
      parts = [place_name(cmd[1])]
      kinds(encs).each do |k|
        parts.push(PokeAccess::I18n.t(:bdx_hab_kind, :kind => PokeAccess::I18n.t(KINDS[k]), :state => state(encs[k])))
      end
      parts.push(PokeAccess::I18n.t(:bdx_hab_complete)) if cmd[3]
      text = parts.join(", ")
      PokeAccess::Info.set_info(:text, text, text)
      text
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The list's opening: the title it paints, queued ahead of the focused row.
    def self.title(rows)
      lines = PokeAccess::PaintCapture.lines(rows)
      PokeAccess.speak(lines.join(", "), false) unless lines.empty?
    end

    # The detail scene is opening: its first page is said queued.
    def self.opening(scene)
      scene.instance_variable_set(:@access_bdx_open, true)
    end

    # A page drawPage drew: the place and the kind's label as painted, the page among the kind tabs, its species as
    # their icons show them, and the stamp; queued on opening, cutting in afterwards. The info key keeps it.
    def self.page(scene)
      habitat = PokeAccess.ivar(scene, :@habitat)
      enc = PokeAccess.ivar(scene, :@encounter)
      order = PokeAccess.ivar(scene, :@order) || []
      pg = PokeAccess.ivar(scene, :@page).to_i
      return unless habitat && enc && pg >= 0 && pg < order.length
      labels = PokeAccess.ivar(scene, :@labels) || {}
      label = labels[order[pg]] || labels[:place]
      tab = PokeAccess::Verbosity.list_entry(PokeAccess::I18n.t(KINDS[order[pg]] || :bdx_hab_place), pg + 1, order.length)
      parts = [place_name((habitat[:mapIDs] || [])[0]), PokeAccess.clean(label.to_s), tab, species_text(enc[:list] || [])]
      parts.push(stamp(enc))
      text = PokeAccess.sentences(parts.compact.reject { |p| p.to_s.empty? })
      opening = PokeAccess.ivar(scene, :@access_bdx_open)
      scene.instance_variable_set(:@access_bdx_open, false)
      PokeAccess::Info.set_info(:text, text, text)
      PokeAccess.speak(text, !opening)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The species of a page by their panels: a caught or seen one by its name and ball, the rest, whose panels are
    # empty, counted.
    def self.species_text(list)
      shown = []
      hidden = 0
      list.each do |sp|
        if $Trainer.owned[sp]
          shown.push("#{PBSpecies.getName(sp)}, #{PokeAccess::I18n.t(:dex_caught)}")
        elsif $Trainer.seen[sp]
          shown.push("#{PBSpecies.getName(sp)}, #{PokeAccess::I18n.t(:dex_seen)}")
        else
          hidden += 1
        end
      end
      shown.push(PokeAccess::I18n.t(:bdx_hab_unknown, :n => hidden)) if hidden > 0
      shown.join(". ")
    end

    # The stamp the page shows for a kind whose species are all caught or all seen; nil without one.
    def self.stamp(enc)
      return PokeAccess::I18n.t(:bdx_hab_stamp, :state => PokeAccess::I18n.t(:bdx_hab_all_caught)) if enc[:owned]
      return PokeAccess::I18n.t(:bdx_hab_stamp, :state => PokeAccess::I18n.t(:bdx_hab_all_seen)) if enc[:seen]
      nil
    end

    # The Pokedex list's habitat button, a picture shown once a habitat is recorded: its key while key hints are said.
    def self.dex_hint(scene)
      button = PokeAccess.sprite(scene, "habitat_button")
      return nil unless button && (button.visible rescue false) && PokeAccess::Verbosity.hints?
      PokeAccess::I18n.t(:hint_label_key, :label => PokeAccess::I18n.t(:bdx_hab_list),
                                          :key => PokeAccess::KeyHints.key(:bdx_habitats, "F"))
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  on_paint("PokemonHabitatList_Scene", :pbStartScene) { |_scene, rows, _a| PokeAccess::BeyondHabitats.title(rows) }
  screen_reader("Window_HabitatList") { |win, i| PokeAccess::BeyondHabitats.row(win, i) }
  before("HabitatDetailScene", :pbStartScene) { |scene, _a| PokeAccess::BeyondHabitats.opening(scene) }
  after("HabitatDetailScene", :drawPage) { |scene, _r, _a| PokeAccess::BeyondHabitats.page(scene) }
  clear_info_on("HabitatDetailScene")
  clear_info_on("PokemonHabitatList_Scene")
  read_on_open("PokemonPokedex_Scene", :pbStartScene) { |scene| PokeAccess::BeyondHabitats.dex_hint(scene) }
end
