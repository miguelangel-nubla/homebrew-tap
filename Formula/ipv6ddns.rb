class Ipv6ddns < Formula
  desc "DNS names for every device on your network, wherever its addresses move"
  homepage "https://github.com/miguelangel-nubla/ipv6ddns"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/miguelangel-nubla/ipv6ddns/releases/download/v0.36.0/ipv6ddns_Darwin_arm64.tar.gz"
      sha256 "4701e84ce527a72f42283ab4aecc89f9ee896091c7e236201b4db502e204a991"
    end
    on_intel do
      url "https://github.com/miguelangel-nubla/ipv6ddns/releases/download/v0.36.0/ipv6ddns_Darwin_x86_64.tar.gz"
      sha256 "b2dad6e3df142e369406d6d89dae8a9f566475d5fe9e85e14541c4e6c644fc08"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/miguelangel-nubla/ipv6ddns/releases/download/v0.36.0/ipv6ddns_Linux_arm64.tar.gz"
      sha256 "9007a679c90c893555d02dc03a88efec968feb5959a3e8da8d6e7247b6c18766"
    end
    on_intel do
      url "https://github.com/miguelangel-nubla/ipv6ddns/releases/download/v0.36.0/ipv6ddns_Linux_x86_64.tar.gz"
      sha256 "1a40998d537a063a581a2cfdd95fb2fc2d805e9abf6589b068574dec18af531b"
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
