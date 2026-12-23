# Run by files_187_test.rb under a real Ruby 1.8.7, in a scratch folder: the mod's saved files over that Ruby's own file
# calls. One "name=value" line per check. ARGV: the repo.
require "Win32API"
module System; def self.data_directory; $data_directory; end; end
def show(name, value); puts "#{name}=#{value.inspect}"; end
def put(path, text); File.open(path, "wb") { |f| f.write(text) }; end
def lines(path); File.readlines(path).map { |l| l.chomp }.reject { |l| l[0, 1] == "#" }; end

core = "#{ARGV[0]}/core"
named = "#{Dir.pwd}/Pok\303\251mon"
own = "#{Dir.pwd}/Pok\351mon"
$data_directory = named
[named, "#{named}/accessibility", own].each { |d| Dir.mkdir(d) }
put("#{named}/accessibility/marks.txt", "1:1,1=Tienda\n1:2,2=Cueva\n")

%w[foundation/failures sound/catalog foundation/declared foundation/config foundation/const foundation/paths util/kv_file util/kv_sync
   foundation/i18n foundation/settings].each { |f| load "#{core}/#{f}.rb" }
module PokeAccess; module I18n; def self.t(key, vars = nil); "#{key} #{vars && vars[:file]}".strip; end; end; end
%w[foundation/dictionary foundation/tags foundation/marks speech/verbosity speech/verbosity_schemes input/keyboard
   input/remap].each { |f| load "#{core}/#{f}.rb" }
Marks = PokeAccess::Marks
FILE = Marks::FILE

show("folder", PokeAccess::Paths::DATA == "#{own}/accessibility")
show("brought", [Marks.get(1, 1, 1), File.exist?("#{named}/accessibility/marks.txt")])
Marks.set(1, 1, 1, "Mercado")
Marks.delete(1, 2, 2)
put(FILE, "1:1,1=Tienda\n1:2,2=Cueva\n7:4,4=Faro\n")
Marks.set(1, 9, 9, "Mina")
show("joined", lines(FILE))
Settings = PokeAccess::Settings
Settings.apply
held = File.read(Settings::FILE).sub(/^read_help=.*/, "read_help=false").sub(/^guide_distance=.*/, "guide_distance=99")
put(Settings::FILE, "#{held}bind_x=65\nkey_next=88\nold_setting=1\n")
PokeAccess::Config.language = :en
Settings.write
wanted = /^(language|read_help|guide_distance|bind_x|key_next|old_setting)=/
show("settings", lines(Settings::FILE).select { |l| l =~ wanted }.sort)
text = File.read(FILE)
put(FILE, text[0, text.index("7:4")])
Marks.set(1, 9, 9, "Pozo")
show("cut", lines(FILE))
show("saved", Marks.outcome("done"))
File.chmod(0444, FILE)
Marks.set(5, 5, 5, "Puente")
show("unsaved", [Marks.outcome("done"), lines(FILE).length])
show("export", [Marks.export, lines(Marks::EXPORT).length])
File.chmod(0644, FILE)
PokeAccess::Paths.send(:remove_const, :DATA)
File.delete(FILE)
show("once", [PokeAccess::Paths.choose == "#{own}/accessibility", File.exist?(FILE)])
load "#{ARGV[0]}/test/support/two_copies.rb"
TwoCopies::CASES.each do |row|
  [Marks, PokeAccess::Tags].each { |store| File.delete(store::FILE) if File.exist?(store::FILE) }
  [Marks, PokeAccess::Tags].each { |store| store.reload! }
  show(row[0], TwoCopies.play(row) == row[4])
end
File.delete(Settings::FILE)
PokeAccess::Config.rebinds = {}
show("two copies' settings", TwoCopies.settings)
