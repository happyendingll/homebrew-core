class Swiftly < Formula
  desc "Swift toolchain installer and manager"
  homepage "https://github.com/swiftlang/swiftly"
  url "https://github.com/swiftlang/swiftly.git",
      tag:      "1.2.0",
      revision: "fd76e26fe8ab7b6d5947a5fe1c33a34b760d39d8"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/swiftlang/swiftly.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "6007885b35f7dd6997e9fbdbbdc86160216ca85ca956a2ea7c90132ec01a4fad"
  end

  uses_from_macos "swift" => :build, since: :sequoia # swift 6.2+

  on_sequoia :or_newer do
    depends_on xcode: ["26.0", :build]
  end

  on_linux do
    depends_on "libarchive"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    args = %w[--product swiftly]
    if OS.linux?
      # SwiftBuild bypasses Homebrew's linker shim, so pass library paths explicitly.
      args += %W[
        -Xswiftc -I#{HOMEBREW_PREFIX}/include
        -Xlinker -L#{formula_opt_lib("zlib-ng-compat")}
        -Xlinker -rpath -Xlinker #{HOMEBREW_PREFIX}/lib
      ]
    end

    system "swift", "build", *args, *std_swift_args
    bin.install ".build/release/swiftly"
    generate_completions_from_executable(bin/"swiftly", "--generate-completion-script")
  end

  test do
    # Test swiftly with a private installation
    swiftly_bin = testpath/"swiftly/bin"
    mkdir_p swiftly_bin
    ENV["SWIFTLY_HOME_DIR"] = testpath/"swiftly"
    ENV["SWIFTLY_BIN_DIR"] = swiftly_bin
    ENV["SWIFTLY_TOOLCHAINS_DIR"] = testpath/"swiftly/toolchains"
    system bin/"swiftly", "init", "--assume-yes", "--no-modify-profile", "--skip-install"
  end
end
