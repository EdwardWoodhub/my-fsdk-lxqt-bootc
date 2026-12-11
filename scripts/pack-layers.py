#!/usr/bin/env python3
import os
import pickle
import stat
import subprocess
import sys

ROOTFS = os.path.abspath("./rootfs")

def snapshot(root):
    """记录 rootfs 中所有目录、目录软链接、文件及文件软链接"""
    snap = {}
    for dirpath, dirnames, filenames in os.walk(root, followlinks=False):
        rel_dir = os.path.relpath(dirpath, root)
        if rel_dir != ".":
            st = os.lstat(dirpath)
            snap[rel_dir] = ("dir", st.st_mode, 0, 0, "")
        for dname in dirnames:
            full = os.path.join(dirpath, dname)
            st = os.lstat(full)
            if stat.S_ISLNK(st.st_mode):
                rel = os.path.relpath(full, root)
                snap[rel] = ("link", st.st_mode, 0, 0, os.readlink(full))
        for fname in filenames:
            full = os.path.join(dirpath, fname)
            rel = os.path.relpath(full, root)
            st = os.lstat(full)
            if stat.S_ISLNK(st.st_mode):
                snap[rel] = ("link", st.st_mode, 0, 0, os.readlink(full))
            else:
                snap[rel] = ("file", st.st_mode, st.st_size, st.st_mtime_ns, "")
    return snap

def write_layer_tar(prev_snap, curr_snap, out_tar):
    """仅将相比上一快照新增或发生变更的路径打包进当前层 tar"""
    changed = []
    for rel, meta in sorted(curr_snap.items()):
        if prev_snap.get(rel) != meta:
            if meta[0] == "dir" and rel in prev_snap:
                continue
            changed.append(rel)

    list_file = out_tar + ".list"
    with open(list_file, "w", encoding="utf-8") as f:
        for item in changed:
            f.write(item + "\n")

    cmd = [
        "tar",
        "--no-recursion",
        "--numeric-owner",
        "--owner=0",
        "--group=0",
        "--mtime=@0",
        "-cf", out_tar,
        "-C", ROOTFS,
        "-T", list_file,
    ]
    subprocess.check_call(cmd)
    os.remove(list_file)
    size_mb = os.path.getsize(out_tar) / (1024 * 1024)
    print(f"Packed {out_tar}: {len(changed)} entries ({size_mb:.2f} MB)")

if __name__ == "__main__":
    mode = sys.argv[1]
    if mode == "snap":
        snap_file = sys.argv[2]
        with open(snap_file, "wb") as f:
            pickle.dump(snapshot(ROOTFS), f)
        print(f"Saved snapshot -> {snap_file}")
    elif mode == "diff":
        prev_file, curr_file, out_tar = sys.argv[2], sys.argv[3], sys.argv[4]
        with open(prev_file, "rb") as f:
            prev_snap = pickle.load(f)
        with open(curr_file, "rb") as f:
            curr_snap = pickle.load(f)
        write_layer_tar(prev_snap, curr_snap, out_tar)
