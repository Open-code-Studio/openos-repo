#!/bin/bash
# openos-repo 索引重建脚本
# 用法: ./scripts/build-index.sh
# 自动扫描 pool/ 目录下的 .opt 文件，生成 Packages.json

set -e
cd "$(dirname "$0")/.."

python3 << 'PYEOF'
import json, hashlib, os, glob

packages = []
pool_dir = "pool"

for opt_path in sorted(glob.glob(f"{pool_dir}/*.opt")):
    filename = os.path.basename(opt_path)
    pkg_size = os.path.getsize(opt_path)
    with open(opt_path, "rb") as f:
        pkg_hash = hashlib.sha256(f.read()).hexdigest()
    
    # 从文件名解析基本信息
    parts = filename.replace(".opt", "").split("_")
    name = parts[0] if len(parts) > 0 else filename
    version = parts[1] if len(parts) > 1 else "0.0.0"
    arch = parts[2] if len(parts) > 2 else "amd64"

    pkg = {
        "name": name,
        "version": version,
        "description": f"{name} - OpenOS Desktop Application",
        "section": "utils",
        "maintainer": "OpenOS <packages@openos.org>",
        "license": "GPL-3.0-only",
        "architecture": arch,
        "package_size": pkg_size,
        "installed_size": pkg_size * 3,
        "filename": filename,
        "sha256": pkg_hash,
        "depends": [],
        "provides": [],
        "priority": "optional",
        "tags": [],
        "origin": "openos-community",
        "homepage": "",
        "app_type": "gui",
        "runtime": "native",
        "categories": ["Utility"],
        "permissions": [],
        "chromium_features": [],
    }
    packages.append(pkg)
    print(f"  📦 {name} v{version} ({arch}) — {pkg_size} bytes")

index = {
    "origin": "openos-community",
    "label": "OpenOS Community Repository",
    "description": "OpenOS 官方社区包仓库",
    "components": ["main"],
    "architectures": sorted(set(p["architecture"] for p in packages)),
    "packages": packages,
    "index_sha256": "",
    "generated_at": "2026-07-03T12:00:00Z",
}

idx_json = json.dumps(index, indent=2, ensure_ascii=False)
idx_hash = hashlib.sha256(idx_json.encode()).hexdigest()
index["index_sha256"] = idx_hash

with open("Packages.json", "w") as f:
    f.write(json.dumps(index, indent=2, ensure_ascii=False))

print(f"\n✅ Packages.json 已生成 — {len(packages)} 个包")
PYEOF
