# typed: strict
# frozen_string_literal: true

# This file is rendered by gori's release pipeline (.github/workflows/publish-homebrew.yml).
# DO NOT EDIT by hand.
class Gori < Formula
  desc "TUI web proxy (MITM) for inspecting, intercepting and replaying HTTP traffic"
  homepage "https://github.com/hahwul/gori"
  version "0.10.0"
  license "Apache-2.0"

  on_macos do
    # macOS release archives are self-contained: scripts/package-macos.sh bundles
    # every Homebrew-linked dylib (OpenSSL, brotli, zstd, libyaml, gmp, pcre2, gc)
    # next to the binary, rewrites load paths to @executable_path/lib and re-signs
    # each image, so no brew dependency is needed. libsqlite3 is not bundled: it
    # resolves to /usr/lib/libsqlite3.dylib, which every macOS ships.
    on_arm do
      url "https://github.com/hahwul/gori/releases/download/v0.10.0/gori-v0.10.0-osx-arm64.tar.gz"
      sha256 "0b76b149cfd0793dc35b53a9461eaf6acc6fa5fd5bc9b45594ed43f7dbe9fdaa"
    end
    on_intel do
      url "https://github.com/hahwul/gori/releases/download/v0.10.0/gori-v0.10.0-osx-x86_64.tar.gz"
      sha256 "04640f72efab6a55efcc7230f26986d109bee09141f01fad543d3403e3f59657"
    end
  end

  on_linux do
    # Linux release binaries are statically linked (musl), so they are self-contained.
    on_arm do
      url "https://github.com/hahwul/gori/releases/download/v0.10.0/gori-v0.10.0-linux-arm64"
      sha256 "d209a13bfa703920c6732220e56c379c69592c01f31ff67b78258982f4ebf7f8"
    end
    on_intel do
      url "https://github.com/hahwul/gori/releases/download/v0.10.0/gori-v0.10.0-linux-x86_64"
      sha256 "31ca1615b55b17d647cfff06a31de1070b88783eab69b3fe57848a998ac49183"
    end
  end

  def install
    if OS.mac?
      # The macOS tarball extracts to `gori` + `lib/*.dylib`. Keep them together
      # in libexec (the binary resolves dylibs via @executable_path/lib) and expose
      # the CLI through a symlink; execve canonicalizes the symlink so
      # @executable_path still points at libexec.
      libexec.install "gori", "lib"
      bin.install_symlink libexec/"gori"
    else
      bin.install Dir["gori-v#{version}-linux-*"].first => "gori"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gori --version")
  end
end
