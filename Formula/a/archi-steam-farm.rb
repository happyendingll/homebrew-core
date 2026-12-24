class ArchiSteamFarm < Formula
  desc "Application for idling Steam cards from multiple accounts simultaneously"
  homepage "https://github.com/JustArchiNET/ArchiSteamFarm"
  url "https://github.com/JustArchiNET/ArchiSteamFarm.git",
      tag:      "7.0.0.12",
      revision: "8591054ad16ce2c492321158a9e756c3773a37c7"
  license "Apache-2.0"
  head "https://github.com/JustArchiNET/ArchiSteamFarm.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "4ffb8ea36fc4b6ba92276b07cc6cac91a0611e910f2fd2daac4b589862409d49"
  end

  depends_on "node" => :build
  depends_on "dotnet"

  deny_network_access!

  def plugins
    %w[
      ArchiSteamFarm.OfficialPlugins.ItemsMatcher
      ArchiSteamFarm.OfficialPlugins.MobileAuthenticator
    ]
  end

  def dotnet = dep("dotnet").to_formula

  def fetch
    ENV["XDG_RUNTIME_DIR"] = buildpath
    system "npm", "ci", "--prefix", "ASF-ui"
    system "dotnet", "restore", "ArchiSteamFarm", "--use-current-runtime",
           "-p:TargetFrameworks=net#{dotnet.version.major_minor}"
    plugins.each do |plugin|
      system "dotnet", "restore", plugin, "--use-current-runtime",
             "-p:TargetFrameworks=net#{dotnet.version.major_minor}"
    end
  end

  def install
    ENV["XDG_RUNTIME_DIR"] = buildpath

    args = %W[
      --configuration Release
      --framework net#{dotnet.version.major_minor}
      --no-restore
      --no-self-contained
      --use-current-runtime
    ]
    asf_args = %W[
      --output #{libexec}
      -p:AppHostRelativeDotNet=#{dotnet.opt_libexec.relative_path_from(libexec)}
    ]

    system "npm", "run-script", "deploy", "--prefix", "ASF-ui"

    system "dotnet", "publish", "ArchiSteamFarm", *args, *asf_args
    plugins.each do |plugin|
      system "dotnet", "publish", plugin, *args, "--output", libexec/"plugins"/plugin
    end

    bin.install_symlink libexec/"ArchiSteamFarm" => "asf"
    etc.install libexec/"config" => "asf"
    rm_r(libexec/"config")
    libexec.install_symlink etc/"asf" => "config"
  end

  def caveats
    <<~EOS
      ASF config files should be placed under #{etc}/asf/.
    EOS
  end

  test do
    Open3.popen2("#{bin}/asf") do |_, stdout, wait_thr|
      assert_match version.to_s, stdout.gets("\n")
    ensure
      Process.kill("TERM", wait_thr.pid)
    end
  end
end
