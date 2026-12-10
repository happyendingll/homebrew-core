class HfMcpServer < Formula
  desc "MCP Server for Hugging Face"
  homepage "https://github.com/evalstate/hf-mcp-server"
  url "https://registry.npmjs.org/@llmindset/hf-mcp-server/-/hf-mcp-server-0.5.5.tgz"
  sha256 "dedae1f1c50ee2e82bd839a5e9e6240dd53685f51544d9ae8781139a36fa5b09"
  license "MIT"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "72fb585f7fdf2ce112437528042f78b498b40219b2027f3042d2e5e9b925de3a"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/@llmindset/hf-mcp-server/node_modules"
    # Remove incompatible and unneeded Bun binaries.
    rm_r(node_modules.glob("@oven/bun-*"))
    # Remove dev-mode-only bundler and CSS-toolchain prebuilts.
    prebuilts = %w[
      @rollup/rollup
      @rolldown/binding
      @tailwindcss/oxide
      lightningcss
      vite/node_modules/lightningcss
    ]
    rm_r(node_modules.glob("{#{prebuilts.join(",")}}-*"))

    deuniversalize_machos node_modules/"fsevents/fsevents.node" if OS.mac?
  end

  test do
    ENV["TRANSPORT"] = "stdio"
    ENV["DEFAULT_HF_TOKEN"] = "hf_testtoken"

    output_log = testpath/"output.log"
    with_test_process(bin/"hf-mcp-server", [:out, :err] => output_log.to_s) do
      # The first `node` launch on macOS CI VMs can spend 20+ seconds in dyld
      90.times do
        break if output_log.read.include?("Failed to authenticate with Hugging Face API")

        sleep 1
      end
      assert_match "Failed to authenticate with Hugging Face API", output_log.read
    end
  end
end
