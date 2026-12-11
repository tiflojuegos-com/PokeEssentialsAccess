# The vanilla Essentials scripts the census builders read: the clone at its v22 release rather than whatever branch it
# has checked out, extracted once with git archive into the temp folder.
require "fileutils"
require "tmpdir"

module PinnedSources
  ESSENTIALS = File.expand_path("../../../../pokemon-essentials", File.dirname(__FILE__))
  VANILLA_REF = "v22"

  # The folder holding sub of the git clone at repo as it stood at ref, extracted on first use into a scratch folder
  # that only a whole extraction renames into place; nil when repo is no clone or the archive or its extraction fails.
  def self.tree(repo, ref, sub)
    return nil unless File.exist?(File.join(repo, ".git"))
    out = File.join(Dir.tmpdir, "pa-pinned", "#{File.basename(repo)}-#{ref}")
    code = File.join(out, sub)
    return code if File.directory?(code)
    work = "#{out}.part#{Process.pid}"
    FileUtils.rm_rf(work)
    FileUtils.mkdir_p(work)
    tar = File.join(work, "tree.tar")
    ok = system("git", "-C", repo, "archive", "-o", tar, ref, sub)
    ok &&= system("tar", "-x", "-f", "tree.tar", :chdir => work)
    File.delete(tar) if File.exist?(tar)
    FileUtils.rm_rf(out) if ok
    ok &&= File.directory?(File.join(work, sub)) && File.rename(work, out) == 0
    FileUtils.rm_rf(work) unless ok
    ok ? code : nil
  end

  # The vanilla Essentials scripts: PA_VANILLA when set (a worktree, whose relative path misses the clone), else the
  # clone's VANILLA_REF.
  def self.vanilla
    ENV["PA_VANILLA"] || tree(ENV["PA_ESSENTIALS"] || ESSENTIALS, VANILLA_REF, "Data/Scripts")
  end
end
