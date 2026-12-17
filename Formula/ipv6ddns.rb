class Ipv6ddns < Formula
  desc "DNS names for every device on your network, wherever its addresses move"
  homepage "https://github.com/miguelangel-nubla/ipv6ddns"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/miguelangel-nubla/ipv6ddns/releases/download/v0.37.0/ipv6ddns_Darwin_arm64.tar.gz"
      sha256 "a979c388fea12a6223f24464be8d4a3226843650837a9337d6c1906bd78fcf74"
    end
    on_intel do
      url "https://github.com/miguelangel-nubla/ipv6ddns/releases/download/v0.37.0/ipv6ddns_Darwin_x86_64.tar.gz"
      sha256 "963ecf5d3ebfa115ab0b317d5b9bc9ed1a417bbb8a820e4076622608b4778742"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/miguelangel-nubla/ipv6ddns/releases/download/v0.37.0/ipv6ddns_Linux_arm64.tar.gz"
      sha256 "635f05e8b210f3701869943292d9b09a6cb5469d43e2561e830661a0ee1eedc4"
    end
    on_intel do
      url "https://github.com/miguelangel-nubla/ipv6ddns/releases/download/v0.37.0/ipv6ddns_Linux_x86_64.tar.gz"
      sha256 "c2874ce0212a6cbde1f5fd902505c75068934fe43a5855e7c84d53c5f22b3281"
    end
  end

  def install
    bin.install "ipv6ddns"
    man1.install "packaging/ipv6ddns.1"
    pkgshare.install "packaging/example.config.yaml"

    (buildpath/"config.yaml").write <<~YAML
      # Every key: https://github.com/miguelangel-nubla/ipv6ddns/blob/main/docs/reference/configuration.md
      # An example of every part: #{pkgshare}/example.config.yaml
      listeners:
        web:
          listen:
            - http://127.0.0.1:8053

      web:
        listeners:
          - web

      log:
        level: info
    YAML
    chmod 0600, "config.yaml"
    (etc/"ipv6ddns").install "config.yaml"
  end

  def caveats
    <<~EOS
      Edit #{etc}/ipv6ddns/config.yaml, and then start the service. Discovery
      asks the hosts with raw sockets, and so runs as root:
        sudo brew services start ipv6ddns
    EOS
  end

  service do
    run [opt_bin/"ipv6ddns", "--config", etc/"ipv6ddns/config.yaml"]
    keep_alive true
    require_root true
    working_dir etc/"ipv6ddns"
    log_path var/"log/ipv6ddns.log"
    error_log_path var/"log/ipv6ddns.log"
  end

  test do
    assert_match "ipv6ddns #{version}", shell_output("#{bin}/ipv6ddns --version")
    system bin/"ipv6ddns", "--check", "--config", etc/"ipv6ddns/config.yaml"
  end
end
