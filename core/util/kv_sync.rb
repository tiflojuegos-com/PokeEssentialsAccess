module PokeAccess
  # One of the mod's files (KVFile) as this session last found or wrote it, to join what another copy of the game or an
  # editor changes in it meanwhile. Each save numbers the file, so a text older than a change made here is told from
  # news, and ends it with a last line, so a file cut short is told from one with entries deleted.
  # What the file holds is given as parts, {part => value}: whatever merges alone.
  class KVSync
    # The comment line with the number of the save (number_line), and the last one.
    NUMBER_LINE = /\A#\s*guardado:\s*(\d+)\z/
    LAST_LINE = "# fin"

    # The number of the last save seen, 0 for a file that has none.
    attr_reader :number

    def self.number_line(number)
      "# guardado: #{number}"
    end

    # param held what was just read from the file at path
    def initialize(path, held)
      @path = path
      @number = marks[0]
      @saved = held.dup
      @held = held.dup
      @changed_at = {}
    end

    # The parts the file should hold now, out of theirs, just read from it, and mine, the session's (what it was last
    # seen to hold, when the session keeps none). A part is mine when it changed here since it was last seen, when it
    # was saved after the file's text, or when a file cut short lacks it.
    def join(theirs, mine = @held)
      number, whole = marks
      out = {}
      mine.keys.concat(theirs.keys).uniq.each do |part|
        keep = mine[part] != @held[part] || @changed_at[part].to_i > number || (theirs[part].nil? && !whole)
        value = keep ? mine[part] : theirs[part]
        take(part, value, number) unless keep
        out[part] = value unless value.nil?
      end
      @number = number if number > @number
      out
    end

    # Notes a part as the file's text has it. One changed there goes under that text's number and not the next save's: a
    # later text of the same editor may change it again.
    def take(part, value, number)
      return if value == @held[part]
      @held[part] = value
      @saved[part] = value
      @changed_at[part] = number
    end

    # Notes that the file holds parts once the block, given the number of this save, has written it.
    def write(parts)
      number = @number + 1
      yield(number)
      parts.keys.concat(@saved.keys).uniq.each { |part| @changed_at[part] = number if parts[part] != @saved[part] }
      @number = number
      @saved = parts.dup
      @held = parts.dup
    end

    # The number of the save the file's text comes from, and whether its last line is there. Read as bytes, since a
    # comment may be in any encoding.
    def marks
      number = 0
      whole = false
      path = KVFile.source(@path)
      return [number, whole] unless File.exist?(path)
      File.open(path, "rb") do |f|
        f.each_line do |raw|
          line = raw.strip
          number = $1.to_i if line =~ NUMBER_LINE
          whole = true if line == LAST_LINE
        end
      end
      [number, whole]
    rescue StandardError => e
      PokeAccess.log_once("kv_marks_#{File.basename(@path)}", e)
      [0, false]
    end
  end
end
