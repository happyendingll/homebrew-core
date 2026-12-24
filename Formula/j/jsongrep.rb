class Jsongrep < Formula
  desc "Query tool for JSON, YAML, TOML, and other structured formats"
  homepage "https://github.com/micahkepe/jsongrep"
  url "https://github.com/micahkepe/jsongrep/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "8721b6b34d658c236d91710e6f794bb7c8844f0447dde0c186e28c3ec744b82f"
  license "MIT"
  head "https://github.com/micahkepe/jsongrep.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "0aacbe4aaf9b05cf9e3a09036ae50aef6813e88f0db142cdf2cb04d72e096724"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"jg", "--generate", shells: [:bash, :zsh, :fish, :pwsh])
    (man1/"jg.1").write Utils.safe_popen_read(bin/"jg", "--generate", "man")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jg --version")

    assert_equal "2\n", pipe_output("#{bin}/jg -F bar", '{"foo":1, "bar":2}')
  end
end
