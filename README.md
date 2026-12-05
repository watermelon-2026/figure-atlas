# Figure Atlas 科研绘图灵感库

[打开图库](https://watermelon-2026.github.io/figure-atlas/)

浏览论文插图，按学科、图形类型和设计亮点筛选。收藏保存在当前浏览器中。

「网站作者孩童时期画的图」收录了 24 张图，包括 3 张地图、4 张示意图或技术路线图，以及 17 个附 R 脚本的绘图示例。其中 3 个示例也提供 Python 脚本。配套文件按期号存放在 [resources/author-figures](resources/author-figures/)，也可在图例详情页下载。

网站由 HTML、CSS、JavaScript 和图片组成。GitHub Pages 从发布分支的根目录读取网页；新版提交到该分支后，网站自动更新。

更新图例或分类时，修改 `assets/figures.js`。发布前，在仓库根目录运行 `python3 scripts/stamp_release.py`，随源码一并提交生成的首页、`version.json`、`figures.json`、`figures/`、`sitemap.xml` 和 `llms.txt`。首页卡片、独立详情页与 JSON 由同一份数据生成。图库首页回到前台时会继续检查版本和加载更新。替换已有图片时请使用新文件名，并同步更新数据中的图片路径。

关闭 JavaScript 后，仍可从首页浏览图例并打开独立详情页。可直接读取的入口包括 [图例数据](https://watermelon-2026.github.io/figure-atlas/figures.json)、[站点地图](https://watermelon-2026.github.io/figure-atlas/sitemap.xml) 和 [图集索引](https://watermelon-2026.github.io/figure-atlas/llms.txt)。数据中的 `detailUrl` 和图片路径相对于 `siteUrl`。项目发布在 `/figure-atlas/` 下，域名级抓取规则由 `watermelon-2026.github.io/robots.txt` 决定。

图库改编自 [Top-Conf Figure Gallery](https://github.com/qwdwqfwq/topconf-paper-figure-gallery)。代码许可和出处见 [LICENSE](LICENSE) 与 [NOTICE.md](NOTICE.md)。论文插图的来源与许可见单张图的详情；代码许可不适用于论文插图。
