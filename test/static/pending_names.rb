# The names test/static/pending.txt gives the census checks to take until the censuses are rebuilt: a change to a reader
# made without the script dumps can leave the suite green, and the lines stay until whoever has the dumps confirms them.
module PendingNames
  FILE = File.join(File.dirname(__FILE__), "pending.txt")
  LINE = /\A(ivar|hook) (\S+) = (\S.*)\z/

  # Each line but the comments as [kind, name, where it was seen]; [nil, line, nil] for one that is no such line.
  def self.parse(text)
    text.each_line.map(&:strip).reject { |l| l.empty? || l.start_with?("#") }.map do |line|
      line =~ LINE ? [$1.to_sym, $2, $3] : [nil, line, nil]
    end
  end

  def self.rows; @rows ||= parse(File.read(FILE, :encoding => "UTF-8")); end

  # Whether a name of kind (:ivar, :hook) waits for the censuses.
  def self.include?(kind, name); rows.any? { |k, n, _seen| k == kind && n == name }; end

  # Whether some hook that waits is on a class.
  def self.class?(name); rows.any? { |k, n, _seen| k == :hook && n[/\A[^#]+/] == name }; end

  # The lines that are no such line, or whose name the censuses have by now: known is asked with the kind and the name.
  def self.settled(rows, &known)
    rows.select { |kind, name, _seen| kind.nil? || known.call(kind, name) }.map { |_kind, name, _seen| name }
  end
end
