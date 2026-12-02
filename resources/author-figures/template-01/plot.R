# 在包含 data.xlsx 的目录中运行此脚本。

# 公众号：理域未来青年

#---------------
# 1.设置工作环境
#---------------
library(readxl)   # 读取数据
library(ggplot2)  # 绘图
library(showtext) # 添加中文字体支持
# 添加中文字体支持（Windows系统）
font_dir <- Sys.getenv("FIGURE_ATLAS_FONT_DIR", unset = file.path(Sys.getenv("WINDIR"), "Fonts"))
simsun_path <- file.path(font_dir, "simsun.ttc")
if (file.exists(simsun_path)) font_add("simsun", simsun_path) # 宋体
simhei_path <- file.path(font_dir, "simhei.ttf")
if (file.exists(simhei_path)) font_add("simhei", simhei_path) # 黑体
showtext_auto() # 启用字体渲染

#----------------
# 2.读取数据
#----------------
data_df <- read_excel("data.xlsx")


#----------------
# 3.定义6条折线参数
#----------------
# 3.1 分别定义6条折线的线型和线宽
line_params <- list(
  linetype  = c(2, 2, 2, 2, 2, 2),      # 6条折线全部使用虚线
  linewidth = rep(0.9, 6),              # 统一线宽0.9，重复6次
  color     = c("#1F77B4", "#FF7F0E",   # 6条折线的颜色
                "#2CA02C", "black",
                "#9467BD", "red")
)
# —————————————————————
# 线型 |         |  ____  |  - -   |  ...	  |  .-.-.  |   — — —  |  -- --   |
# —————————————————————
# 名称 |  无线条 |  实线  |  虚线  |  点线  |  点划线 |  长划线  |  双划线  |
# —————————————————————
# 代码 |    0    |    1   |    2   |    3   |     4   |     5    |     6    |
# —————————————————————

# 3.2 分别定义6条折线的标记点形状与尺寸
point_params <- list(
  pt_shape = c(0, 1, 2, 11, 8, 6),  # 6条折线上的点标记不同形状
  pt_size  = rep(2.5, 6)            # 统一标记点尺寸2.5，重复6次
)

# —————————————————————
# 名称 |    空心正方形  |      空心圆形     |  空心正三角形   |    加号     |  叉号   |
# —————————————————————
# 代码 |        0       |         1         |       2         |      3      |    4    |

# —————————————————————
# 名称 |    空心菱形    |     空心倒三角    |  正方形内含×号  |    四角星   |  八角星 |
# —————————————————————
# 代码 |        5       |         6         |       7         |      8      |     9   |

# —————————————————————
# 名称 |  圆圈内含加号  |   空心菱形(较细)  |   加号(较粗)    |  叉号(较粗) |   实心正方形(带边框)  |
# —————————————————————
# 代码 |       10       |        11         |       12        |      13     |       14        |

# —————————————————————
# 名称 |  空心小正方形  |     空心小圆形    |  实心正三角形   |   实心菱形  |   实心大圆形    |
# —————————————————————
# 代码 |       15       |        16         |       17        |      18     |       19        |

# —————————————————————
# 名称 |   空心小圆形   |  圆圈(内部可填色) |    实心正方形   |   实心菱形  |   实心正三角形  |   实心倒三角形  |
# ———————————————————
# 代码 |       20       |        21         |       22        |      23     |       24        |       25        |



# 3.3 创建命名向量(将折线参数与标记点参数和组别绑定)
groups <- unique(data_df$group)

linetype_map  <- setNames(line_params$linetype, groups)
linewidth_map <- setNames(line_params$linewidth, groups)
color_map     <- setNames(line_params$color, groups)
pt_shape_map  <- setNames(point_params$pt_shape, groups)
pt_size_map   <- setNames(point_params$pt_size, groups)

# 3.4 为坐标轴精修做准备
x_max <- max(data_df$x, na.rm = TRUE)  # na.rm为去掉空值
x_min <- min(data_df$x, na.rm = TRUE)  # na.rm为去掉空值
y_max <- max(data_df$y, na.rm = TRUE)  # na.rm为去掉空值
y_min <- min(data_df$y, na.rm = TRUE)  # na.rm为去掉空值



