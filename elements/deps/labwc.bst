kind: meson

build-depends:
- junctions/freedesktop-sdk.bst:public-stacks/buildsystem-meson.bst
- junctions/freedesktop-sdk.bst:components/wayland-protocols.bst

depends:
- junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
- junctions/freedesktop-sdk.bst:components/wayland.bst
- junctions/freedesktop-sdk.bst:components/libinput.bst
- junctions/freedesktop-sdk.bst:components/libdrm.bst
- deps/libdisplay-info.bst
- deps/seatd.bst
- junctions/freedesktop-sdk.bst:components/pixman.bst
- junctions/freedesktop-sdk.bst:components/libxkbcommon.bst
- junctions/freedesktop-sdk.bst:components/systemd-libs.bst
- junctions/freedesktop-sdk.bst:components/cairo.bst
- junctions/freedesktop-sdk.bst:components/pango.bst
- junctions/freedesktop-sdk.bst:components/glib.bst
- junctions/freedesktop-sdk.bst:components/libxml2.bst
- junctions/freedesktop-sdk.bst:components/libpng.bst
- junctions/freedesktop-sdk.bst:components/librsvg.bst
- junctions/freedesktop-sdk.bst:components/xorg-lib-xcb.bst
- junctions/freedesktop-sdk.bst:components/xcb-util-wm.bst
- junctions/freedesktop-sdk.bst:components/xwayland.bst
- deps/libsfdo.bst
- deps/wlroots.bst

variables:
  meson-local: >-
    -Dxwayland=enabled

public:
  bst:
    split-rules:
      devel:
      - /usr/include/**
      - /usr/lib/pkgconfig/**
      - /usr/lib/*.a
      runtime:
      - /**
sources:
- kind: git_repo
  url: https://github.com/labwc/labwc.git
  track: "0.8.*"
  ref: 9af441ecd36bbee66d4df46baa7b482872d989f2

config:
  install-commands:
    (>):
    - |
      echo "=== Installed files in %{install-root} ==="
      find "%{install-root}" -maxdepth 4
