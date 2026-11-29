# 从 GitHub 到 Microsoft Store：完整上架步骤

先说清楚一件事：**GitHub 只能"托管"，不能"提交商店"**。真正的链路是——

```
本文件夹里的文件  →  GitHub 仓库 + Pages（得到 https 网址）
                  →  PWABuilder 输入网址，导出 MSIX 安装包（并填商店身份信息）
                  →  Microsoft Partner Center 上传 MSIX、填资料、提交认证
                  →  通过后自动出现在 Microsoft Store
```

下面每一步都写清楚了要填什么、坑在哪。总共约 1–2 小时操作 + 1–3 天微软认证。

---

## 第 0 步：确认包内文件齐全

```
电路画板-上架包\
├─ index.html            ← 应用本体（由 build.ps1 从 ../电路实验室.html 生成）
├─ manifest.webmanifest  ← 应用清单
├─ sw.js                 ← 离线缓存
├─ icon-*.png           ← 96/192/384/512/maskable/apple-touch 图标（与应用同级）
├─ privacy.html          ← 隐私说明（商店必填链接）
├─ screenshot-1.png / screenshot-2.png  ← 商店截图素材
├─ README.md
└─ .github\workflows\pages.yml  ← 可选，自动发布
```

改过主文件后，先执行一次 `pwsh -File .\build.ps1` 重新生成 index.html。

---

## 第 1 步：上传到 GitHub

本机没有安装 git，所以有两条路，**推荐 A（不用装任何东西）**：

### A. 网页上传（最简单）

1. 打开 https://github.com/new ，仓库名填 `circuit-board`（或 `dianlu-board`），选 **Public**（Pages 免费版需要公开仓库），不要勾选任何初始化文件，创建。
2. 进仓库 → 点 **Add file → Upload files**。
3. 把 `电路画板-上架包` **里面的内容**（不是文件夹本身）全选拖进去：`index.html`、`manifest.webmanifest`、`sw.js`、`privacy.html`、`README.md`、`icons` 文件夹、`store` 文件夹。
4. 底部 Commit changes。
5. `.github` 文件夹网页上传时可能被忽略——**不影响**，第 2 步用"分支发布"就不需要它。

> 也可以装 GitHub Desktop（图形化，无需命令行）拖进去发布，效果相同。

### B. 命令行（愿意装 Git 的话）

装 Git for Windows 后：

```powershell
cd "C:\Users\David\Doubao\chats\2026-11-28\new-chat-1\电路画板-上架包"
git init -b main
git add .
git commit -m "电路画板 PWA first release"
git remote add origin https://github.com/<你的用户名>/circuit-board.git
git push -u origin main
```

---

## 第 2 步：开启 GitHub Pages，拿到线上网址

1. 仓库 → **Settings → Pages**。
2. **Source** 选 `Deploy from a branch`；**Branch** 选 `main`，目录选 `/ (root)`，Save。
3. 等 1–2 分钟，页面顶部出现网址，形如：

```
https://<用户名>.github.io/circuit-board/
```

**打开验证**：页面正常显示「电路画板」；Edge 地址栏右侧出现 ⊕「安装」图标，说明 PWA 合格。
（若没出现，等几分钟或按 Ctrl+F5；`manifest.webmanifest` 和 `sw.js` 能直接访问到才是关键。）

> 想用自动发布：Settings → Pages → Source 选 `GitHub Actions`，`.github\workflows\pages.yml` 就会在每次 push 后自动部署。两种方式二选一。

---

## 第 3 步：PWABuilder 生成 MSIX

1. 打开 https://www.pwabuilder.com ，输入第 2 步的网址，点 Start。
2. 先看 Report card：Manifest / Service Worker / HTTPS 三项都要是绿色。有红色项按提示补齐（本项目已满足，图标和离线缓存都做了）。
3. 点 **Package for stores → Windows → Generate Package**。
4. 表单需要三个值，先**别关页面**，去第 4 步的 Partner Center 取，再回来填：

| PWABuilder 字段 | 含义 | 在哪取 |
|---|---|---|
| Package ID | 应用唯一标识，形如 `12345Publisher.CircuitBoard` | Partner Center → 产品 → 产品标识（Product identity） |
| Publisher ID | 形如 `CN=1A2B3C4D-....` | 同上 |
| Publisher Display Name | 商店显示的开发者名 | 同上 |

