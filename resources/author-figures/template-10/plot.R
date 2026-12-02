# 在包含 data.xlsx 的目录中运行此脚本。

library(ggplot2)
library(showtext)
library(readxl)
library(ggpointdensity)
library(colorblindr)
library(CCcolor)
# 添加中文字体支持
font_dir <- Sys.getenv("FIGURE_ATLAS_FONT_DIR", unset = file.path(Sys.getenv("WINDIR"), "Fonts"))
simsun_path <- file.path(font_dir, "simsun.ttc")
if (file.exists(simsun_path)) font_add("simsun", simsun_path) # 宋体
simhei_path <- file.path(font_dir, "simhei.ttf")
if (file.exists(simhei_path)) font_add("simhei", simhei_path) # 黑体
showtext_auto() # 启用字体渲染

# 定义数据路径
data_path <- "data.xlsx"

# 数据读取
data_df = read_excel(data_path)

# 绘图
p <-  ggplot(data_df, aes(x = x, y = y)) +

    # 替换为密度着色点
    geom_pointdensity(
      shape = 16, # 1(圆形框); 16(实心圆形); 21(填充圆形，有边框)
      size = 1,   # 点的大小
      adjust = 2  # 密度平滑参数（值越小局部特征越明显）
    ) +

    # # 添加颜色标尺
    # scale_color_viridis_c(
    #   breaks = c(25, 50, 75, 100), # 手动指定4个刻度值
    #   option = "viridis",          # 颜色方案
    #   name = "Point density"       # 图例标题
    # ) +
    #

    # 替换为自定义颜色标尺 - 使用JBcolor
    scale_color_gradientn(
      colours = JBcolor("JB7"),  # 使用JBcolor中的C1渐变色方案
      breaks = c(25, 50, 75, 100), # 手动指定4个刻度值
      name = "Point density"       # 图例标题
    ) +

    # 横纵轴标题
    labs(x = "X_Title",
         y = "Y_Title")+


    # 坐标轴范围
    scale_x_continuous(limits = c(0, 320),
                       breaks = seq(0, 320, by = 40),
                       labels = function(y) sprintf("%.0f", y),
                       expand = c(0,  0)
    )+
    scale_y_continuous(limits = c(0, 320),
                       breaks = seq(0, 320, by =40),
                       labels = function(y) sprintf("%.0f", y),
                       expand = c(0, 0)
    )+


    # 主题
    theme_bw()+
    theme(
      # 设置网格线
      panel.grid.major.x = element_line(linewidth = 0.6, color = "gray90"),
      panel.grid.minor.x = element_line(linewidth = 0.6, color = "gray90"),
      panel.grid.major.y = element_line(linewidth = 0.6, color = "gray90"),
      panel.grid.minor.y = element_line(linewidth = 0.6, color = "gray90"),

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

      # 设置边距
      plot.margin = margin("0.5", "0.5", "0.5", "0.5", "cm")

    )

p
# cvd_grid(p)  # 若弹出4宫格对比图则功能正常
# # 将原图与模拟图组合成一个拼图
# # 布局：原图在上，模拟四宫格在下
# p / cvd_grid(p) +
#   plot_layout(heights = c(1, 2),
#               widths = c(1,2)) # 调整上下两部分的高度比例
