class Allegro4 < Formula
  desc "Allegro 4 game library patched for macOS (arm64)"
  homepage "https://github.com/thibaultLefort/allegro4.5"
  url "https://github.com/thibaultLefort/allegro4.5/archive/refs/tags/v4.4.3.1.tar.gz"
  sha256 "15538183cdf910b21d4d8caa02c4c5591c88eb623d0d282d1e76e33478484516"
  license "Zlib"
  depends_on "cmake" => :build
  depends_on :macos
  depends_on arch: :arm64
  def install
    srcdir = buildpath/"allegro-4.4.3.1"
    sdk = MacOS.sdk_path
    args = %W[
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5
      -DCMAKE_BUILD_TYPE=Release
      -DCMAKE_OSX_ARCHITECTURES=arm64
      -DCMAKE_OSX_SYSROOT=#{sdk}
      -DCMAKE_INSTALL_PREFIX=#{prefix}
      -DWANT_LEGACY_MACOSX=OFF
      -DMAGIC_MAIN=OFF
      -DWANT_EXAMPLES=OFF
      -DWANT_TOOLS=OFF
      -DWANT_TESTS=OFF
      -DWANT_ALLEGROGL=OFF
      -DWANT_LOADPNG=OFF
      -DWANT_LOGG=OFF
      -DWANT_JPGALLEG=OFF
      -DWANT_FRAMEWORKS=OFF
      -DWANT_MODULES=OFF
      -DWANT_OSS=OFF
      -DWANT_ALSA=OFF
      -DWANT_JACK=OFF
      -DWANT_SGIAUDIO=OFF
    ]
    builddir = buildpath/"build"
    mkdir builddir do
      system "cmake", srcdir, *std_cmake_args, *args
      system "cmake", "--build", ".", "--target", "allegro", "alleg-main", "-j#{ENV.make_jobs}"
    end
    lib.install builddir/"lib/liballeg.4.4.3.dylib"
    lib.install_symlink "liballeg.4.4.3.dylib" => "liballeg.4.4.dylib"
    lib.install_symlink "liballeg.4.4.dylib" => "liballeg.dylib"
    lib.install builddir/"lib/liballeg-main.a" if (builddir/"lib/liballeg-main.a").exist?
    include.install Dir[srcdir/"include/*"]
    (builddir/"include").glob("**/*.h").each do |h|
      dest = include/h.relative_path_from(builddir/"include")
      dest.dirname.mkpath
      cp h, dest
    end
    if (builddir/"allegro-config").exist?
      bin.install builddir/"allegro-config"
    end
  end
  test do
    (testpath/"test.c").write <<~C
      #include <allegro.h>
      int main(void) {
          return 0;
      }
      END_OF_MAIN()
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}",
           "-lalleg-main", "-lalleg", "-framework", "Cocoa",
           "-o", "test"
  end
end
