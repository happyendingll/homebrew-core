class Tt < Formula
  desc "Command-line utility to manage Tarantool applications"
  homepage "https://github.com/tarantool/tt"
  url "https://github.com/tarantool/tt/releases/download/v3.0.0/tt-3.0.0-complete.tar.gz"
  sha256 "a25384b76951b3bb235b0d3bdd61dc4b77b26e633fac02187189128f6b30a47f"
  license "BSD-2-Clause"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any, sequoia: "a9b316e8f4eee6ae9b0b93a6d8e6cafcdb7490af579fc40f8bba2de956d4c87d"
  end

  depends_on "go" => :build
  depends_on "mage" => :build
  depends_on "pkgconf" => :build
  depends_on "openssl@3"

  uses_from_macos "curl"
  uses_from_macos "unzip"
  uses_from_macos "zip"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["TT_CLI_BUILD_SSL"] = "openssl"
    system "mage", "build"
    bin.install "tt"

    # Avoid bash completion being manually sourced due to
    # https://docs.brew.sh/Shell-Completion#bash
    generate_completions_from_executable(bin/"tt", "completion")
    (share/"bash-completion/completions").install bash_completion.children
  end

  test do
    system bin/"tt", "create", "single_instance", "--name", "test_app", "-f", "--non-interactive", "-d", testpath
    assert_path_exists testpath/"test_app/init.lua"
  end
end
