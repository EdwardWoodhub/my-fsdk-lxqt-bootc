kind: meson

build-depends:
- junctions/freedesktop-sdk.bst:public-stacks/buildsystem-meson.bst
- junctions/freedesktop-sdk.bst:components/hwdata.bst

depends:
- junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst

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
  url: https://gitlab.freedesktop.org/emersion/libdisplay-info.git
  track: "0.2.*"
  ref: 66b802d05b374cd8f388dc6ad1e7ae4f08cb3300
