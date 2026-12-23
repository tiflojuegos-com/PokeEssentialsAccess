# Whether the lang/ tables are in step: every key in every language, none twice in a file, the same placeholders and the
# plural forms each language's rule asks for.
module LangParity
  # A lang/ key written as one of its plural forms: the key and the form.
  PLURAL_KEY = /\A(.+)\.(one|few|many|other)\z/

  # Language consistency issues as "code:key: reason" strings, [] when in sync: a key missing from a language,
  # duplicated in a file, with differing %{var}s, or with wrong plural forms. "__" keys are ignored.
  def self.issues
    langs = PokeAccess::I18n.available_languages.dup
    return [] if langs.length < 2
    tables = {}
    langs.each { |c| tables[c] = PokeAccess::I18n.table(c) }
    out = of(tables)
    langs.each { |c| duplicate_keys(c).each { |k| out.push("#{c}:#{k}: duplicated") } }
    out
  end

  # The parity issues between language tables ({code => {key => text}}), duplicates aside (the tables fold them).
  def self.of(tables)
    langs = tables.keys
    keyed = {}
    langs.each { |c| keyed[c] = by_key(tables[c]) }
    all = keyed.values.map { |h| h.keys }.flatten.reject { |k| k.to_s[0, 2] == "__" }.uniq
    out = []
    all.each do |k|
      present = langs.select { |c| keyed[c].key?(k) }
      (langs - present).each { |c| out.push("#{c}:#{k}: missing") }
      present.each { |c| out.concat(form_issues(c, k, keyed[c][k])) }
      vars = present.map { |c| keyed[c][k].values.map { |s| placeholders(s) } }
      next if vars.flatten(1).uniq.length <= 1
      out.push("#{k}: placeholders differ (#{present.map { |c| "#{c}=#{placeholders(keyed[c][k].values.join(' ')).inspect}" }.join(' ')})")
    end
    out
  end

  # A language table grouped by key: {key => {form => text}}, where a plain entry's form is nil.
  def self.by_key(tbl)
    out = {}
    tbl.each do |k, v|
      m = PLURAL_KEY.match(k)
      (out[m ? m[1] : k] ||= {})[m ? m[2] : nil] = v
    end
    out
  end

  # What is wrong with how one language writes a key's forms: written both plain and by forms, or by forms
  # that are not exactly the ones its plural rule asks for.
  def self.form_issues(code, k, forms)
    return [] if forms.keys == [nil]
    return ["#{code}:#{k}: written both plain and by plural forms"] if forms.key?(nil)
    need = plural_forms(code)
    out = []
    need.each { |f| out.push("#{code}:#{k}.#{f}: plural form missing") unless forms.key?(f) }
    forms.keys.each { |f| out.push("#{code}:#{k}.#{f}: not a plural form of #{code}") unless need.include?(f) }
    out
  end

  # The forms a language writes for a key that changes with its count. Polish has no form for a decimal, so a
  # Polish key written by forms only ever takes whole numbers.
  def self.plural_forms(code)
    PokeAccess::I18n::PLURAL_RULES[code.to_s] == :polish ? %w[one few many] : %w[one other]
  end

  # The %{var} placeholder names in a string, sorted (so two strings with the same vars in any order match).
  def self.placeholders(s)
    s.to_s.scan(/%\{(\w+)\}/).flatten.sort.uniq
  end

  # Keys that appear more than once in a language file (the table hash hides them; the later value wins).
  def self.duplicate_keys(code)
    seen = {}
    dupes = {}
    PokeAccess::KVFile.each(PokeAccess::I18n.table_path(code).to_s, :strip_value => false) do |k, _v|
      dupes[k] = true if seen[k]
      seen[k] = true
    end
    dupes.keys
  end
end
