kind: cmake

build-depends:
  - junctions/freedesktop-sdk.bst:public-stacks/buildsystem-cmake.bst
  - deps/lxqt-build-tools.bst

depends:
  - junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
  - junctions/freedesktop-sdk.bst:components/qt6.bst
  - junctions/freedesktop-sdk.bst:components/layer-shell-qt.bst
  - deps/liblxqt.bst
  - deps/libqtxdg.bst

variables:
  cmake-local: >-
    -DCMAKE_BUILD_TYPE=Release
    -DUSE_WAYLAND=ON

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
    url: https://github.com/lxqt/lxqt-panel.git
    track: "2.1.*"
    ref: 0000000000000000000000000000000000000000
