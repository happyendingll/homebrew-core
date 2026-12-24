class Bombadillo < Formula
  desc "Non-web browser, designed for a growing list of protocols"
  homepage "https://bombadillo.colorfield.space/"
  # Using git checkout to avoid Gitea upgrades impacting git archive tarballs.
  url "https://tildegit.org/sloum/bombadillo.git",
      tag:      "2.4.0",
      revision: "30e550c183b197300299640bcb51f73d94244a4e"
  license "GPL-3.0-or-later"
  head "https://tildegit.org/sloum/bombadillo.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "c4dd68240089665acfe7f850c755b4b0f5e2e887eed5634e7184352ffcf98887"
  end

  depends_on "go" => :build

  # `test do` block browses a remote gopher server
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    require "pty"
    require "io/console"

    output_log = testpath/"output.log"
    r, w, pid = PTY.spawn(bin/"bombadillo", "gopher://bombadillo.colorfield.space", [:out, :err] => output_log.to_s)
    r.winsize = [43, 80]
    sleep 1
    w.write "q"
    begin
      r.read
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    end

    status = PTY.check(pid)
    refute_nil status
    assert status.success?
    assert_match "Bombadillo is a non-web browser", output_log.read
  end
end
