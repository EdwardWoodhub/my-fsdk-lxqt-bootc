kind: oci

build-depends:
  - image/rootfs.bst

config:
  mode: oci
  images:
    - os: linux
      architecture: amd64
      layer:
        - image/rootfs.bst
