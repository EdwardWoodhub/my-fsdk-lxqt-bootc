kind: cmake

build-depends:
  - junctions/freedesktop-sdk.bst:public-stacks/buildsystem-cmake.bst
  - deps/lxqt-build-tools.bst

depends:
  - junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
  - junctions/freedesktop-sdk.bst:components/qt6.bst
  - deps/liblxqt.bst
  - deps/lxqt-session.bst
  - deps/labwc.bst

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
    url: https://github.com/lxqt/lxqt-wayland-session.git
    track: "0.1.*"
    ref: 0000000000000000000000000000000000000000
