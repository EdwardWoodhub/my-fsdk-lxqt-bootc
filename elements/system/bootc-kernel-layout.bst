kind: script

build-depends:
- junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
- junctions/freedesktop-sdk.bst:components/linux.bst

config:
  commands:
  - |
    KVER=$(ls /usr/lib/modules | head -n 1)
    mkdir -p "%{install-root}/usr/lib/modules/${KVER}"
    if [ -f /boot/vmlinuz ]; then
      cp -a /boot/vmlinuz "%{install-root}/usr/lib/modules/${KVER}/vmlinuz"
    fi