5. 下载生成的 zip，里面有 `*.msix`、`*.appxupload`、`*.appxmanifest`、证书。**提交商店只需要 `.msix`（或 `.appxupload`）**，证书是给自己本地安装测试用的。

> 不想马上做这一步也行：先做第 4 步建立产品，拿到身份信息再回来生成。

---

## 第 4 步：Microsoft Partner Center 提交

### 4.1 注册开发者账号（只用一次）

1. 打开 https://partner.microsoft.com/dashboard ，用你的微软账号登录。
2. 选 **Windows & Xbox → 创建应用**，会引导注册开发者账号。
3. 个人开发者注册费**一次性约 19 美元**（地区不同略有差异），需要：
   - 真实姓名、地址、电话（要与证件一致）；
   - 身份证 / 护照照片做身份验证（通常 1–3 个工作日）；
   - 可收款的税号信息（个人可填身份证号）。
4. 审核通过后才能创建应用。**账号名（Publisher Display Name）一旦定下，商店里就显示这个，想好再填。**

### 4.2 创建应用 + 预留名称

1. Partner Center → **应用和游戏 → 新建产品 → MSIX 或 PWA 应用**。
2. 预留名称：`电路画板`（若被占用，试 `电路画板 · 初中物理`）。
3. 进入产品页 → **产品管理 → 产品标识**，把 Package ID / Publisher ID / Publisher Display Name **原样抄到 PWABuilder**（区分大小写，错一个字符安装会失败）。
4. 回 PWABuilder 生成 MSIX，下载。

### 4.3 上传与填写

| 项目 | 怎么填 |
|---|---|
| 程序包 | 上传 PWABuilder 给的 `.msix`；系统会自动读取版本号、架构（x64/arm64） |
| 商店列表 | 显示名称、简短描述（≤200 字）、详细描述；分类选 **教育**；至少 1 张截图（用 `store\screenshot-1.png`，1440×900 合格），建议再传 `screenshot-2.png` |
| 隐私政策 URL | `https://<用户名>.github.io/circuit-board/privacy.html` |
| 年龄分级 | 填问卷，全部选"否"，最终应是 3+ |
| 定价与可用性 | 免费；市场至少勾选中国 + 美国（可全选） |
| 属性 | 类别 Education；系统要求可选 "Windows 10 版本 1809 或更高" |
| 提交选项 | 认证后自动发布 |

### 4.4 提交认证

点 **提交以供认证**。流程：预检（几分钟）→ 认证测试（**通常 1–3 个工作日，最长约 7 天**）→ 通过后自动上架。被拒会给出原因，按提示改完重新提交即可（常见拒因：启动白屏、缺少隐私政策、描述与实际功能不符——本项目都已规避）。

---

## 常见问题

**Q：GitHub Pages 在国内访问慢/打不开，会影响商店审核吗？**
微软审核在美国网络访问，一般没问题。但如果担心长期可用性，可以把同一份文件再挂到国内可访问的静态托管（如 Cloudflare Pages、Vercel），在 PWABuilder 里换网址重新生成即可，商店里更新也走同一流程（提高版本号 → 重新生成 → 上传新 MSIX）。

**Q：以后改了电路画板功能怎么更新？**
`pwsh -File .\build.ps1` → 把 index.html 重新上传覆盖 GitHub → Pages 自动更新网页版 → 商店版需要把 `manifest.webmanifest` / 应用版本号 +1，重新用 PWABuilder 打包并上传新 MSIX（提审一般 1 天内过）。

**Q：必须上架商店吗？**
不必须。PWA 直接在 Edge 里点「安装」，就能得到一个独立窗口的桌面应用，功能与商店版完全一致，只是不走商店审核、不出现在商店搜索里。想先给同事/学生用，这一步就够了。

**Q：MSIX 本地安装提示证书不受信任？**
PWABuilder 附带的测试证书只用于本机自测：双击 `.cer` → 安装证书 → 本地计算机 → 受信任的根证书颁发机构。商店分发不需要这一步，微软会用商店证书重签。
