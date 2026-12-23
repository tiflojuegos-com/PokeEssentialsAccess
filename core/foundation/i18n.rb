module PokeAccess
  # Spoken strings by key: t(:key) reads lang/<code>.txt, falling back to the reference language, then the key
  # name. %{name} placeholders interpolate; plural forms ("key.one=", "key.other=", plus "key.few=" and
  # "key.many=" where the language has them) are picked by vars[:n]. %{move_<symbol>} is a move's name as the game
  # spells it (Data.move_called), whatever the language.
  module I18n
    REFERENCE = :en

    # Each language's plural rule (CLDR); one not listed uses the singular for 1 only.
    PLURAL_RULES = { "fr" => :zero_one, "pt" => :zero_one, "pl" => :polish }

    @cache = {}
    @langs = nil
    @auto = nil
    @auto_key = nil

    # The automatic choice: not a file but a rule, resolved by auto_lang.
    AUTO = :auto

    # The active language: the player's choice, or auto_lang when the setting is :auto or unset.
    def self.lang
      c = (PokeAccess::Config.language rescue nil)
      (c.nil? || c == AUTO) ? auto_lang : c
    end

    # What :auto resolves to (resolve_auto), memoised on the game's language index once GameLang and SystemLang
    # have loaded (t() already runs while the core loads).
    def self.auto_lang
      key = defined?(PokeAccess::GameLang) ? PokeAccess::GameLang.language_index : nil
      return @auto if @auto && @auto_key == key
      pick = resolve_auto
      if defined?(PokeAccess::GameLang) && defined?(PokeAccess::SystemLang)
        @auto = pick
        @auto_key = key
      end
      pick
    end

    # The first language with a file among: the system's, its shipped neighbour (Catalan to Spanish), the game's
    # declared one, English, Spanish.
    def self.resolve_auto
      avail = available_languages
      sys = (PokeAccess::SystemLang.code rescue nil)
      near = (PokeAccess::SystemLang.neighbour(sys) rescue nil)
      game = (PokeAccess::GameLang.code rescue nil)
      [sys, near, game, REFERENCE, :es].each { |c| return c if c && avail.include?(c) }
      REFERENCE
    end

    # Drops the memoised automatic verdict, so the next lookup resolves again (tests).
    def self.forget_auto
      @auto = nil
      @auto_key = nil
    end

    # Translates a key for the active language, interpolating vars (a %{name} => value hash).
    def self.t(key, vars = nil)
      k = key.to_s
      s = moves_named(entry(lang, k, vars) || entry(REFERENCE, k, vars) || k)
      vars ? interpolate(s, vars) : s
    end

    # A text with the moves it names (%{move_rocksmash}) spelled as the game does.
    def self.moves_named(s)
      return s unless s.index("%{move_")
      s.gsub(/%\{move_([a-z0-9]+)\}/) { PokeAccess::Data.move_called($1.upcase.to_sym) }
    end

    # A key's text in one language: its plain entry, or the plural form its file writes for vars[:n].
    def self.entry(code, k, vars)
      tbl = table(code)
      tbl[k] || tbl["#{k}.#{plural_form(code, vars ? vars[:n] : nil)}"]
    end

    # The plural form for n in a language ("one", "few", "many" or "other"). A decimal takes "other" save in
    # French and Portuguese, which go by its whole part; a missing n counts as 0.
    def self.plural_form(code, n)
      i = (n.to_i rescue 0).abs
      rule = PLURAL_RULES[code.to_s]
      return (i <= 1 ? "one" : "other") if rule == :zero_one
      return "other" if n.is_a?(Float) && n != n.floor
      return (i == 1 ? "one" : "other") unless rule == :polish
      return "one" if i == 1
      (2..4).include?(i % 10) && !(12..14).include?(i % 100) ? "few" : "many"
    end

    # A number as the active language writes it: a fraction with the separator its decimal_sep entry names.
    def self.number(x)
      x.is_a?(Float) ? x.to_s.sub(".", t(:decimal_sep).to_s) : x.to_s
    end

    # Substitutes %{name} placeholders in a string from a symbol-keyed hash; a missing var yields "".
    def self.interpolate(s, vars)
      s.gsub(/%\{(\w+)\}/) { (vars[$1.to_sym] rescue nil).to_s }
    end

    # The cached string table for a language; a blank code reads REFERENCE ("".to_sym raises on 1.8.7).
    def self.table(code)
      sym = code.to_s.empty? ? REFERENCE : code.to_s.to_sym
      @cache[sym] ||= load_table(sym)
    end

    # The language codes with a lang/*.txt file.
    def self.available_languages
      return @langs if @langs
      list = []
      (["#{PokeAccess::Paths::LANG}/*.txt", "lang/*.txt"].each do |pat|
        Dir.glob(pat).each do |f|
          c = File.basename(f, ".txt").to_sym
          list.push(c) unless c.to_s.empty? || list.include?(c)
        end
      end rescue nil)
      list.push(REFERENCE) if list.empty?
      @langs = list
    end

    # A language's own name (its __language__ entry); :auto is named after what it resolves to, guarded against
    # resolving to :auto, which would recurse forever.
    def self.language_name(code)
      if code.to_s == AUTO.to_s
        pick = auto_lang
        return code.to_s if pick.to_s == AUTO.to_s
        return t(:lang_auto, :name => language_name(pick))
      end
      table(code)["__language__"] || code.to_s
    end

    # The values the language setting takes, in the order the menu steps through them: automatic first, then every
    # file in lang/.
    def self.language_choices
      [AUTO].concat(available_languages)
    end

    # The on-disk path of a language file, or nil.
    def self.table_path(code)
      ["#{PokeAccess::Paths::LANG}/#{code}.txt", "lang/#{code}.txt"].find { |p| File.exist?(p) }
    end

    # Parses a lang/<code>.txt into a key => value hash. Values keep their leading spaces (part of the
    # spoken text), hence :strip_value false.
    def self.load_table(code)
      h = {}
      PokeAccess::KVFile.each(table_path(code).to_s, :strip_value => false) { |k, v| h[k] = v }
      h
    rescue StandardError => e
      (PokeAccess.log_once("i18n_load_#{code}", e) rescue nil)
      h
    end
  end
end
