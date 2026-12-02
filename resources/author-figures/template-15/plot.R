# 在包含 data.xlsx 的目录中运行此脚本。

library(readxl)
library(ggplot2)
library(showtext)


# 添加中文字体支持
font_dir <- Sys.getenv("FIGURE_ATLAS_FONT_DIR", unset = file.path(Sys.getenv("WINDIR"), "Fonts"))
simsun_path <- file.path(font_dir, "simsun.ttc")
if (file.exists(simsun_path)) font_add("simsun", simsun_path) # 宋体
simhei_path <- file.path(font_dir, "simhei.ttf")
if (file.exists(simhei_path)) font_add("simhei", simhei_path) # 黑体
showtext_auto() # 启用字体渲染

# 定义数据路径
data_path <- "data.xlsx"

# 读取数据
data_df = read_excel(data_path)

# 提取底图数据(灰色数据打底)
data_df_dt = data_df[, c(1, 2)]


# 散点图
ggplot(data_df, aes(x = Sepal.Length, y = Sepal.Width)) +  # 设置分组对应横纵轴

  # 绘制底图数据(灰色数据打底)
  geom_point(data = data_df_dt, aes(x = Sepal.Length, y = Sepal.Width),
             color = "gray",
             alpha = 0.3,
             size = 3)+
  facet_wrap(facets = vars(Species))+



  # 绘制分组散点图
  geom_point(aes(color = Species), shape = 16, size = 3) +
  geom_smooth(method = "lm", color = "gray30")+




  # 分面绘制散点图(warp以一个变量分类，grid以两个变量来分类)
  facet_wrap(~ Species, ncol = 3)+


  # 横轴坐标轴设置
  scale_x_continuous(
    limits = c(4, 8),
    breaks = seq(4, 8, by = 1),
    expand = c(0, 0),
    labels = function(y) sprintf("%.0f", y)
  ) +

  # 纵轴坐标轴设置
  scale_y_continuous(
    limits = c(1.5, 4.5),
    breaks = seq(1.5, 4.5, by = 0.5),
    expand = c(0, 0),
    labels = function(y) sprintf("%.1f", y)
  ) +

  # 主题设置
  theme_bw() +
  theme(
    # 网格线设置
    panel.grid.major.x = element_blank(),
    panel.grid.minor.x = element_blank(),
    panel.grid.major.y = element_blank(),
    panel.grid.minor.y = element_blank(),

    # 刻度线设置
    axis.ticks.length = unit(0.1, "cm"),

    # 横轴标题格式设置
    axis.title.x = element_text(
      family = "sans",
      size = 12,
      face = "italic",
      margin = margin(t = 5),
      color = "black"
    ),

    # 纵轴标题格式设置
    axis.title.y = element_text(
      family = "sans",
      size = 12,
      face = "italic",
      angle = 90,
      margin = margin(r = 5),
      color = "black"
    ),

    # 横轴刻度设置
    axis.text.x = element_text(
      family = "serif",
      size = 10,
      face = "bold.italic",
      angle = 0,
      margin = margin(t = 3),
      color = "black"
    ),

    # 纵轴刻度设置
    axis.text.y = element_text(
      family = "serif",
      size = 10,
      face = "bold.italic",
      angle = 0,
      margin = margin(r = 3),
      color = "black"
    ),
    plot.margin = margin(0.5, 0.5, 0.5, 0.5, "cm"),

  )
