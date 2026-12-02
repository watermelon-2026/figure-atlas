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

# 绘图(定义x，y，组别)
ggplot(data_df, aes(x = Sepal.Length, y = Sepal.Width, color = Species))+

  # 绘制散点图
  geom_point(shape = 16,
             size = 2
             )+

  # 设置坐标轴
  scale_x_continuous(limits = c(4, 8),
                     breaks = seq(4, 8, by = 1),
                     expand = c(0, 0),
                     labels = function(y) sprintf("%.0f", y)
                     )+
  scale_y_continuous(limits = c(1.5, 4.5),
                     breaks = seq(1.5, 4.5, by = 0.5),
                     expand = c(0, 0),
                     labels = function(y) sprintf("%.1f", y)
                     )+

  # 主题
  theme_bw()+
  theme(
    # 设置网格线
    panel.grid.major.x = element_blank(),
    panel.grid.minor.x = element_blank(),
    panel.grid.major.y = element_blank(),
    panel.grid.minor.y = element_blank(),


    # 设置标签大小朝向
    axis.ticks.length = unit(-0.1, "cm"), # 正号朝外，负号朝内


    # 横纵轴标题的细节
    axis.title.x = element_text(
      family = "sans",            # serif是系统的衬线字体，sans是系统的非衬线字体;Simsun宋体,Simhei黑体
      size = 12,
      face = "italic",            # 常规字体(plain); 粗体(bold); 斜体(italic); 粗斜体(bold.italic)
      margin = margin(t = 5),      # 增加到横轴距离
      color = "black"
    ),
    axis.title.y = element_text(
      family = "sans",            # serif是系统的衬线字体，sans是系统的非衬线字体;Simsun宋体,Simhei黑体
      size = 12,
      face = "italic",            # 常规字体(plain); 粗体(bold); 斜体(italic); 粗斜体(bold.italic)
      angle = 90,
      margin = margin(r = 5),      # 增加到纵轴距离
      color = "black"
    ),


    # 坐标轴刻度格式设置
    axis.text.x = element_text(
      family = "serif",
      size = 10,
      face = "bold.italic",
      angle = 0,
      margin = margin(t = 3),
      color = "black"
    ),

    axis.text.y = element_text(
      family = "serif",
      size = 10,
      face = "bold.italic",
      angle = 0,
      margin = margin(r = 3),
      color = "black"
    ),


    # 边距设置
    plot.margin = margin("0.5", "0.5", "0.5", "0.5", "cm")
  )
