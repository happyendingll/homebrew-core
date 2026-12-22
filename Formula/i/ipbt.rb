class Ipbt < Formula
  desc "Program for recording a UNIX terminal session"
  homepage "https://www.chiark.greenend.org.uk/~sgtatham/ipbt/"
  url "https://www.chiark.greenend.org.uk/~sgtatham/ipbt/ipbt-20261203.cdc0540.tar.gz"
  version "20261203.cdc0540"
  sha256 "2974fb657e4c1b7c5da7bcfe7621e93d615efbc6dd9fb2b03349b9451e38000c"
  license "MIT"

  livecheck do
    url :homepage
    regex(/href=.*?ipbt[._-]v?((\d+(?:\.\d+)*)([._-][\da-z]+)?)\.t/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "957e8eb3600faa35ac0b246a4fb40cb182391d74f589d07dc1a62816c4aa9025"
  end

  depends_on "cmake" => :build

  uses_from_macos "ncurses"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"ipbt"
  end
end
