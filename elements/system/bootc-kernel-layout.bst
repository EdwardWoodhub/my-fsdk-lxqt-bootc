kind: script

build-depends:
- junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
- junctions/freedesktop-sdk.bst:components/linux.bst

config:
  commands:
  - |
    set -eux
    ls -la /boot /usr/lib/modules || true
    KVER=$(ls /usr/lib/modules | head -n 1)
    mkdir -p "%{install-root}/usr/lib/modules/${KVER}"
    if [ -f /boot/vmlinuz ]; then
      cp -a /boot/vmlinuz "%{install-root}/usr/lib/modules/${KVER}/vmlinuz"
    elif ls /boot/vmlinuz-* >/dev/null 2>&1; then
      cp -a /boot/vmlinuz-* "%{install-root}/usr/lib/modules/${KVER}/vmlinuz"
    elif [ -f "/usr/lib/modules/${KVER}/vmlinuz" ]; then
      cp -a "/usr/lib/modules/${KVER}/vmlinuz" "%{install-root}/usr/lib/modules/${KVER}/vmlinuz"
    else
      echo "ERROR: vmlinuz not found under /boot or /usr/lib/modules/${KVER}"
      find /boot /usr/lib/modules -maxdepth 3
      exit 1
    fi
