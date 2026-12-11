if [ "$(tty)" = "/dev/tty1" ] && [ -z "$WAYLAND_DISPLAY" ]; then
  export XDG_RUNTIME_DIR="/run/user/$(id -u)"
  mkdir -p "$XDG_RUNTIME_DIR" && chmod 700 "$XDG_RUNTIME_DIR"
  export XDG_CURRENT_DESKTOP=LXQt
  export QT_QPA_PLATFORM=wayland
  export QT_PLUGIN_PATH=/opt/fedora-rt/qt6/plugins
  export WLR_RENDERER=pixman
  exec dbus-run-session labwc -s startlxqt
fi
