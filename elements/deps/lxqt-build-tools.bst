kind: cmake

build-depends:
  - junctions/freedesktop-sdk.bst:public-stacks/buildsystem-cmake.bst

depends:
  - junctions/freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
  - junctions/freedesktop-sdk.bst:components/qt6.bst

sources:
  - kind: git_repo
    url: https://github.com/lxqt/lxqt-build-tools.git
    track: "2.1.*"
    ref: 0000000000000000000000000000000000000000
