# 电路画板 PWA（初中物理电路实验室）

一个可直接安装到 Windows / 手机桌面的离线电学画板：自由连线搭串并联，实时读电压、电流、电功率与分压分流，能模拟电阻丝熔断与电池耗尽，内置公式面板和 4 套一键放入的实验电路。

## 目录结构

```
index.html            由 ../电路实验室.html 注入 PWA 标签后生成（不要手改）
manifest.webmanifest  应用清单（名称、图标、主题色、启动方式）
sw.js                 Service Worker（离线缓存）
icon-*.png            各尺寸图标（96 / 192 / 384 / 512 / maskable / apple-touch，与应用同级目录）
privacy.html          隐私说明页（商店提交需要可访问的链接）
build.ps1             重新生成 index.html
.github/workflows/    GitHub Pages 自动发布
STORE-GUIDE.md        从 GitHub 到 Microsoft Store 的完整步骤
```

## 本地预览

Service Worker 与 manifest 必须走 http（不能双击 file:// 打开）：

```powershell
cd 电路画板-上架包
npx serve .        # 或 python -m http.server 8080
```

打开 http://localhost:3000 ，Edge 地址栏右侧应出现「安装」图标。

## 改功能后重新生成

```powershell
pwsh -File .\build.ps1
```

它只做一件事：把上级目录的 `电路实验室.html` 复制一份并插入 manifest / 图标 / Service Worker 注册标签，所以功能永远以主文件为唯一来源。

## 线上地址

https://david20120323.github.io/circuit-board/
