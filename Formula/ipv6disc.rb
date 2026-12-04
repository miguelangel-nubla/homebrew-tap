class Ipv6disc < Formula
  desc "Finds the hosts on the local network and their addresses, over IPv6 and IPv4"
  homepage "https://github.com/miguelangel-nubla/ipv6disc"
  url "https://github.com/miguelangel-nubla/ipv6disc/archive/refs/tags/v0.27.1.tar.gz"
  sha256 "9e739067bc21723fe639543dfa37073c8fda3c23529463812474a2b3d1f78a6f"
  license "Apache-2.0"

  head "https://github.com/miguelangel-nubla/ipv6disc.git", branch: "main"

  deprecate! date:                "2026-12-04",
             because:             "is retired: its discovery is a part of ipv6ddns from 0.32.0",
             replacement_formula: "ipv6ddns"

  depends_on "go" => :build

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w -X main.version=#{version}"), "./cmd/ipv6disc"
    # The manual page, of the versions that have one.
    man1.install "docs/ipv6disc.1" if File.exist?("docs/ipv6disc.1")
    pkgshare.install "cmd/ipv6disc/example.config.yaml"
  end

  def caveats
    <<~EOS
      Discovery listens and probes with raw sockets, so it runs as root:
        sudo ipv6disc --live
      An example of its configuration: #{opt_pkgshare}/example.config.yaml
    EOS
  end

  test do
    assert_match "ipv6disc #{version}", shell_output("#{bin}/ipv6disc --version")
    assert_match "--config", shell_output("#{bin}/ipv6disc --help 2>&1")
  end
end
