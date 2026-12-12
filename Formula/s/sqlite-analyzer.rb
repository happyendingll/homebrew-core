class SqliteAnalyzer < Formula
  desc "Analyze how space is allocated inside an SQLite file"
  homepage "https://www.sqlite.org/"
  url "https://www.sqlite.org/2026/sqlite-src-3550000.zip"
  version "3.55.0"
  sha256 "253298b330bb5c78035db3334610b7aad3f03f92f6079a667ab22d58e3c91a8f"
  license "blessing"

  livecheck do
    formula "sqlite"
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any, sequoia: "31782053721146a35e7a8cf192ef4d7804258039cf5f8b73a5fe00dd77c6e6a4"
  end

  deprecate! date: "2026-10-17", because: :deprecated_upstream

  disable! date: "2027-10-17", because: :deprecated_upstream

  depends_on "tcl-tk"

  uses_from_macos "sqlite" => :test

  on_macos do
    depends_on "libtommath"
  end

  # https://sqlite.org/draft/sqlanalyze.html

  deny_network_access!

  def install
    system "./configure", "--with-tcl=#{formula_opt_lib("tcl-tk")}", *std_configure_args
    system "make", "sqlite3_analyzer"
    bin.install "sqlite3_analyzer"
  end

  test do
    dbpath = testpath/"school.sqlite"
    sqlpath = testpath/"school.sql"
    sqlpath.write <<~SQL
      create table students (name text, age integer);
      insert into students (name, age) values ('Bob', 14);
      insert into students (name, age) values ('Sue', 12);
      insert into students (name, age) values ('Tim', 13);
    SQL
    system "sqlite3 #{dbpath} < #{sqlpath}"
    system bin/"sqlite3_analyzer", dbpath
  end
end
