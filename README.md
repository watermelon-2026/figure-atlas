# Figure Atlas 科研绘图灵感库

[打开图库](https://watermelon-2026.github.io/figure-atlas/)

浏览论文插图，按学科、图形类型和设计亮点筛选。收藏保存在当前浏览器中。

「网站作者孩童时期画的图」收录了 24 张图，包括 3 张地图、4 张示意图或技术路线图，以及 17 个附 R 脚本的绘图示例。其中 3 个示例也提供 Python 脚本。配套文件按期号存放在 [resources/author-figures](resources/author-figures/)，也可在图例详情页下载。

网站由 HTML、CSS、JavaScript 和图片组成。GitHub Pages 从发布分支的根目录读取网页；新版提交到该分支后，网站自动更新。

发布新的图库内容或页面改动前，在仓库根目录运行 `python3 scripts/stamp_release.py`，将生成的 `index.html` 和 `version.json` 与改动一并提交。网站打开或回到前台时会检查版本，发现更新就用原网址加载新版。替换已有图片时请使用新文件名，并在 `assets/figures.js` 中更新对应路径。

图库改编自 [Top-Conf Figure Gallery](https://github.com/qwdwqfwq/topconf-paper-figure-gallery)。代码许可和出处见 [LICENSE](LICENSE) 与 [NOTICE.md](NOTICE.md)。论文插图的来源与许可见单张图的详情；代码许可不适用于论文插图。
