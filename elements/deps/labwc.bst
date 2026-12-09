kind: meson

build-depends:
- junctions/freedesktop-sdk.bst:public-stacks/buildsystem-meson.bst
- junctions/freedesktop-sdk.bst:components/wayland-protocols.bst

depends:
- junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
- junctions/freedesktop-sdk.bst:components/wayland.bst
- junctions/freedesktop-sdk.bst:components/libinput.bst
- junctions/freedesktop-sdk.bst:components/pango.bst
- junctions/freedesktop-sdk.bst:components/glib.bst
- deps/wlroots.bst

variables:
  meson-local: >-
    -Dxwayland=enabled

sources:
- kind: git_repo
  url: https://github.com/labwc/labwc.git
  track: "0.8.*"
  ref: 9af441ecd36bbee66d4df46baa7b482872d989f2
