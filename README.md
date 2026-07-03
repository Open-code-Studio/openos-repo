# OpenOS 包仓库

基于 GitHub Pages 的 OpenOS 桌面包仓库。

## 添加仓库

```bash
opt repo add https://cangcang.github.io/openos-repo/
opt update
```

## 可用包

- `hello-openos` — OpenOS 桌面应用示例

## 结构

```
├── Packages.json          # 包索引
├── pool/                  # .opt 包文件存储
│   └── hello-openos_0.1.0_amd64.opt
└── scripts/
    └── build-index.sh     # 重新生成索引的脚本
```
