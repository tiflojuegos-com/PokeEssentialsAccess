module PokeAccess
  # The diagnostic half of Keys (the orchestrator half is input.rb): the spoken status, the diag.txt snapshot and
  # its sections; only the two key polls run per frame.
  module Keys
    # Writes a diagnostic snapshot with Ctrl+Alt+F9, so the real in-game values can be inspected.
    def self.diag_poll
      diag_dump if hotkey?(PokeAccess::Keyboard::VK_F9)
    end

    # Speaks a short status with Ctrl+Alt+F10: the scene, the map and position on the field, the last line spoken
    # and how many hooks never bound.
    def self.spoken_diag_poll
      PokeAccess.speak(spoken_diag, true) if hotkey?(PokeAccess::Keyboard::VK_F10)
    end

    # The spoken diagnostic line (see spoken_diag_poll).
    def self.spoken_diag
      parts = [PokeAccess::I18n.t(:diag_say_scene, :scene => dv { $scene ? $scene.class.to_s.split('::').last : 'nil' })]
      if $game_map && $game_player
        parts.push(PokeAccess::I18n.t(:diag_say_map, :map => dv { PokeAccess::Locator.map_name($game_map.map_id) },
                                                     :x => dv { $game_player.x }, :y => dv { $game_player.y }))
      end
      last = (PokeAccess.last_spoken rescue nil)
      parts.push(PokeAccess::I18n.t(:diag_say_last, :line => last)) if last && !last.to_s.empty?
      miss = (PokeAccess::Hooks.missing.length rescue 0)
      parts.push(PokeAccess::I18n.t(:diag_say_missing, :n => miss)) if miss > 0
      PokeAccess.sentences(parts)
    rescue StandardError => e
      PokeAccess::I18n.t(:diag_error, :err => e.class.to_s)
    end

    # Yields a value for a diagnostics line, returning "ERR(class)" if it raises.
    def self.dv; yield; rescue Exception => e; "ERR(#{e.class})"; end

    # The mod version: the installer's installed.json stamp, else the source tree's version.json, else "?"; read
    # by regex, with no JSON library under Ruby 1.8.7.
    def self.mod_version
      [["#{PokeAccess::Paths::DATA}/installed.json", /"mod_version"\s*:\s*"([^"]+)"/],
       [File.join(PokeAccess::Paths::ROOT, "version.json"), /"version"\s*:\s*"([^"]+)"/]].each do |path, re|
        txt = (File.read(path) rescue nil)
        m = txt ? txt.match(re) : nil
        return m[1] if m
      end
      "?"
    end

    # Caps a diagnostics field at limit characters, marking the cut with "...[cortado]".
    def self.cut(text, limit)
      s = text.to_s
      chars = s.scan(/./m)
      chars.length > limit ? chars[0, limit].join + "...[cortado]" : s
    end

    # The diagnostic sections, in order, all run by the full dump.
    DIAG_ALL = [:diag_perf, :diag_focus, :diag_map, :diag_locator, :diag_pathfinder, :diag_puzzle,
                :diag_surface, :diag_audio3d, :diag_scene, :diag_runtime, :diag_polls]
    # Named subsets for the debug menu (small enough to read off the clipboard).
    DIAG_SECTIONS = {
      :audio  => [:diag_audio3d],
      :events => [:diag_locator, :diag_focus],
      :perf   => [:diag_perf, :diag_polls],
      :map    => [:diag_map, :diag_pathfinder, :diag_puzzle, :diag_surface],
      :scene  => [:diag_scene, :diag_runtime]
    }

    # Registers a profile's diagnostic section, whose block pushes lines onto the output array; it joins the full
    # dump and a debug-menu group.
    def self.register_diag_section(name, group = :scene, &body)
      Declared.word("diag_section #{name} in", group, DIAG_SECTIONS.keys)
      name = name.to_sym
      (@extra_diags ||= {})[name] = body
      DIAG_ALL.push(name) unless DIAG_ALL.include?(name)
      g = DIAG_SECTIONS[group]
      g.push(name) if g && !g.include?(name)
    end

    # The snapshot text for the given sections, each guarded so one failing section never loses the rest.
    def self.diag_build(sections)
      o = ["=== PokeAccess diag #{Time.now} ==="]
      sections.each do |m|
        begin
          extra = @extra_diags && @extra_diags[m]
          extra ? extra.call(o) : send(m, o)
        rescue Exception => e
          o.push("#{m}: ERR #{e.class}: #{e.message}")
        end
      end
      o.join("\n")
    end

    # Appends the full snapshot to diag.txt in the data folder (Paths::DATA) and says whether it was saved; run by
    # Ctrl+Alt+F9 and the debug menu's full-diagnostics item.
    def self.diag_dump
      text = diag_build(DIAG_ALL)
      saved = ((File.open("#{PokeAccess::Paths::DATA}/diag.txt", "a") { |f| f.write(text + "\n\n") }; true) rescue false)
      PokeAccess.speak(diag_spoken_summary(saved), true)
    rescue Exception => e
      (PokeAccess.speak(PokeAccess::I18n.t(:diag_error, :err => e.class.to_s), true) rescue nil)
    end

    # Copies a DIAG_SECTIONS subset to the clipboard for the debug menu, and says whether it was copied.
    def self.diag_section_to_clip(group)
      secs = DIAG_SECTIONS[group]
      return (PokeAccess.speak(PokeAccess::I18n.t(:diag_unknown_section), true) rescue nil) unless secs
      ok = (PokeAccess::Clipboard.set_text(diag_build(secs)) rescue false)
      PokeAccess.speak(PokeAccess::I18n.t(ok ? :diag_copied : :diag_not_copied), true)
    rescue Exception => e
      (PokeAccess.speak(PokeAccess::I18n.t(:diag_error, :err => e.class.to_s), true) rescue nil)
    end

    # The spoken status: only whether the snapshot was written (the detail goes to diag.txt).
    def self.diag_spoken_summary(saved)
      PokeAccess::I18n.t(saved ? :diag_saved : :diag_not_saved)
    end

    # Per-frame hook timings (avg/max ms since the last diag), then resets them.
    def self.diag_perf(o)
      o.push("perf: #{PokeAccess::Perf.report}")
      PokeAccess::Perf.reset
    end

    # The mod version, the engine the mod detected with its capabilities, the speech backend and the timing line.
    def self.diag_engine(o)
      e = PokeAccess::Engine
      o.push("mod: #{dv { mod_version }}")
      o.push("engine: kind=#{dv { e.kind }} version=#{dv { e.version }} fork=#{dv { e.fork.inspect }} caps=[#{dv { visible_caps(e).join(', ') }}]")
      o.push("voice: prism=#{dv { !PokeAccess::PEA_SPEAK.nil? }} ready=#{dv { PokeAccess.speech_ready? }} backend=#{dv { PokeAccess.speech_backend.inspect }} speaking=#{dv { PokeAccess.speaking?.inspect }}")
      diag_timing(o)
    end

    # Every registered capability that answers true, bar the three the engine line states as kind= and fork=, plus
    # the raw globals no capability covers.
    def self.visible_caps(e)
      stated = [:gamedata, :gen6, :sky_fork]
      caps = PokeAccess::Engine::CAPABILITIES.keys.reject { |k| stated.include?(k) }
      out = caps.map { |k| k.to_s }.sort.select { |k| e.has?(k.to_sym) }
      out.push("PokeBattle_Scene") unless PokeAccess.const_at("PokeBattle_Scene").nil?
      out.push("$player") if defined?($player) && $player
      out.push("$Trainer") if defined?($Trainer) && $Trainer
      out
    end

    # The cue-pacing clock beside the engine clocks: uptime_scale is System.uptime units per second (1, or 1000000 on
    # a microsecond mkxp-z build); render_fps is measured between two diags and should sit at frame_rate.
    def self.diag_timing(o)
      now = PokeAccess.clock
      fc = dv { Graphics.frame_count }
      scale = dv { PokeAccess.uptime_scale }
      fps = "n/a"
      if @diag_t0 && fc.is_a?(Numeric) && @diag_fc && (now - @diag_t0) > 0.5
        fps = sprintf("%.1f", (fc - @diag_fc) / (now - @diag_t0))
      end
      o.push("timing: clock=#{sprintf('%.1f', now)}s uptime_scale=#{scale.inspect} render_fps=#{fps} frame_rate=#{dv { Graphics.frame_rate }}")
      @diag_t0 = now
      @diag_fc = fc if fc.is_a?(Numeric)
    end

    # The engine line, focus, scene state, hook health, failures logged and swallowed, plugins and config. fn_absent
    # lists functions no wrapper found (cross-game variance, or a typo); sin_declarar, plugins the game has with no
    # declared reader.
    def self.diag_focus(o)
      diag_engine(o)
      o.push("enabled=#{@enabled} focused?=#{dv { focused? }} game_hwnd=#{PokeAccess::Focus.hwnd.inspect} typing_ttl=#{@typing_ttl}")
      o.push("focus: GFW=#{dv { GFW.call }} GAW=#{dv { GAW.call }} pid=#{dv { GCPID.call }}")
      o.push("scene=#{dv { $scene.class }} in_menu=#{dv { $game_temp.in_menu }} msg=#{dv { $game_temp.message_window_showing }} interp=#{dv { $game_system.map_interpreter.running? }} surfing=#{dv { $PokemonGlobal.surfing }}")
      o.push("hooks: missing=#{cut(dv { PokeAccess::Hooks.missing.inspect }, 200)} fn_absent=#{cut(dv { PokeAccess::Hooks.fn_absent.inspect }, 200)} overrides=#{cut(dv { PokeAccess::Hooks.overrides.inspect }, 200)} unbound=#{cut(dv { PokeAccess::Hooks.unbound.inspect }, 200)}")
      o.push("declared: unknown=#{cut(dv { Declared.unknown.inspect }, 300)}")
      o.push("guard_suppressed=#{cut(dv { PokeAccess::Hooks.suppressed.inspect }, 300)}")
      o.push("info_windows: declaradas=#{dv { PokeAccess::InfoWindow.watches.length }} sin_ventana=#{cut(dv { PokeAccess::InfoWindow.silent.inspect }, 200)} sin_entrada=#{cut(dv { PokeAccess::InfoWindow.unentered.inspect }, 200)}")
      o.push("dialogue: defines=#{dv { dialogue_forms.inspect }} wrapped=#{dv { PokeAccess.dialogue_wraps.inspect }} seen=#{dv { PokeAccess.dialogue_seen }} last=#{cut(dv { PokeAccess.last_dialogue.inspect }, 90)}")
      o.push("caches=#{cut(dv { PokeAccess::Caches.names.inspect }, 200)} data_err=#{cut(dv { PokeAccess::Data.errors.inspect }, 200)}")
      o.push("logged=#{cut(dv { PokeAccess.logged.map { |k, v| "#{k}: #{v}" }.inspect }, 1500)}")
      o.push("swallowed=#{cut(dv { PokeAccess.swallowed_sites.map { |site, n, first| "#{site} x#{n}: #{first}" }.inspect }, 2000)}")
      o.push("plugins: cargados=#{cut(dv { PokeAccess::Plugins.loaded.inspect }, 200)} sin_declarar=#{cut(dv { PokeAccess::Plugins.undeclared.inspect }, 200)}")
      gp = dv { PokeAccess::Plugins.game_plugins }
      o.push("plugins_juego: #{gp.is_a?(Array) ? (gp.empty? ? 'ninguno registrado' : cut(gp.join(', '), 400)) : 'sin PluginManager'}")
      c = PokeAccess::Config
      o.push("config: sound_nav=#{dv { c.sound_nav }} auto_guide=#{dv { c.auto_guide }} radar=#{dv { c.proximity_radar }} surface_cues=#{dv { c.surface_cues }} vols=#{dv { c.footstep_volume }}/#{dv { c.wall_volume }}/#{dv { c.event_volume }} lang=#{dv { c.language }}>#{dv { PokeAccess::I18n.lang }} game=#{dv { PokeAccess::GameLang.code.inspect }} system=#{dv { PokeAccess::SystemLang.code.inspect }}")
      o.push("filters: hide_unreachable=#{dv { c.hide_unreachable }} hide_noninteractive=#{dv { c.hide_noninteractive }}")
      o.push("trainer_line: #{dv { c.trainer_parts.inspect }}")
      o.push("rebinds=#{dv { c.rebinds.inspect }}")
      o.push("f1=#{dv { PokeAccess::NativeKeys.native_input? ? PokeAccess::NativeKeys.table.inspect : 'entrada en Ruby, F1 no aplica' }}")
      o.push("teclas_del_juego=#{dv { PokeAccess::NativeKeys.game_table.inspect }}")
    end

    # Which pbMessageDisplay forms the game defines: gen-6 Kernel singleton, modern bare function, both or neither.
    def self.dialogue_forms
      forms = []
      forms.push(:singleton) if (Kernel.respond_to?(:pbMessageDisplay) rescue false)
      forms.push(:bare) if (Object.private_method_defined?(:pbMessageDisplay) rescue false)
      forms
    end

    # The current map, player position and the four neighbouring terrain tags.
    def self.diag_map(o)
      if $game_map && $game_player
        px = $game_player.x; py = $game_player.y
        o.push("map=#{dv { $game_map.map_id }} '#{dv { PokeAccess::Locator.map_name($game_map.map_id) }}' w=#{dv { $game_map.width }} h=#{dv { $game_map.height }} player=#{px},#{py} dir=#{dv { $game_player.direction }} events=#{dv { $game_map.events.size }}")
        tt = lambda { |x, y| dv { $game_map.terrain_tag(x, y) } }
        o.push("terrain here=#{tt.call(px, py)} up=#{tt.call(px, py - 1)} down=#{tt.call(px, py + 1)} left=#{tt.call(px - 1, py)} right=#{tt.call(px + 1, py)}")
      else
        o.push("no game_map/player (probably a menu/title)")
      end
    end

    # A player attribute by name, or nil where this engine lacks it, so the other era's name is not an error.
    def self.pl_attr(name)
      p = PokeAccess::Engine.player
      (p && p.respond_to?(name)) ? p.send(name) : nil
    rescue StandardError
      nil
    end

    # The locator's category, target list and selected target.
    def self.diag_locator(o)
      l = PokeAccess::Locator
      cats = dv { PokeAccess::Config.categories }
      o.push("categories(#{dv { cats.size }})=#{cats.inspect}")
      o.push("locator: cat=#{dv { l.category }} chosen=#{dv { l.instance_variable_get(:@cat_id) }} ti=#{dv { l.instance_variable_get(:@ti) }} targets=#{dv { l.instance_variable_get(:@targets).size }} target=#{dv { (t = l.instance_variable_get(:@target)) ? t.name : 'none' }} marks_here=#{dv { $game_map ? PokeAccess::Marks.on_map($game_map.map_id).size : 0 }}")
      g = PokeAccess::Guide
      o.push("guides: cane=#{dv { g.on?(:cane) }} steps=#{dv { g.on?(:steps) }} at=#{dv { g.instance_variable_get(:@at) }} left=#{dv { (g.remaining || []).length }} leg=#{dv { g.instance_variable_get(:@leg).to_a[0, 2].inspect }} auto_cane=#{dv { PokeAccess::Config.auto_guide }} auto_steps=#{dv { PokeAccess::Config.auto_steps }}")
      o.push("targetlist=#{cut(dv { l.instance_variable_get(:@targets)[0, 10].map { |t| "#{t.name rescue '?'}@#{t.x},#{t.y}" } }.inspect, 300)} stale=#{dv { l.instance_variable_get(:@targets_stale) ? true : false }}")
    end

    # The bounds of the tiles the player can get to and the route to the selected target.
    def self.diag_pathfinder(o)
      return unless $game_map && $game_player
      c = PokeAccess::Config
      l = PokeAccess::Locator
      pf = PokeAccess::Pathfinder
      fx = PokeAccess::Routes::Effects
      o.push("pathfinder: reach=#{dv { c.route_reach }} limit=#{dv { c.route_limit }} astar=#{dv { c.astar_max }} budget=#{dv { c.route_budget_ms }} algo=#{dv { pf.path_algorithm }} edge_relax=#{dv { c.edge_relax }}")
      o.push("neighbours: cache=#{dv { c.neighbour_cache }} background=#{dv { c.neighbours_background }} size=#{dv { c.neighbour_cache_size }} kept=#{dv { PokeAccess::World::Neighbours.maps.inspect }}")
      reg = PokeAccess::Routes::Regions.foot
      rs = dv { reg.tiles }
      if rs.is_a?(Array) && !rs.empty?
        xs = rs.map { |x, _y| x }; ys = rs.map { |_x, y| y }
        o.push("reachable: #{rs.size} tiles, x #{xs.min}..#{xs.max}, y #{ys.min}..#{ys.max} complete=#{dv { reg.done? }}")
      else
        o.push("reachable: #{dv { rs.class }} (empty)")
      end
      tc = dv { fx.touch_census }
      o.push("touch_events: #{tc.is_a?(Hash) ? tc.sort_by { |k, _v| k.to_s }.map { |k, v| "#{k}=#{v}" }.join(' ') : tc} bridge=#{dv { pf.bridge_level }} stair=#{dv { !PokeAccess::World::Probe.stable? }} gates=#{dv { fx.gate_index.size }} acts=#{dv { fx.act_index.size }} pushes=#{dv { fx.boulder_index.size }}")
      tg = dv { l.instance_variable_get(:@target) }
      if tg.respond_to?(:x)
        md = (tg.x - $game_player.x).abs + (tg.y - $game_player.y).abs
        plan = l.route_plan(tg)
        o.push("target_route: to #{tg.x},#{tg.y} manhattan=#{md} over_reach=#{md > (c.route_reach rescue 0)} plan=#{plan.kind} steps=#{plan.route ? plan.route.length : '-'} stats=#{plan.stats.inspect}")
        o.push("  target_reachable=#{dv { l.reach_status(tg).inspect }}")
        o.push("  route=#{cut(dv { PokeAccess::Routes::Text.line(plan) }.to_s, 220)}")
        o.push("  gate=#{dv { g = plan.gate; g ? "#{g[:kind]}:#{g[:label] || g[:face]} at #{g[:x]},#{g[:y]}" : 'nil' }} surf_plan=#{dv { pf.surf_plan(tg.x, tg.y, true).inspect }} door_sides=#{dv { fx.door_facings(tg.x, tg.y).inspect }}")
      end
    end

    # The puzzle declared for this map, if any: its kind, the flags it watches and the pieces it found.
    def self.diag_puzzle(o)
      pz = PokeAccess::Puzzles
      mech = PokeAccess::World::Mechanics
      inst = dv { mech.instance }
      return o.push("puzzle: none for this map") unless inst.is_a?(mech::Instance)
      o.push("puzzle: kind=#{inst.kind} active=#{dv { pz.active? }} owns_info=#{dv { !pz.info_line.to_s.empty? }} locator_targets=#{dv { pz.has_locator_targets? }}")
      w = (inst.spec[:watch] || [])
      flags = dv { w.map { |e| (e[:switch] ? "sw" + e[:switch].to_s : "var" + e[:var].to_s) + "=" + mech::State.flag(e).to_s } }
      pieces = dv { mech.pieces.map { |p| "#{p.role}:ev#{p.ev.id}@#{p.ev.x},#{p.ev.y}#{p.label ? ':' + pz.label_of(p.label) : ''}#{p.moving ? ':moving' : ''}" } }
      o.push("  watch(#{w.size})=#{cut(flags.inspect, 250)}")
      o.push("  pieces=#{cut(pieces.inspect, 400)}")
    end

    # The surface-cue label map and its targets.
    def self.diag_surface(o)
      l = PokeAccess::Locator
      o.push("surface_label_map=#{dv { l.surface_label_map.size }}: #{cut(dv { l.surface_label_map.inspect }, 250)}")
      o.push("surface_targets=#{dv { l.surface_targets.size }}: #{cut(dv { l.surface_targets.map { |t| "#{t.name}@#{t.x},#{t.y}" } }.inspect, 250)}")
      if $game_map && $game_player
        here = dv { PokeAccess::World::Terrain.kind($game_player.x, $game_player.y, true) }
        label = dv { PokeAccess::World::Terrain.label($game_player.x, $game_player.y) }
        front = dv { f = PokeAccess::Control.front_tile; PokeAccess::World::Terrain.kind(f[0], f[1], true) }
        surfable = dv { f = PokeAccess::Control.front_tile; PokeAccess::World::Terrain.surfable?(f[0], f[1]) }
        o.push("surf_cue: cues=#{dv { PokeAccess::Config.surface_cues }} here=#{here} label=#{label} front=#{front} surfable_front=#{surfable} surfing=#{dv { $PokemonGlobal.surfing }}")
      end
    end

    # The positional-audio state and the nearby events with their classification/line-of-sight.
    def self.diag_audio3d(o)
      c = PokeAccess::Config
      snd = PokeAccess::Sound
      pa = snd::Pa3d
      sch = snd::Scheduler
      sc = snd::Scene
      o.push("audio3d: engine=Steam Audio (phonon+miniaudio) available=#{dv { snd::Native.available? }} sound_nav=#{dv { c.sound_nav }} ready=#{dv { pa.ready? }} boot_tried=#{dv { pa.boot_tried? }} active=#{dv { sch.active? }} pitch_export=#{dv { snd::Native.has?(:pitch) ? 'yes' : 'no' }}")
      o.push("audio3d device: rate=#{dv { pa.device_rate }}Hz latency=#{dv { pa.device_latency }}ms channels=#{dv { pa.device_channels }} asset_set=#{dv { pa.device_rate == 48000 ? '48000' : '44100' }}")
      o.push("audio3d cfg: master=#{dv { c.audio3d_volume }} occlusion=#{dv { c.audio3d_occlusion }} air=#{dv { c.audio3d_air }} output=#{dv { c.audio3d_output }} playing=#{dv { pa.output_playing }} range=#{dv { sc.range }} wall_range=#{dv { sc.wall_range }} alt_dist=#{dv { sch.alt_dist }} wind=#{dv { c.audio3d_wind }} falloff=#{dv { c.audio3d_wall_falloff }}")
      o.push("audio3d vols: npc=#{dv { c.audio3d_npc }} object=#{dv { c.audio3d_object }} door=#{dv { c.audio3d_door }} water=#{dv { c.audio3d_water }}")
      o.push("audio3d tones: npc=#{dv { c.audio3d_tone_npc }} object=#{dv { c.audio3d_tone_object }} door=#{dv { c.audio3d_tone_door }} teleporter=#{dv { c.audio3d_tone_teleporter }} water=#{dv { c.audio3d_tone_water }} wind=#{dv { c.audio3d_tone_wind }} step=#{dv { c.footstep_tone }} wall=#{dv { c.wall_tone }} guide=#{dv { c.guide_tone }} sent=#{dv { pa.pitches.inspect }}")
      o.push("audio3d chans=#{dv { pa.channels.inspect }}")
      o.push("audio3d state: scan_pos=#{dv { sch.instance_variable_get(:@scan_pos).inspect }} walls=#{dv { sc.walls.inspect }} water=#{dv { sc.water.inspect }}")
      o.push("audio3d gate: now=#{dv { PokeAccess::Control.reason.inspect }} #{dv { sch.gate_report }}")
      o.push("sonar reach: #{dv { sc.census }}")
      o.push("audio3d emitters=#{cut(dv { sc.emitters.inspect }, 300)}")
      o.push("audio3d walkers: #{cut(dv { sc.watched.map { |ev, x, y| "ev#{ev.id}@#{x},#{y}" }.join(' ') }, 200)} last_read=#{dv { sch.instance_variable_get(:@mover_time) }} now=#{dv { PokeAccess.clock }}")
      o.push("paths: data=#{dv { PokeAccess::Paths::DATA }} cwd=#{dv { Dir.pwd }} lib=#{dv { PokeAccess::Paths::LIB }}")
      return unless $game_map && $game_player
      o.push("nearby_events=" + cut(dv {
        px = $game_player.x; py = $game_player.y
        near = $game_map.events.values.select { |e| ((e.x - px).abs + (e.y - py).abs) <= 12 }
        near = near.sort_by { |e| (e.x - px).abs + (e.y - py).abs }[0, 12]
        near.map do |e|
          t = (sc.family_of(e) rescue '?'); g = (PokeAccess::Locator.has_graphic?(e) rescue nil)
          int = (PokeAccess::Locator.interactable?(e) rescue nil); los = (sc.line_clear?(px, py, e.x, e.y) rescue nil)
          rch = (PokeAccess::Locator.reachable?(e) rescue nil)
          "#{(e.name rescue '?')}@#{e.x},#{e.y}:#{t.inspect}/g#{g ? 1 : 0}/i#{int ? 1 : 0}/los#{los ? 1 : 0}/R#{rch ? 1 : 0}"
        end.join(" | ")
      }.to_s, 600))
    end

    # Battle/trainer state, player-sprite selection (character_ID, else the gen-6 playerID), on-screen pictures,
    # choices, live command windows with their first rows, and the strings painted lately.
    def self.diag_scene(o)
      o.push("battle_ref=#{dv { PokeAccess::Battle.instance_variable_get(:@battle_ref) ? 'present' : 'nil' }} trainer=#{dv { p = PokeAccess::Engine.player; p ? p.name : 'nil' }}")
      o.push("player_sel: playerID=#{dv { pl_attr(:character_ID) || ($PokemonGlobal.playerID rescue nil) }} charset='#{dv { $game_player.character_name }}' tt=#{dv { pl_attr(:trainertype) || pl_attr(:trainer_type) }} outfit=#{dv { pl_attr(:outfit) }} gender=#{dv { pl_attr(:gender) }}")
      o.push("pictures=" + dv { (1..50).map { |i| n = ($game_screen.pictures[i].name rescue nil); (n && !n.to_s.empty?) ? "#{i}:#{n}" : nil }.compact.join(",") }.to_s)
      o.push("choice=#{dv { $game_temp.respond_to?(:choice_max) ? $game_temp.choice_max : 'n/a' }} choices=#{dv { $game_temp.respond_to?(:choices) ? $game_temp.choices.inspect : 'n/a' }}")
      o.push("scene=#{dv { $scene.class }}")
      o.push("live_cmd_windows=" + cut(dv {
        out = []
        if defined?(ObjectSpace) && defined?(Window_DrawableCommand)
          ObjectSpace.each_object(Window_DrawableCommand) do |w|
            next if (w.disposed? rescue true)
            cmds = PokeAccess.ivar(w, :@commands)
            n = cmds.is_a?(Array) ? cmds.length : "-"
            s0 = (cmds.is_a?(Array) && cmds[0]) ? cmds[0].class.to_s : "-"
            rows = cmds.is_a?(Array) ? cmds[0, 8].map { |c| cut(c.is_a?(Array) ? c.compact.join(" ") : c, 30) } : []
            out.push("#{w.class} act=#{w.active rescue '?'} vis=#{w.visible rescue '?'} idx=#{w.index rescue '?'} n=#{n} c0=#{s0} rows=#{rows.join(' / ')}")
          end
        end
        out
      }.inspect, 1200))
      o.push("painted=" + cut(dv { PokeAccess::PaintCapture.recent.join(" | ") }.to_s, 1500))
    end

    # Names of the instance methods a class defines itself (not inherited), sorted: the candidate hook points.
    def self.own_methods(klass)
      return [] unless klass.is_a?(Module)
      pub = (klass.public_instance_methods(false) rescue [])
      prv = (klass.private_instance_methods(false) rescue [])
      (pub + prv).map { |m| m.to_s }.sort
    end

    # What an instance variable that holds a password is named like: its value never goes into a report.
    SECRET_IVAR_RE = /pass(w|code|phrase|\z)|pwd/i

    # One object's instance-variable names, each with a short, safe preview of its value.
    def self.ivar_preview(obj)
      (obj.instance_variables rescue []).sort.map do |iv|
        next "#{iv}=(hidden)" if iv.to_s =~ SECRET_IVAR_RE
        v = dv { obj.instance_variable_get(iv) }
        s = case v
            when Numeric, Symbol, true, false, nil then v.inspect
            when String then v.scan(/./m).length > 40 ? "\"#{cut(v, 40).sub(/\.\.\.\[cortado\]\z/, '')}...\"" : v.inspect
            when Array then "Array(#{v.length})" + (v[0] ? "[#{dv { v[0].class }}...]" : "")
            when Hash then "Hash(#{v.length})"
            else (v.class.to_s rescue "?")
            end
      "#{iv}=#{s}"
      end
    end

    # Introspection of the open screen: $scene's own methods, ivars and @sprites, plus the visible selectable
    # windows found via ObjectSpace (heavy, so only on the diag key).
    def self.diag_runtime(o)
      o.push("--- runtime introspection (for silent screens) ---")
      sc = dv { $scene }
      if sc && !(sc.is_a?(String) && sc.index("ERR") == 0)
        o.push("$scene=#{dv { sc.class }} methods=#{cut(own_methods(sc.class).inspect, 400)}")
        o.push("  ivars: #{cut(ivar_preview(sc).inspect, 500)}")
        spr = dv { sc.instance_variable_get(:@sprites) }
        if spr.is_a?(Hash)
          o.push("  @sprites keys=#{cut(dv { spr.keys.inspect }, 300)}")
          spr.each do |k, w|
            next unless w
            idx = (w.respond_to?(:index) rescue false) ? dv { w.index } : "-"
            o.push("    @sprites[#{k.inspect}]=#{dv { w.class }} idx=#{idx}")
          end
        end
      else
        o.push("$scene unavailable (title/transition?)")
      end
      o.push("live_selectables=" + cut(dv {
        out = []
        if defined?(ObjectSpace)
          [:SpriteWindow_Selectable, :Window_CommandPokemon].each do |cn|
            klass = PokeAccess.const_at(cn)
            next if klass.nil?
            ObjectSpace.each_object(klass) do |w|
              next if (w.disposed? rescue true)
              next unless (w.visible rescue false)
              out.push("#{w.class} idx=#{w.index rescue '?'} act=#{w.active rescue '?'}")
              break if out.length >= 12
            end
          end
        end
        out.uniq
      }.inspect, 500))
    end

    # The per-frame input layers: the Input.update aliases and how many frame pollers are registered.
    def self.diag_polls(o)
      aliases = ((class << Input; self; end).instance_methods(false).select { |m| m.to_s =~ /update__access/ } rescue [])
      o.push("input_update_layers: #{aliases.inspect} frame_pollers=#{(PokeAccess::Frame.instance_variable_get(:@pollers) || []).length}")
    rescue Exception => e
      o.push("diag_polls: ERR #{e.class}: #{e.message}")
    end
  end
end
