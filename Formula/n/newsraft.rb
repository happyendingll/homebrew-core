class Newsraft < Formula
  desc "Terminal feed reader"
  homepage "https://codeberg.org/newsraft/newsraft"
  url "https://codeberg.org/newsraft/newsraft/archive/newsraft-0.38.tar.gz"
  sha256 "60da202448e104687c429a6d7b227ec7d038f7b906001dda594c78847efcc378"
  license "ISC"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles"
    sha256 cellar: :any, sequoia: "42af9bc884f548f87209007b742322aeea1c412f4ee5c11ff2e229ea8d811ad9"
  end

  depends_on "gumbo-parser"

  uses_from_macos "curl"
  uses_from_macos "expat"
  uses_from_macos "sqlite"

  deny_network_access!

  def install
    system "make"
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    ENV["LANG"] = "en_US.UTF-8"
    ENV["LC_ALL"] = "en_US.UTF-8"

    assert_match version.to_s, shell_output("#{bin}/newsraft -v 2>&1")

    system "#{bin}/newsraft -l test 2>&1 || :"
    assert_match "[INFO] Okay... Here we go", File.read("test")

    (testpath/"feeds").write <<~BASH
      $(echo '{"items":[{"date_modified":"2000-01-01T00:00:00"}]}')
    BASH
    system bin/"newsraft", "-f", "feeds", "-d", ":memory:", "-e", "reload-all"
  end
end
