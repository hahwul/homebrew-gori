# typed: strict
# frozen_string_literal: true

# This file is rendered by gori's release pipeline (.github/workflows/publish-homebrew.yml).
# DO NOT EDIT by hand.
class Gori < Formula
  desc "TUI web proxy (MITM) for inspecting, intercepting and replaying HTTP traffic"
  homepage "https://github.com/hahwul/gori"
  version "0.11.1"
  license "Apache-2.0"

  on_macos do
    # macOS release archives are self-contained: scripts/package-macos.sh bundles
    # every Homebrew-linked dylib (OpenSSL, brotli, zstd, libyaml, gmp, pcre2, gc)
    # next to the binary, rewrites load paths to @executable_path/lib and re-signs
    # each image, so no brew dependency is needed. libsqlite3 is not bundled: it
    # resolves to /usr/lib/libsqlite3.dylib, which every macOS ships.
    on_arm do
      url "https://github.com/hahwul/gori/releases/download/v0.11.1/gori-v0.11.1-osx-arm64.tar.gz"
      sha256 "c31e0f5557f7ce938bfab7e0394f78d4252d41c4f20613452f6cda42d5d0d5d3"
    end
    on_intel do
      url "https://github.com/hahwul/gori/releases/download/v0.11.1/gori-v0.11.1-osx-x86_64.tar.gz"
      sha256 "b3ce0101bebbf6cc45bdc10d25e7a2433a4e6648a953d05a40098ac318cbd43b"
    end
  end

  on_linux do
    # Linux release binaries are statically linked (musl), so they are self-contained.
    on_arm do
      url "https://github.com/hahwul/gori/releases/download/v0.11.1/gori-v0.11.1-linux-arm64"
      sha256 "87ff3dd13a43910128c9d47a634a680255c575ad0afb49d4a4882df5576eff8b"
    end
    on_intel do
      url "https://github.com/hahwul/gori/releases/download/v0.11.1/gori-v0.11.1-linux-x86_64"
      sha256 "2d4f59b39c1ac83cdb27a8ab552287b6ce7d92acfeb3d13fa498b98b30258c94"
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
