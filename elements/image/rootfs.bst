kind: compose

build-depends:
- junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
- junctions/freedesktop-sdk.bst:components/linux.bst
- junctions/freedesktop-sdk.bst:components/systemd.bst
- junctions/freedesktop-sdk.bst:components/dbus.bst
- junctions/freedesktop-sdk.bst:components/networkmanager.bst
- junctions/freedesktop-sdk.bst:components/pipewire.bst
- junctions/freedesktop-sdk.bst:components/flatpak.bst
- junctions/freedesktop-sdk.bst:components/xwayland.bst
- deps/wlroots.bst
- deps/seatd.bst
- deps/labwc.bst
- deps/lxqt-session.bst
- deps/lxqt-wayland-session.bst
- deps/lxqt-panel.bst
- deps/pcmanfm-qt.bst
- deps/qterminal.bst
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
