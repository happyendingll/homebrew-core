class MariadbConnectorOdbc < Formula
  desc "Database driver using the industry standard ODBC API"
  homepage "https://mariadb.org/download/?tab=connector&prod=connector-odbc"
  url "https://archive.mariadb.org/connector-odbc-3.2.11/mariadb-connector-odbc-3.2.11-src.tar.gz"
  mirror "https://fossies.org/linux/misc/mariadb-connector-odbc-3.2.11-src.tar.gz/"
  sha256 "73a0510996fe8709b553c13baf3f70a658ffa9135ca076c275b67d0f1a19f213"
  license "LGPL-2.1-or-later"

  livecheck do
    url "https://downloads.mariadb.org/rest-api/connector-odbc/all-releases/?olderReleases=false"
    strategy :json do |json|
      json["releases"]&.map do |release|
        next if release["status"] != "stable"

        release["release_number"]
      end
    end
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any, sequoia: "738286ac1eb7bbf7502c9ddaeac78d1eae31e18b526cb14a7e1f3043a92d01d2"
  end

  depends_on "cmake" => :build
  depends_on "mariadb-connector-c"
  depends_on "unixodbc"

  deny_network_access!

  def install
    ENV.append_to_cflags "-I#{formula_opt_include("mariadb-connector-c")}/mariadb"
    args = %w[
      -DMARIADB_LINK_DYNAMIC=ON
      -DWITH_IODBC=OFF
      -DWITH_SSL=OPENSSL
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args

    # By default, the installer pkg is built - we don't want that.
    # maodbc limits the build to just the connector itself.
    # install/fast prevents an "all" build being invoked that a regular "install" would do.
    system "cmake", "--build", "build", "--target", "maodbc"
    system "cmake", "--build", "build", "--target", "install/fast"
  end

  test do
    output = shell_output("#{formula_opt_bin("unixodbc")}/dltest #{lib}/mariadb/#{shared_library("libmaodbc")}")
    assert_equal "SUCCESS: Loaded #{lib}/mariadb/#{shared_library("libmaodbc")}", output.chomp
  end
end
