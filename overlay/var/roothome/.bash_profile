if [ "$(tty)" = "/dev/tty1" ] && [ -z "$WAYLAND_DISPLAY" ]; then
  export XDG_RUNTIME_DIR="/run/user/$(id -u)"
  mkdir -p "$XDG_RUNTIME_DIR" && chmod 0700 "$XDG_RUNTIME_DIR"
  rm -f "$XDG_RUNTIME_DIR"/wayland-*
  export LANG=C.UTF-8
  export XDG_CURRENT_DESKTOP=LXQt
  export XDG_SESSION_TYPE=wayland
  export QT_QPA_PLATFORM=wayland
  export QT_PLUGIN_PATH=/opt/fedora-rt/qt6/plugins
  export QT_QPA_PLATFORMTHEME=lxqt
  export XDG_DATA_DIRS="/usr/local/share:/usr/share:/opt/fedora-rt/share"
  export XDG_CONFIG_DIRS="/etc/xdg:/opt/fedora-rt/etc/xdg"
  export WLR_RENDERER=pixman
  export WLR_NO_HARDWARE_CURSORS=1
  export WLR_DRM_NO_ATOMIC=1
  exec dbus-run-session labwc -S lxqt-session
fi
