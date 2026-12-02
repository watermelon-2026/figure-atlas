# 在包含 data.xlsx 的目录中运行此脚本。
# 本期原始脚本仅含数据读取，未附等高线绘制代码。

# 1.设置工作环境
library(readxl)
library(ggplot2)
library(showtext)
# 添加中文字体支持（Windows系统）
font_dir <- Sys.getenv("FIGURE_ATLAS_FONT_DIR", unset = file.path(Sys.getenv("WINDIR"), "Fonts"))
simsun_path <- file.path(font_dir, "simsun.ttc")
if (file.exists(simsun_path)) font_add("simsun", simsun_path) # 宋体
simhei_path <- file.path(font_dir, "simhei.ttf")
if (file.exists(simhei_path)) font_add("simhei", simhei_path) # 黑体
showtext_auto() # 启用字体渲染



# 2.读取数据
x <- read_excel("data.xlsx", sheet = "x")
y <- read_excel("data.xlsx", sheet = "y")
DSM <- read_excel("data.xlsx", sheet ="DSM")
