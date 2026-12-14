class Ipv6ddns < Formula
  desc "DNS names for every device on your network, wherever its addresses move"
  homepage "https://github.com/miguelangel-nubla/ipv6ddns"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/miguelangel-nubla/ipv6ddns/releases/download/v0.35.0/ipv6ddns_Darwin_arm64.tar.gz"
      sha256 "e7cab0e67f8444cdf4c398af340202ffdfabc31463f0aea472e3b2d5cc8ec7c7"
    end
    on_intel do
      url "https://github.com/miguelangel-nubla/ipv6ddns/releases/download/v0.35.0/ipv6ddns_Darwin_x86_64.tar.gz"
      sha256 "46d2e5b055aee3dff5813bc0df6b0efd1757c4f4a149034c3fc2cdd6f1977d95"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/miguelangel-nubla/ipv6ddns/releases/download/v0.35.0/ipv6ddns_Linux_arm64.tar.gz"
      sha256 "8101c3fccc77b8d5afd8056e5a45b129f7faf9d1db139f2f4511532c2bb43ab8"
    end
    on_intel do
      url "https://github.com/miguelangel-nubla/ipv6ddns/releases/download/v0.35.0/ipv6ddns_Linux_x86_64.tar.gz"
      sha256 "bb1094fcafb8156efe4257eb351afbe7b4c1fecad81011fef325abc1298fbe65"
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
