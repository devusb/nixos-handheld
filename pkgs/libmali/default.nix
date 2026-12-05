{
  stdenv,
  lib,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  libdrm,
}:
stdenv.mkDerivation {
  pname = "libmali-bifrost-g31";
  version = "g29p1";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "JeffyCN";
    repo = "mirrors";
    rev = "4233031d818e97a19e8a9cdbbd5c15795ededd93";
    hash = "sha256-f9UKuC+UczUeIPR1yCExsDozVbyeN4S43URQf/Umhq8=";
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];
  buildInputs = [ libdrm ];
  propagatedBuildInputs = [ libdrm ];

  postPatch = ''
    patchShebangs scripts/
  '';

  # The meson build uses cc.has_function() to check the prebuilt blob,
  # but these checks fail without libdrm on the link line
  env.NIX_LDFLAGS = "-ldrm";

  mesonFlags = [
    "-Dgpu=bifrost-g31"
    "-Dopencl-icd=false"
    "-Dwrappers=false"
    "-Dkhr-header=true"
    "-Dwayland-egl=false"
    "-Dhooks=true"
  ];

  # Skip the meson wrappers (empty .so stubs with DT_NEEDED → libmali.so).
  # Nix's linker won't resolve symbols through transitive DT_NEEDED entries,
  # so every package built against the wrappers fails with "DSO missing from
  # command line". Direct symlinks put the real symbols where the linker
  # expects them.
  postInstall = ''
    # Patch the prebuilt blob's RUNPATH so the linker can find libdrm
    patchelf --set-rpath "${lib.makeLibraryPath [ libdrm ]}" $out/lib/libmali.so

    ln -sf libmali.so $out/lib/libEGL.so
    ln -sf libmali.so $out/lib/libEGL.so.1
    ln -sf libmali.so $out/lib/libGLESv1_CM.so
    ln -sf libmali.so $out/lib/libGLESv1_CM.so.1
    ln -sf libmali.so $out/lib/libGLESv2.so
    ln -sf libmali.so $out/lib/libGLESv2.so.2
    ln -sf libmali.so $out/lib/libgbm.so
    ln -sf libmali.so $out/lib/libgbm.so.1

    # Drop the implicit Vulkan WSI layer
    rm $out/lib/libVkLayer_window_system_integration.so
    rm -r $out/share/vulkan/implicit_layer.d
  '';

  meta = {
    description = "ARM Mali Bifrost G31 proprietary GPU driver";
    platforms = [ "aarch64-linux" ];
    license = lib.licenses.unfree;
  };
}
