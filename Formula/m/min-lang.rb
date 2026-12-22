class MinLang < Formula
  desc "Small but practical concatenative programming language and shell"
  homepage "https://min-lang.org"
  url "https://git.sr.ht/~h3rald/min/archive/v1.1.0.tar.gz"
  sha256 "b4628f045b549f6fefc7c7d32a9d327bbb15030190ad0e1874f7b9f1b8e7a862"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any, sequoia: "dcb5d3d2659301721c02d10a27e99ca0a64a7f58d535742efc502c1aa8826bcd"
  end

  depends_on "nim"
  depends_on "openssl@4"

  on_linux do
    disable! date: "2027-11-13", because: "needs EOL `pcre`"

    depends_on "pcre"
  end

  deny_network_access!

  def fetch
    system "nimble", "install", "--depsOnly"
  end

  def install
    # Remove bundled libraries
    rm_r(["minpkg/vendor/openssl", "minpkg/vendor/pcre"])
    inreplace "minpkg/core/regexutils.nim", 'passL: "-static ', 'passL: "'

    # Link Homebrew OpenSSL in place of the vendored static libraries
    inreplace "min.nims", 'fileExists(hostSslDir & "/libssl.a")', "true"
    inreplace "minpkg/core/sslvendor.nim" do |s|
      s.gsub! 'passL: "-static ', 'passL: "'
      s.sub! "vendorRoot / osDir / archDir", "\"#{formula_opt_lib("openssl@4")}\""
    end

    system "nimble", "build"
    bin.install "min"
  end

  test do
    testfile = testpath/"test.min"
    testfile.write <<~EOS
      sys.pwd sys.ls (fs.type "file" ==) filter '> sort
      puts!
    EOS
    assert_match testfile.to_s, shell_output("#{bin}/min test.min")
  end
end
