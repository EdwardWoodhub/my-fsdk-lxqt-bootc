kind: manual

depends:
  - junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst

config:
  install-commands:
    - |
      mkdir -p %{install-root}/usr/lib %{install-root}/etc/xdg/labwc
      cat << 'INNER' > %{install-root}/usr/lib/os-release
      NAME="my-fsdk-lxqt-bootc"
      ID=my-fsdk-lxqt-bootc
      PRETTY_NAME="Freedesktop SDK LXQt + labwc (bootc)"
      HOME_URL="https://github.com/EdwardWoodhub/my-fsdk-lxqt-bootc"
      INNER

      cat << 'INNER' > %{install-root}/etc/xdg/labwc/autostart
      lxqt-panel &
      pcmanfm-qt --desktop --profile=lxqt &
      lxqt-notificationd &
      INNER
