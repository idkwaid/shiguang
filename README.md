# 拾光（Lumo）· 本地私人沉浸式相册管理器

[![Android CI](https://github.com/idkwaid/shiguang/actions/workflows/android.yml/badge.svg)](https://github.com/idkwaid/shiguang/actions/workflows/android.yml)
[![Latest Release](https://img.shields.io/github/v/release/idkwaid/shiguang?include_prereleases)](https://github.com/idkwaid/shiguang/releases)

> 仓库：<https://github.com/idkwaid/shiguang> · 每次 push 自动构建 APK（Actions → Artifacts），打 `v*` tag 会自动发布 Release 并附 APK。

一个**完全本地运行**的 Android 相册 App：把手机里的文件夹或 ZIP / RAR / 7Z 压缩包加进来，用瀑布流和沉浸式全屏浏览，支持收藏、标签、那年今日、随机回忆、EXIF、智能清理、轻量编辑、私密图库与防截屏。

不联网、不上传、不依赖云服务；图片索引和缩略图都在本机。

## 当前状态

| 里程碑 | 内容 | 状态 |
|---|---|---|
| M0 | 工具链自举、工程骨架、可安装 APK | ✅ |
| M1 | 文件夹导入、自然排序、瀑布流、搜索、收藏、阅读进度 | ✅ |
| M2 | ZIP / RAR / 7Z 虚拟图库、密码、损坏包、缩略图 | ✅ |
| M3 | 下拉刷新、ContentObserver、后台周期扫描、权限重授权 | ✅ |
| M4 | 沉浸全屏、捏合/双击缩放、双指长按对比、缩略图导航、幻灯片、动态取色 | ✅ |
| M5 | 收藏跨库、标签、那年今日、随机回忆、失效收藏清理 | ✅ |
| M6 | EXIF 面板、重复/相似清理、旋转/裁剪/水印/备注、分享 | ✅ |
| M7 | 私密图库、PIN + 生物识别、FLAG_SECURE、后台自动上锁 | ✅ |
| M8 | 文档、验收清单、最终构建 | ✅ |
| v0.2.0 | 修复缩略图/预览全部解码失败；文件夹内压缩包识别；按目录结构分组导入 | ✅ |
| v0.3.0 | 修复杀进程后授权丢失；运行日志（查看/分享/崩溃落盘）；全屏改为中央点击呼出底部页码滑杆 | ✅ |
| v0.4.0 | 分组导入改为目录树层级图库；爱心移到图片右下角；删除探索/那年今日；随机跟随当前图库；清理移入设置 | ✅ |
| v0.5.0 | 缩略图清晰度可调（默认更快）；子图库直接以网格卡片展示；图库卡片显示数量+收藏；修复双指缩放被重置 | ✅ |
| v0.6.0 | 修复父图库混入子库图片（2620 张）；子图库缩略图优先解码；多选图库/图片；移动与删除可应用到实际文件夹 | ✅ |

功能逐条对照见 [docs/FEATURES.md](docs/FEATURES.md)，真机验收见 [docs/QA-checklist.md](docs/QA-checklist.md)。

## 自动构建 / 下载 APK

- 每次推送到 `main`：GitHub Actions 自动跑单元测试并构建 `app-debug.apk`，在 Actions 运行页的 **Artifacts → shiguang-debug-apk** 下载。
- 推送 `v*` tag：自动创建 GitHub Release，并把 APK 作为附件上传。
- 详细说明见 [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md)。

## 环境自举（本仓库自带工具链，不污染系统）

工具链**不在仓库里**，而是放在与项目同级的 `../android-toolchain/`（本机为 `/home/jin/workspace/android-toolchain`）：
JDK 21 + Android SDK 37.1 + Gradle 9.6 + Gradle 缓存都在这一个目录里，删掉它不影响源码。
如需换位置，设置环境变量 `ANDROID_TOOLCHAIN_DIR` 即可。

```bash
# 一键准备（幂等；默认装到 ../android-toolchain，已存在会跳过）
scripts/bootstrap-android.sh

# 之后每次构建
source scripts/env.sh
./gradlew :app:assembleDebug
```

产物：`app/build/outputs/apk/debug/app-debug.apk`（debug 签名，可直接侧载）。

```bash
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

如果用自己的 Android Studio：直接打开本目录即可（Gradle 9.6 / AGP 9.5.2 / JDK 21），`local.properties` 里的 `sdk.dir` 指向本机 SDK。

## 测试

```bash
source scripts/env.sh
./gradlew :app:testDebugUnitTest
```

覆盖：自然排序比较器与排序键一致性、MediaIds、EXIF 时间解析、LIKE 转义、Room DAO（收藏过滤/软删除/清理/搜索/自然排序）、pHash、编码边界等。
Robolectric 只跑 JVM 侧的 Android API；生物识别、防截屏、真实手势需要真机。

## 关键设计

- **图库 = 文件夹 / 压缩包**：压缩包内条目平铺展示，按“目录自然序 + 文件名自然序”排序；ZIP/7Z 直接用 SAF 文件描述符随机读取（不复制大文件），RAR 与加密 ZIP 复制到应用缓存后读取。
- **分组导入 = 目录树镜像**：选中文件夹后建一个顶层图库，内部子目录/压缩包成为它的子图库；每个节点只扫描自己的直接图片。打开图库时子图库与照片在同一个网格里展示。整体导入仍保持单库递归平铺。数据库 v4 带迁移（v1→v4），升级不清数据。
- **缩略图清晰度**：可在设置里选 256/384/512px；默认低清换速度，切换后自动清缓存并重建。
- **多选与文件操作**：首页/图库页支持多选图库或图片，批量收藏/移动/删除；设置里的「移动/删除应用到实际文件夹」决定是否改动真实文件（顶层图库永不整棵删除，压缩包内只改索引）。
- **软删除**：源文件消失时条目标记 `isPresent = 0`，收藏页显示灰占位；“清理失效收藏”才真正删除。
- **扫描与富化分离**：扫描只建索引（名称/大小/时间），EXIF、尺寸、缩略图、pHash 由后台串行补齐，避免大图库卡顿。
- **防截屏**：只对私密图库与私密空间启用 `FLAG_SECURE`，普通图库不限制截屏。
- **运行日志**：关键链路（授权、扫描、压缩包、缩略图、预览失败）写 `filesDir/logs/lumo.log`，崩溃堆栈也会落盘；设置页可查看/分享/清空。
- **全屏查看**：极简——顶部页码、点击中央唤出底部页码滑杆；编辑/信息入口在网格长按菜单，避免遮挡图片。
- **密码**：PBKDF2-HMAC-SHA256（150k 迭代、16 字节随机盐），只存哈希；忘记密码只能重置。密码与压缩包密码都**只存在内存**，进程被杀即失效。

## 已知限制

- 不处理视频、RAW；HEIC 解码取决于设备系统是否支持。
- RAR / 加密 ZIP 需要先复制到应用缓存（同尺寸占用），普通 ZIP / 7Z 不复制。
- 压缩包内文件**不能单独删除**（不改写压缩包），清理时只能“移出索引”。
- 编辑只另存副本，永不覆盖原图；裁剪为预设比例，暂无自由拖拽裁剪框。
- 全屏不再提供幻灯片/缩略图导航/收藏按钮（按 v0.3.0 需求精简）；收藏、编辑、信息、分享、删除仍在网格长按菜单。
- 底部导航为实色（Haze 毛玻璃未启用）；缩略图→全屏为淡入过渡（未做共享元素）。
- 私密图库是应用内隐藏 + 门禁 + 防截屏，不做文件级加密，也不能阻止另一台手机拍屏。
- 旧版本整体导入的图库不会自动拆分：长按移除（不删源文件）后重新分组导入才能得到层级结构。
- 随机只在当前图库的“直接内容”里抽，不会进入更深层子图库。
- 全屏不提供幻灯片/缩略图导航；编辑、信息、分享、删除在网格长按菜单。
- 关闭「应用到实际文件夹」时，移动/删除只改索引；之后重新扫描可能把移动过的图片恢复到原图库。
- 顶层图库与压缩包内部文件不支持物理移动/删除，只调整索引。
- 无云同步、无多用户。

## 目录

```
app/src/main/java/dev/lumo/gallery/
├─ core/model           领域模型
├─ core/data/db         Room 实体 / DAO / 数据库
├─ core/data/source     SAF 遍历、媒体流、压缩包流
├─ core/data/scan       文件夹/压缩包扫描、索引写入、后台 Worker
├─ core/data/repo       仓库层（图库/媒体/设置）
├─ core/archive         ZIP/RAR/7Z 读取器与缓存
├─ core/image           缩略图、EXIF、pHash、调色板
├─ core/security        PIN、生物识别、防截屏
├─ core/ui             主题、通用组件（瀑布流缩略图/图库卡片/可缩放全屏图）
├─ navigation           NavHost 与路由
└─ feature/*            首页/图库/查看器/搜索/收藏/标签/时光机/清理/编辑/私密/设置
```
