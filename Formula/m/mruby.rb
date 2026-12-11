class Mruby < Formula
  desc "Lightweight implementation of the Ruby language"
  homepage "https://mruby.org/"
  url "https://github.com/mruby/mruby/archive/refs/tags/4.1.1.tar.gz"
  sha256 "05e20d99966fc91852accbd1fd285152ca33cc64d5f3274e608cff96c329c377"
  license "MIT"
  head "https://github.com/mruby/mruby.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "adaad0f5a171506e4ef70a924089f4ff3f6fb0fc852bffe5fc5e881fe176987c"
  end

  depends_on "bison" => :build
  # Build scripts need Ruby 3 keyword argument semantics
  depends_on "ruby" => :build

  on_linux do
    depends_on "readline"
  end

  # Git submodule, not included in the release tarball
  resource "prism" do
    url "https://github.com/ruby/prism/archive/c0e37816e97e23e92524a4070e1b99a4025bc63f.tar.gz"
    version "c0e37816e97e23e92524a4070e1b99a4025bc63f"
    sha256 "1d90fcd65f78c361d8fb1f9a835611e3f48c1816471feed6764204f037f73383"

    livecheck do
      url "https://api.github.com/repos/mruby/mruby/contents/mrbgems/mruby-compiler/lib/prism?ref=#{LATEST_VERSION}"
      strategy :json do |json|
        json["sha"]
      end
    end
  end

  deny_network_access!

  def install
    (buildpath/"mrbgems/mruby-compiler/lib/prism").install resource("prism")

    cp "build_config/default.rb", buildpath/"homebrew.rb"
    inreplace buildpath/"homebrew.rb",
      "conf.gembox 'default'",
      "conf.gembox 'full-core'"
    ENV["MRUBY_CONFIG"] = buildpath/"homebrew.rb"

    system "make"

    cd "build/host/" do
      lib.install Dir["lib/*.a"]
      prefix.install %w[bin include mrbgems mrblib]
    end
  end

  test do
    system bin/"mruby", "-e", "true"
  end
end
