kind: meson

build-depends:
- junctions/freedesktop-sdk.bst:public-stacks/buildsystem-meson.bst
- junctions/freedesktop-sdk.bst:components/wayland-protocols.bst
- junctions/freedesktop-sdk.bst:components/hwdata.bst

depends:
- junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
- junctions/freedesktop-sdk.bst:components/wayland.bst
- junctions/freedesktop-sdk.bst:components/libinput.bst
- junctions/freedesktop-sdk.bst:components/mesa-headers.bst
- junctions/freedesktop-sdk.bst:components/libdrm.bst
- deps/libdisplay-info.bst
- deps/seatd.bst
- junctions/freedesktop-sdk.bst:components/pixman.bst
- junctions/freedesktop-sdk.bst:components/libxkbcommon.bst
- junctions/freedesktop-sdk.bst:components/systemd-libs.bst
- junctions/freedesktop-sdk.bst:components/xorg-lib-xcb.bst
- junctions/freedesktop-sdk.bst:components/xcb-util-wm.bst
- junctions/freedesktop-sdk.bst:components/xwayland.bst

variables:
  meson-local: >-
    -Dexamples=false
    -Dwerror=false
    -Dxwayland=enabled
    -Dbackends=drm,libinput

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
  url: https://gitlab.freedesktop.org/wlroots/wlroots.git
  track: "0.18.*"
  ref: f0ae9dffdba6246e0d36b36ddd46df0520af8125

config:
  install-commands:
    (>):
    - |
      echo "=== Installed files in %{install-root} ==="
      find "%{install-root}" -maxdepth 4
