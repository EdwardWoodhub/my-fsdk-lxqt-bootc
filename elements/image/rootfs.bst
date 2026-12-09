kind: compose

build-depends:
- junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst

depends:
- junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
- junctions/freedesktop-sdk.bst:components/linux.bst
- junctions/freedesktop-sdk.bst:components/systemd.bst
- junctions/freedesktop-sdk.bst:components/networkmanager.bst
- junctions/freedesktop-sdk.bst:components/pipewire.bst
- junctions/freedesktop-sdk.bst:components/flatpak.bst
- junctions/freedesktop-sdk.bst:components/xwayland.bst
- deps/wlroots.bst
- deps/labwc.bst
- system/rootfs-config.bst
- system/bootc-kernel-layout.bst

config:
  include:
  - runtime
  - orphans
  exclude:
  - devel
  - debug
  include-orphans: True
