kind: meson

build-depends:
- junctions/freedesktop-sdk.bst:public-stacks/buildsystem-meson.bst
- junctions/freedesktop-sdk.bst:components/wayland-protocols.bst

depends:
- junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
- junctions/freedesktop-sdk.bst:components/wayland.bst
- junctions/freedesktop-sdk.bst:components/libinput.bst
- junctions/freedesktop-sdk.bst:components/mesa-headers.bst
- junctions/freedesktop-sdk.bst:components/pixman.bst
- junctions/freedesktop-sdk.bst:components/libxkbcommon.bst

variables:
  meson-local: >-
    -Dexamples=false
    -Dxwayland=enabled

sources:
- kind: git_repo
  url: https://gitlab.freedesktop.org/wlroots/wlroots.git
  track: "0.18.*"
  ref: f0ae9dffdba6246e0d36b36ddd46df0520af8125