#----------------
# 4.绘制图形
#----------------
ggplot(data_df, aes(x = x, y = y, group = group)) +

  # 4.1 绘制折线
  geom_line(
    aes(linetype = group, linewidth = group, color = group),
    alpha = 1.0    # 折线透明度(0-1)
  ) +

  # 4.2 绘制标记点
  geom_point(
    aes(shape = group, size = group, color = group),
    alpha  = 1.0,  # 标记点透明度(0-1)
    stroke = 1.0   # 标记点框线厚度
  ) +

  # 4.3 按照3.1和3.2部分定义的参数绘制
  scale_linetype_manual(values = linetype_map) +
  scale_linewidth_manual(values = linewidth_map) +
  scale_color_manual(values = color_map) +
  scale_shape_manual(values = pt_shape_map) +
  scale_size_manual(values = pt_size_map) +

  # 4.4 添加标题
  labs( x    = "X_Title",      # 修改横轴标题
        y    = "Y_Title")+     # 修改纵轴标题

  # 4.5   修改坐标轴

  # 4.5.1 修改横轴
  scale_x_continuous(
    limits = c(-0.1, 1.1),                   # 横轴从-0.1绘制到1.1
    breaks = seq(0, 1.1, by = 0.1),          # 横轴标签从0开始，到1结束，每0.1打一个标签
    labels = function(y) sprintf("%.1f", y), # 横轴坐标保留一位小数
    expand = c(0, 0)                         # 横轴只绘制limits()限定的范围，额外0扩展
  )+

  # 4.5.2 修改纵轴
  scale_y_continuous(
    limits = c(0.87, 2.34),                  # 纵轴注释同理，参考横轴
    breaks = seq(0.94, 2.34, by = 0.2),
    labels = function(y) sprintf("%.2f", y),
    expand = c(0, 0)
  )+


  #-------注意--------------------------------------------------
  # 如果要换自己的数据，拿不准坐标轴范围，可以换成
  # limits = c(x_min - 10, x_max + 10)    和   limits = c(y_min - 10, y_max + 10)  以及
  # breaks = seq(x_min, x_max, by = 5)    和    breaks = seq(y_min, y_max, by = 5)  先看看情况
  # 再根据绘制出的图调整精准的坐标轴范围(精准的坐标范围会图好看一点)
  #-------------------------------------------------------------




  # 4.6 主题设置
  theme_classic() + # 经典风格(仅保留坐标轴和刻度线)
   # 4.6.1 网格线和图例设置
  theme(
    panel.grid.major.y = element_line(color = "gray90", linewidth = 0.4), # 保留Y轴主网格线，线宽0.4
    panel.grid.minor.y = element_blank(),  # 移除Y轴次网格线
    panel.grid.major.x = element_blank(),  # 移除X轴主网格线
    panel.grid.minor.x = element_blank(),  # 移除X轴次网格线
    axis.ticks.length = unit(0.1, "cm"),   # 刻度线朝向（正号朝外，负号朝内）
    legend.key.width = unit(1.2, "cm"),    # 图例键宽度

    # 4.6.2 横纵轴标题的细节
    axis.title.x = element_text(
      family = "sans",            # serif是系统的衬线字体，sans是系统的非衬线字体; Simsun宋体,Simhei黑体
      size = 12,                  # 字号
      face = "italic",            # 常规字体(plain); 粗体(bold); 斜体(italic); 粗斜体(bold.italic)
      margin = margin(t = 5),     # 到横轴距离
      color = "black"             # 颜色
    ),
    axis.title.y = element_text(  # 纵轴注释同理，参考横轴
      family = "sans",
      size = 12,
      face = "italic",
      angle = 90,                 # 角度
      margin = margin(r = 6),
      color = "black"
    ),


    # 4.6.3 坐标轴刻度格式设置
    axis.text.x = element_text(   # 注释同理，参考上面
      family = "serif",
      size = 10,
      face = "bold.italic",
      angle = 0,
      margin = margin(t = 3),
      color = "black"
    ),
    axis.text.y = element_text(   # 注释同理，参考上面
      family = "serif",
      size = 10,
      face = "bold.italic",
      angle = 0,
      margin = margin(r = 3),
      color = "black"
    ),

    # 4.6.4 图形外侧边距设置(是否裁剪到图形 or 保留白边)
    plot.margin = margin(0.5, 0.5, 0.5, 0.5, "cm")  # 增加外侧边距
  )
