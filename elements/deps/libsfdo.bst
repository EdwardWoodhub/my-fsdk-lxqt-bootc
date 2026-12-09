kind: meson

build-depends:
- junctions/freedesktop-sdk.bst:public-stacks/buildsystem-meson.bst

depends:
- junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
- junctions/freedesktop-sdk.bst:components/glib.bst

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
  url: https://gitlab.freedesktop.org/vyivel/libsfdo.git
  track: "v0.1.*"
  ref: 82115b19317f065ea3c4f52e62549bec81521203
