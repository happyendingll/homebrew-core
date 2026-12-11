class Juju < Formula
  desc "DevOps management tool"
  homepage "https://canonical.com/juju"
  url "https://github.com/juju/juju/archive/refs/tags/v4.0.17.tar.gz"
  sha256 "5c8a25ca966ae5d50b9d67f66bd35ebd761b6cb233305e97bded1e9865677ada"
  license "AGPL-3.0-only"
  version_scheme 1
  head "https://github.com/juju/juju.git", branch: "main"

  # Upstream releases can use a stable version format (e.g. 1.2.3) but be in an
  # unstable channel like 1/candidate, 1.2/edge, etc., so we only match versions
  # in a stable channel.
  livecheck do
    url "https://api.snapcraft.io/v2/snaps/info/juju?fields=version",
        header: "Snap-Device-Series: 16"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :json do |json, regex|
      json["channel-map"]&.filter_map do |release|
        next if release.dig("channel", "risk") != "stable"

        release["version"]&.[](regex, 1)
      end
    end
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "71147aeff11d5bdc35e6ae0d4b9a9ad7a1ebc2678f44c047b1a0ce8933203ad5"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/juju"
    system "go", "build", *std_go_args(output: bin/"juju-metadata"), "./cmd/plugins/juju-metadata"
    bash_completion.install "etc/bash_completion.d/juju"
  end

  test do
    system bin/"juju", "version"
    assert_match "No controllers registered", shell_output("#{bin}/juju list-users 2>&1", 1)
    assert_match "No controllers registered", shell_output("#{bin}/juju-metadata list-images 2>&1", 2)
  end
end
