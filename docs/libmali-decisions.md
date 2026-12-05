# libmali decisions

Choices made while moving `pkgs/libmali` to the g29p1 userspace driver.

## Source

The source is JeffyCN/mirrors (libmali branch), the tree ROCKNIX builds for RK3326 in the RK3326 case of `projects/ROCKNIX/packages/graphics/libmali/package.mk`. ROCKNIX pairs it with the same `mali_kbase` rev as `pkgs/mali-kbase`. The g29p1 blob has naturally aligned sections, so patchelf 0.19 can set its RUNPATH.

## Blob variant

The meson build selects the blob from `gpu` and `platform`; `version` is not used. `platform` is left empty, which selects `libmali-bifrost-g31-g29p1.so`, the variant ROCKNIX ships. The `-gles` variant (no OpenCL or Vulkan, about 23 MB instead of 60 MB) is the alternative.

## Meson options

`wrappers` is a boolean in this tree and is set to `false`. The remaining options match the previous build.

## ROCKNIX patches

ROCKNIX applies two patches from `patches/next`. `001-map-loader-gap-at-runtime.patch` returns early on 64-bit and is not applied. `next.patch` removes the implicit Vulkan WSI layer and points the Vulkan ICD at `libMaliVulkan.so.1`; the ICD file already names `libMaliVulkan.so.1`, and `postInstall` removes the WSI layer library and manifest.

## RG28XX

ROCKNIX ships H700 with Panfrost only, so there is no reference pairing for libmali on the RG28XX.
