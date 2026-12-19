#!/usr/bin/env python3
import glob
import os
import re
import shutil
import subprocess
import sys

ROOTFS = os.path.abspath("./rootfs")
RT_BASE = os.path.join(ROOTFS, "opt/fedora-rt")
RT_LIB = os.path.join(RT_BASE, "lib64")
RT_INTERP = "/opt/fedora-rt/lib64/ld-linux-x86-64.so.2"
RT_RPATH = "/opt/fedora-rt/lib64"

def parse_runtime_packages(manifest_path):
    pkgs = []
    with open(manifest_path, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#") or line.startswith("@build:"):
                continue
            pkgs.extend(line.split())
    return pkgs

def is_elf(path):
    if os.path.islink(path) or not os.path.isfile(path):
        return False
    try:
        with open(path, "rb") as f:
            return f.read(4) == b"\x7fELF"
    except OSError:
        return False

def should_copy_rpm_file(p):
    # 只提取可执行程序、系统辅助程序、桌面/工具共享数据与配置；跳过文档和开发头文件
    skip_prefixes = ("/usr/share/doc", "/usr/share/man", "/usr/share/info", "/usr/share/locale", "/usr/include", "/usr/lib/.build-id")
    if p.startswith(skip_prefixes):
        return False
    allowed_prefixes = (
        "/usr/bin/",
        "/usr/sbin/",
        "/usr/libexec/",
        "/usr/lib/ostree/",
        "/usr/lib64/open-vm-tools/",
        "/usr/share/lxqt/",
        "/usr/share/applications/",
        "/usr/share/icons/",
        "/usr/share/mime/",
        "/usr/share/fonts/",
        "/usr/share/themes/",
        "/etc/xdg/lxqt/",
        "/etc/vmware-tools/",
        "/etc/containers/",
    )
    return p.startswith(allowed_prefixes)

def main():
    manifest = sys.argv[1] if len(sys.argv) > 1 else "fedora-packages.txt"
    pkgs = parse_runtime_packages(manifest)
    print(f"Importing runtime packages from {manifest}: {pkgs}")

    os.makedirs(RT_LIB, exist_ok=True)
    shutil.copy2("/lib64/ld-linux-x86-64.so.2", os.path.join(RT_LIB, "ld-linux-x86-64.so.2"))
    for nss in glob.glob("/usr/lib64/libnss_*.so*"):
        if os.path.isfile(nss):
            shutil.copy2(nss, os.path.join(RT_LIB, os.path.basename(nss)))

    # 1. 自动扫描 RPM 包内的可执行文件、插件及数据目录并复制到 rootfs
    elf_targets = set()
    for pkg in pkgs:
        res = subprocess.run(["rpm", "-ql", pkg], capture_output=True, text=True)
        if res.returncode != 0:
            print(f"Warning: rpm -ql {pkg} failed: {res.stderr.strip()}")
            continue
        for host_path in res.stdout.splitlines():
            host_path = host_path.strip()
            if not host_path or not should_copy_rpm_file(host_path):
                continue
            dst_path = os.path.join(ROOTFS, host_path.lstrip("/"))
            if os.path.isdir(host_path) and not os.path.islink(host_path):
                os.makedirs(dst_path, exist_ok=True)
                continue
            if not os.path.exists(host_path) and not os.path.islink(host_path):
                continue
            os.makedirs(os.path.dirname(dst_path), exist_ok=True)
            if os.path.islink(host_path):
                linkto = os.readlink(host_path)
                if os.path.lexists(dst_path):
                    os.unlink(dst_path)
                os.symlink(linkto, dst_path)
            elif os.path.isfile(host_path):
                shutil.copy2(host_path, dst_path)
                if is_elf(dst_path):
                    elf_targets.add((host_path, dst_path))

    # 补充显式工具与 symlinks
    if os.path.lexists(os.path.join(ROOTFS, "usr/libexec/podman/conmon")):
        os.unlink(os.path.join(ROOTFS, "usr/libexec/podman/conmon"))
    os.makedirs(os.path.join(ROOTFS, "usr/libexec/podman"), exist_ok=True)
    os.symlink("/usr/bin/conmon", os.path.join(ROOTFS, "usr/libexec/podman/conmon"))

    if os.path.exists(os.path.join(ROOTFS, "usr/bin/bootupctl")) and not os.path.lexists(os.path.join(ROOTFS, "usr/bin/bootupd")):
        os.symlink("bootupctl", os.path.join(ROOTFS, "usr/bin/bootupd"))

    # 复制 Qt6 插件目录到 /opt/fedora-rt/qt6/plugins
    qt_dst = os.path.join(RT_BASE, "qt6/plugins")
    if os.path.isdir("/usr/lib64/qt6/plugins"):
        shutil.copytree("/usr/lib64/qt6/plugins", qt_dst, dirs_exist_ok=True)
        for rd, _, fns in os.walk(qt_dst):
            for fn in fns:
                fp = os.path.join(rd, fn)
                if fn.endswith(".so") and is_elf(fp):
                    elf_targets.add((fp, fp))

    # 2. 递归收集所有 ELF 依赖的 Fedora 动态库到 /opt/fedora-rt/lib64
    copied_libs = set()
    for host_bin, _ in sorted(elf_targets):
        res = subprocess.run(["ldd", host_bin], capture_output=True, text=True)
        for line in res.stdout.splitlines():
            m = re.search(r"(\S+)\s+=>\s+(/\S+)", line)
            if not m:
                continue
            soname, real_src = m.group(1), os.path.realpath(m.group(2))
            if not os.path.exists(real_src):
                continue
            real_name = os.path.basename(real_src)
            dst_real = os.path.join(RT_LIB, real_name)
            if real_name not in copied_libs:
                shutil.copy2(real_src, dst_real)
                copied_libs.add(real_name)
            dst_soname = os.path.join(RT_LIB, soname)
            if soname != real_name and not os.path.exists(dst_soname):
                os.symlink(real_name, dst_soname)

    subprocess.check_call(["ldconfig", "-n", RT_LIB])
    os.chmod(RT_BASE, 0o755)
    os.chmod(RT_LIB, 0o755)

    # 3. 为所有提取的 ELF 可执行文件及插件写入隔离解释器与 RPATH
    patched_bins = 0
    for _, dst_bin in sorted(elf_targets):
        if not is_elf(dst_bin):
            continue
        has_interp = subprocess.run(["patchelf", "--print-interpreter", dst_bin], capture_output=True).returncode == 0
        if has_interp:
            subprocess.check_call([
                "patchelf", "--force-rpath",
                "--set-interpreter", RT_INTERP,
                "--set-rpath", RT_RPATH,
                dst_bin,
            ])
            patched_bins += 1
        else:
            subprocess.run(["patchelf", "--force-rpath", "--set-rpath", RT_RPATH, dst_bin], check=False)

    for fn in os.listdir(RT_LIB):
        fp = os.path.join(RT_LIB, fn)
        if fn != "ld-linux-x86-64.so.2" and is_elf(fp):
            subprocess.run(["patchelf", "--force-rpath", "--set-rpath", RT_RPATH, fp], check=False)

    print(f"Patched {patched_bins} executables and bundled {len(copied_libs)} libraries into {RT_LIB}")

if __name__ == "__main__":
    main()
