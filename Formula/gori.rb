# typed: strict
# frozen_string_literal: true

# This file is rendered by gori's release pipeline (.github/workflows/publish-homebrew.yml).
# DO NOT EDIT by hand.
class Gori < Formula
  desc "TUI web proxy (MITM) for inspecting, intercepting and replaying HTTP traffic"
  homepage "https://github.com/hahwul/gori"
  version "0.9.4"
  license "Apache-2.0"

  on_macos do
    # macOS release archives are self-contained: scripts/package-macos.sh bundles
    # every Homebrew-linked dylib (OpenSSL, brotli, zstd, libyaml, gmp, pcre2, gc)
    # next to the binary, rewrites load paths to @executable_path/lib and re-signs
    # each image, so no brew dependency is needed. libsqlite3 is not bundled: it
    # resolves to /usr/lib/libsqlite3.dylib, which every macOS ships.
    on_arm do
      url "https://github.com/hahwul/gori/releases/download/v0.9.4/gori-v0.9.4-osx-arm64.tar.gz"
      sha256 "f44b145c5aa2579a4185d2df236f0f2c4cde428829874ca92bea4c14286d5b15"
    end
    on_intel do
      url "https://github.com/hahwul/gori/releases/download/v0.9.4/gori-v0.9.4-osx-x86_64.tar.gz"
      sha256 "ca48f53447e3ec3bcdbb23c3ed99cb9d784ca4fec4fbbdcd9af2e40e3861021a"
    end
  end

  on_linux do
    # Linux release binaries are statically linked (musl), so they are self-contained.
    on_arm do
      url "https://github.com/hahwul/gori/releases/download/v0.9.4/gori-v0.9.4-linux-arm64"
      sha256 "62a5dd9663ea4d65dbc15e3d00584914444f33790f61a26bd53aca95741ae3b9"
    end
    on_intel do
      url "https://github.com/hahwul/gori/releases/download/v0.9.4/gori-v0.9.4-linux-x86_64"
      sha256 "62c442835e164140657ae7f2f0c30b7f9d045869af449b1597f7f7f520e81c3c"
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
