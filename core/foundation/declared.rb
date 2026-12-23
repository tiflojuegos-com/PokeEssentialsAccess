module PokeAccess
  # What the declarations of profiles and plugins are given besides a block. An option none of them reads, or a word out of
  # a closed list, would do nothing where it stands: it is noted here with the file and line that gave it, in the log and
  # in the diagnostic dump, and the declaration goes on with the rest.
  module Declared
    @unknown = []

    # What was given and nothing reads, each as "watch :swich (games/x/map.rb:12)".
    def self.unknown; @unknown; end

    # Notes each option of opts that is not among known, and answers opts.
    # param what the declaration, as the note names it
    def self.options(what, opts, known)
      return opts if !opts.is_a?(Hash) || opts.empty?
      opts.keys.each { |key| note("#{what} #{key.inspect}") unless known.include?(key) }
      opts
    end

    # options for each one of a list of declarations; what is not a hash (a lambda, a word) is left alone.
    def self.each_options(what, list, known)
      [list].flatten.each { |opts| options(what, opts, known) }
    end

    # Notes a declaration that has none of the options it needs one of.
    def self.one_of(what, opts, needed)
      note("#{what} without #{needed.map { |key| key.inspect }.join(' or ')}") if (opts.keys & needed).empty?
    end

    # Notes a value that is not one of the known words, and answers it.
    def self.word(what, value, known)
      note("#{what} #{value.inspect}") unless known.include?(value)
      value
    end

    # Keeps a note once, with the line of a profile or a plugin the declaration was made from.
    def self.note(text)
      line = "#{text} (#{place})"
      return if @unknown.include?(line)
      @unknown.push(line)
      PokeAccess.log_once("declared #{line}", "nothing reads it")
    end

    # The innermost line of a profile or a plugin on the stack, else of whoever called from outside this file.
    def self.place
      own = caller.map { |at| at[/.*[\/\\]((?:games|plugins)[\/\\].*?:\d+)/, 1] }.compact
      own.find { |at| at !~ /[\/\\]core[\/\\]/ } || caller.find { |at| at !~ /declared\.rb/ }.to_s[/[^\/\\]+:\d+/].to_s
    end
  end
end
