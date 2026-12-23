module PokeAccess
  # Shared plumbing for the text dictionaries (Tags, Marks, MapNames): a "key=value" FILE per store, an IMPORT merged
  # adding only what the store lacks (then renamed *_import.imported.txt) and an EXPORT copy. Files are stamped
  # "# game: <profile>" and another game's import is refused, unless the store's game_bound? is false.
  # A store declares FILE, IMPORT and EXPORT and these hooks:
  #   header                     -> the comment lines at the top of the file (an Array of Strings)
  #   parse_line(dest, key, val) -> reads one data line into a store hash
  #   each_stored(store)         -> yields (key, value) in file order
  #   has_entry?(store, key)     -> whether the store holds that key (imports never overwrite)
  #   put_entry(store, key, val) -> writes one entry
  #   line_for(key, value)       -> the one-line serialisation of an entry
  module Dictionary
    # Whether the store's keys belong to one game, so its files are stamped and another game's refused.
    def game_bound?
      true
    end

    # Whether an entry is a hash whose fields merge one by one (parts_of); a store that edits its entries in place needs
    # it, to tell what changed.
    def by_field?
      false
    end

    # The stamp line; the name runs to the end of the line, since a "generic:<title>" stamp holds spaces.
    GAME_LINE = /\A#\s*game:\s*(.+?)\s*\z/

    # The loaded store, read (and import-merged) on first use.
    def store
      load_file if @store.nil?
      @store
    end

    # Bumped by every save, join and reload!, so a reader caching something derived from the store can tell it is stale.
    def rev
      @rev ||= 0
    end

    # Forgets the loaded store, so the next use reads the file again.
    def reload!
      @store = nil
      @merged = nil
      @rev = rev + 1
    end

    # True for nil or a blank value.
    def blank?(v)
      v.nil? || v.to_s.strip.empty?
    end

    # A player-typed value on one line: tabs (the tags format's separator) and line breaks become a space.
    def one_line(v)
      v.to_s.gsub(/[\t\r\n]+/, " ").strip
    end

    # Reads FILE into a fresh store, then merges IMPORT when import_status allows it (merge_import), keeping how many
    # entries that added for take_merged.
    def load_file
      @unsaved = false
      @store = {}
      @unread = !parse_into(@store, const_get(:FILE))
      @sync = PokeAccess::KVSync.new(const_get(:FILE), parts_of(@store))
      found = import_status[0] == :ready
      added = merge_import
      @merged = added if found
    rescue StandardError => e
      PokeAccess.log_once("dict_load_#{name}", e)
      @store ||= {}
    end

    # Whether FILE is there and could not be read so far.
    def unread?
      store
      @unread
    end

    # Parses a dictionary file into a store hash through the store's own parse_line; false when it cannot be read.
    # :strip_value false because a value may be tab-structured (each token strips itself).
    def parse_into(dest, path)
      PokeAccess::KVFile.each(path, :strip_value => false) { |key, val| parse_line(dest, key, val) }
    rescue StandardError => e
      PokeAccess.log_once("dict_parse_#{name}", e)
      false
    end

    # The entries of a store by what merges alone, {[key, field] => value}: each field of an entry where by_field?, else
    # the entry whole (field nil).
    def parts_of(entries)
      out = {}
      each_stored(entries) do |key, value|
        fields = by_field? ? value : { nil => value }
        fields.each { |field, v| out[[key, field]] = v }
      end
      out
    end

    # Joins into the store what FILE gained, changed or lost since the store last matched it (KVSync), another copy of
    # the game or an editor having written it; false when it cannot be read.
    def join_file
      held = {}
      return false unless parse_into(held, const_get(:FILE))
      mine = parts_of(store)
      entries = {}
      @sync.join(parts_of(held), mine).each { |part, value| put_part(entries, part, value) }
      @store = {}
      entries.each { |key, value| put_entry(@store, key, value) }
      @unread = false
      @rev = rev + 1
      true
    end

    # Puts one part (parts_of) into entries, {key => value}.
    def put_part(entries, part, value)
      key, field = part
      return entries[key] = value unless by_field?
      (entries[key] ||= {})[field] = value
    end

    # The IMPORT file as a fresh store hash, nil when it cannot be read.
    def parse_import
      imported = {}
      parse_into(imported, const_get(:IMPORT)) ? imported : nil
    end

    # Adds the imported entries the live store lacks; returns how many.
    def merge_new(imported)
      added = 0
      dest = store
      each_stored(imported) do |key, value|
        next if has_entry?(dest, key)
        put_entry(dest, key, value)
        added += 1
      end
      added
    end

    # Whether IMPORT can be merged now: [:none] with no file, [:foreign, game] when stamped with another game's
    # name, else [:ready, game] (game nil for an unstamped file, which imports).
    def import_status
      path = const_get(:IMPORT)
      return [:none] unless File.exist?(path)
      game = file_game(path)
      mine = (PokeAccess::Game.profile_name rescue nil)
      foreign = game_bound? && game && mine && game != mine && !legacy_generic?(game, mine)
      return [:foreign, game] if foreign
      [:ready, game]
    end

    # Whether a bare "generic" stamp may import into this "generic:<title>" game: unprofiled installs before
    # 0.4.6 stamped the word alone.
    def legacy_generic?(game, mine)
      game == "generic" && mine.to_s[0, 8] == "generic:"
    end

    # Merges a ready IMPORT into the loaded store, joined first with what FILE holds by now, saving only if that added
    # something, and retires the merged file once what it added is saved; returns how many entries it added, none while
    # FILE cannot be read, nil when IMPORT cannot.
    def merge_import
      return 0 unless import_status[0] == :ready
      imported = parse_import
      return nil if imported.nil?
      unless join_file
        @unsaved = true
        return 0
      end
      added = merge_new(imported)
      save if added > 0 || @unsaved
      retire_import unless @unsaved
      added
    end

    # The menu's import: merges a ready IMPORT and retires it; returns how many entries it added, with those of a merge
    # not told yet (the store's own load, or one that could not be saved), or nil when the file cannot be read.
    def import_now
      store
      added = merge_import
      return nil if added.nil?
      added += @merged.to_i
      @merged = @unsaved ? added : nil
      added
    end

    # How many entries the store's own load merged from an IMPORT put there before it, told once: the menu finds that
    # file gone. nil when it merged none.
    def take_merged
      store
      added = @merged
      @merged = nil
      added
    end

    # Where a merged IMPORT goes: the same name with .imported before the extension.
    def imported_path
      const_get(:IMPORT).sub(/\.txt\z/, ".imported.txt")
    end

    # Renames the merged IMPORT to imported_path, replacing an earlier one, so no later load merges it again.
    def retire_import
      path = const_get(:IMPORT)
      done = imported_path
      File.delete(done) if File.exist?(done)
      File.rename(path, done)
    rescue StandardError => e
      PokeAccess.log_once("dict_retire_#{name}", e)
      nil
    end

    # Writes the store to EXPORT, to hand to other players, and to FILE if that can be saved. Returns how many entries
    # EXPORT holds, or nil if there is nothing or it cannot be written.
    def export
      join_file
      return nil if count == 0
      save
      write_to(const_get(:EXPORT))
      count
    rescue StandardError => e
      PokeAccess.log_once("dict_export_#{name}", e)
      nil
    end

    # How many entries the store holds.
    def count
      n = 0
      each_stored(store) { |_k, _v| n += 1 }
      n
    end

    # Writes the store back to FILE, joined with what the file changed meanwhile (join_file). True once written, false
    # when it could not be, FILE left as it was.
    def save
      store
      @rev = rev + 1
      @unsaved = true
      return false unless join_file
      @sync.write(parts_of(@store)) { |number| write_to(const_get(:FILE), number) }
      @unsaved = false
      true
    rescue StandardError => e
      PokeAccess.log_once("dict_save_#{name}", e)
      false
    end

    # Writes the whole store to path: the header, the game stamp, then every entry in each_stored order, between the
    # save's number and the last line (KVSync) when given one.
    def write_to(path, number = nil)
      mine = (PokeAccess::Game.profile_name rescue nil)
      PokeAccess::KVFile.write(path) do |f|
        header.each { |line| f.write("# #{line}\n") }
        f.write("# game: #{mine}\n") if mine && game_bound?
        f.write("#{PokeAccess::KVSync.number_line(number)}\n") if number
        each_stored(store) { |key, value| f.write("#{line_for(key, value)}\n") }
        f.write("#{PokeAccess::KVSync::LAST_LINE}\n") if number
      end
    end

    # What is said of a change to the store: line once FILE holds it, else that it could not be saved.
    def outcome(line)
      not_saved || line
    end

    # The line that the store's last change could not be saved, nil once it was.
    def not_saved
      @unsaved ? PokeAccess::I18n.t(:dict_not_saved, :file => File.basename(const_get(:FILE))) : nil
    end

    # The game a dictionary file is stamped with, or nil; only the leading comment block is read.
    def file_game(path)
      first = true
      File.foreach(path) do |raw|
        raw = PokeAccess::KVFile.drop_bom(raw) if first
        first = false
        line = raw.strip
        next if line.empty?
        return nil unless line[0, 1] == "#"
        return $1 if line =~ GAME_LINE
      end
      nil
    rescue StandardError => e
      PokeAccess.log_once("dict_stamp_#{name}", e)
      nil
    end
  end
end
