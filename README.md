# Clean Version Copy

一个轻量级 PowerShell 工具，用于创建“下一版本源码目录”，自动排除依赖、构建产物、缓存和敏感配置文件。

适合这类场景：

- 每次改进都要开新目录。
- 原版目录只读，不直接覆盖。
- 不想把 `node_modules`、`release`、`dist`、旧 zip、旧 exe 反复复制。
- 想保留每个阶段的源码，方便回退和对比。

## 快速开始

```powershell
powershell -ExecutionPolicy Bypass -File .\create-next-version.ps1 `
  -SourcePath "C:\Projects\my-app-v1" `
  -TargetPath "C:\Projects\my-app-v2"
```

预览模式，不实际复制：

```powershell
powershell -ExecutionPolicy Bypass -File .\create-next-version.ps1 `
  -SourcePath "C:\Projects\my-app-v1" `
  -TargetPath "C:\Projects\my-app-v2" `
  -DryRun
```

目标目录已存在时，确认替换：

```powershell
powershell -ExecutionPolicy Bypass -File .\create-next-version.ps1 `
  -SourcePath "C:\Projects\my-app-v1" `
  -TargetPath "C:\Projects\my-app-v2" `
  -Force
```

## 默认排除内容

目录：

- `.git`
- `.worktrees`
- `node_modules`
- `release`
- `dist`
- `build`
- `.electron-dist`
- `__pycache__`
- `.pytest_cache`
- `.venv`
- `venv`

文件：

- `.env`
- `.env.*`
- `*.zip`
- `*.exe`
- `*.msi`
- `*.log`
- `*.tmp`
- `*.bak`
- `*.pyc`
- `*.pyo`
- `*.key`
- `*.pem`
- `id_rsa`
- `id_ed25519`

## 自定义排除规则

复制 `examples\exclude.example.txt` 后按需修改：

```powershell
powershell -ExecutionPolicy Bypass -File .\create-next-version.ps1 `
  -SourcePath "C:\Projects\my-app-v1" `
  -TargetPath "C:\Projects\my-app-v2" `
  -ExcludeFile ".\my-exclude.txt"
```

规则说明：

- 空行会被忽略。
- `#` 开头是注释。
- 以 `/` 或 `\` 结尾的规则按目录处理。
- 带 `*` 或扩展名的规则按文件处理。
- 普通名称会同时按目录名和文件名处理。

## 输出

复制完成后，目标目录会自动生成：

```text
VERSION_NOTES.md
```

里面记录来源目录、目标目录、创建时间和排除规则。

## 测试

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\run-tests.ps1
```

## 安全说明

默认不会复制 `.env`、密钥文件、证书私钥和常见敏感文件。开源或分享项目前，仍建议人工检查目标目录。

