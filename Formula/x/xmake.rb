class Xmake < Formula
  desc "Cross-platform build utility based on Lua"
  homepage "https://xmake.io/"
  url "https://github.com/xmake-io/xmake/releases/download/v3.1.3/xmake-v3.1.3.tar.gz"
  sha256 "b995cc16378bc826661537e1caed2d5b9c25d10581370e80086670b85d6b71ed"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/xmake-io/xmake.git", branch: "dev"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-7"
    sha256 cellar: :any_skip_relocation, sequoia: "c8d8f3a398610f32db877f8fb9bc8cd9ceab3fbbb2fcfa1e1ccca7165d848be8"
  end

  uses_from_macos "ncurses"

  on_linux do
    depends_on "readline"
  end

  deny_network_access!

  def install
    system "./configure"
    system "make"
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    ENV.delete "CPATH"
    system bin/"xmake", "create", "test"
    cd "test" do
      system bin/"xmake"
      assert_equal "hello world!", shell_output("#{bin}/xmake run").chomp
    end
  end
end
