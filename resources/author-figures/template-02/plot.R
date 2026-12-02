# 在包含 data.xlsx 的目录中运行此脚本。

# 公众号：理域未来青年

#---------------
# 1.设置工作环境
#---------------
library(readxl)   # 用于读取数据
library(ggplot2)  # 用于绘图
library(tidyr)    # 用于数据格式转换
library(showtext) # 用于支持中文字体
# 添加中文字体支持（Windows系统）
font_dir <- Sys.getenv("FIGURE_ATLAS_FONT_DIR", unset = file.path(Sys.getenv("WINDIR"), "Fonts"))
simsun_path <- file.path(font_dir, "simsun.ttc")
if (file.exists(simsun_path)) font_add("simsun", simsun_path) # 宋体
simhei_path <- file.path(font_dir, "simhei.ttf")
if (file.exists(simhei_path)) font_add("simhei", simhei_path) # 黑体
showtext_auto() # 启用字体渲染

#---------------
# 2.数据读取与格式转换
#---------------
# 2.1 读取数据
data_df <- read_excel("data.xlsx")
# 2.2 将数据从宽数据转为长数据
long_data <- data_df %>%
  pivot_longer(cols = 2:6,                # 熔化原始数据的2:6列
               names_to = "Index_group",  # 指定新列的名称，用于存储原列名的信息
               values_to = "Value"        # 指定新列的名称，用于存储原列中的数值
               )
# 2.3 读取数据的最值，便于后续精修坐标轴
y_max <- max(long_data$Value, na.rm = TRUE)
y_min <- min(long_data$Value, na.rm = TRUE)


#---------------
# 3.绘制分组柱状图
#---------------
ggplot(long_data, aes(x = 样本, y = Value, fill = Index_group)) +

  # 3.1 绘制柱状图
  geom_col(position = position_dodge(0.75),  # 分组间距(dodge表示分组并列放置，而非堆叠；数字表示组内柱子的间距，应等同于柱子宽度)
           width = 0.75,                     # 柱子宽度
           color = "NA",                     # 边框颜色(NA为无边框; "black"为黑色框线)
           linewidth = 0.05,                 # 边框粗细
           alpha = 1                         # 柱子透明度(0-1)
  ) +

  # 3.2 给柱子填充颜色
    scale_fill_manual(#values  = c("#065758", "#25767B", "#44949E", "#62B3C1", "#81D2E4")  # 备用颜色
                      values   = c("#105186", "#3D86B6", "#67B3DA", "#9DDAF2", "#CDEEF8")
                    )+

  # 3.3 添加数值标签
  geom_text(
    aes(label = Value),                       # 要显示的数值（映射long_data中的Value列）
    position = position_dodge(width = 0.75),  # 用于避免不同组别的标签重叠，避免宽度0.75（必须与geom_col的dodge宽度一致）
    vjust = 0.5,                              # 垂直对齐：0（柱子左侧），0.5（柱子中间），1.5（柱子右侧）
    hjust = -0.2,                             # 水平对齐：0（标签在柱子上方紧贴柱子），1（标签在柱子上方紧贴柱子）
    size = 3.5,                               # 字体大小（建议3-4）
    angle = 90,                               # 旋转角度
    family = "serif",                         # 字体
    fontface = "plain",                       # 字体格式：常规字体(plain); 粗体(bold); 斜体(italic); 粗斜体(bold.italic)
    color = "black",                          # 字体颜色
    check_overlap = TRUE                      # 避免标签重叠
  )+

  # 3.4 修改标题
  labs( x    = "X_Title",     # 修改横轴标题
        y    = "Y_Title",     # 修改纵轴标题
        fill = "Index" )+     # 修改图例标题

  # 3.5 精修Y轴
  scale_y_continuous(
    limits = c(0, 0.40),                       # Y轴范围(Y轴从0绘制到0.4)
    breaks = seq(0, 0.40, by = 0.05),          # 刻度(从0~0.40，步长为0.05)
    labels = function(y) sprintf("%.2f", y),   # Y轴保留两位小数
    expand = c(0, 0)                           # Y轴除了limits()规定的范围无额外扩展
  )+

  #-------注意--------------------------------------------------
  # 如果要换自己的数据，拿不准坐标轴范围，可以换成
  # limits = c(0, y_max)    和    breaks = seq(0, y_max, by = 5)
  # 再根据绘制出的图调整精准的坐标轴范围(精准的坐标范围会图好看一点)
  #-------------------------------------------------------------

  # 3.6 设置主题
  theme_classic() + # 经典风格(仅保留坐标轴和刻度线)
  # 3.6.1 设置网格线和图例宽度
  theme(
    panel.grid.major.y = element_line(color = "gray90", linewidth = 0.4), # 保留Y轴主网格线
    panel.grid.minor.y = element_blank(),  # 移除Y轴次网格线
    panel.grid.major.x = element_blank(),  # 移除X轴主网格线
    panel.grid.minor.x = element_blank(),  # 移除X轴次网格线

    axis.ticks.length = unit(0.1, "cm"),   # 刻度线朝向（正号朝外，负号朝内）
    legend.key.width = unit(0.6, "cm"),    # 图例键宽度


    # 3.6.2 横纵轴标题的细节
    axis.title.x = element_text(
      family = "sans",            # serif是系统的衬线字体，sans是系统的非衬线字体; Simsun宋体,Simhei黑体
      size = 12,
      face = "italic",            # 常规字体(plain); 粗体(bold); 斜体(italic); 粗斜体(bold.italic)
      margin = margin(t = 5),     # 横轴标题到横轴距离
      color = "black"
    ),
    axis.title.y = element_text(  # 注释同理，参考上面
      family = "sans",
      size = 12,
      face = "italic",
      angle = 90,
      margin = margin(r = 5),     # 纵轴标题到横轴距离
      color = "black"
    ),


    # 3.6.3 坐标轴刻度格式设置
    axis.text.x = element_text(   # 注释同理，参考3.6.2部分
      family = "serif",
      size = 10,
      face = "bold.italic",
      angle = 0,
      margin = margin(t = 3),
      color = "black"
    ),

    axis.text.y = element_text(   # 注释同理，参考3.6.2部分
      family = "serif",
      size = 10,
      face = "bold.italic",
      angle = 0,
      margin = margin(r = 3),
      color = "black"
    ),

    # 3.6.4 图形外侧边距设置（是否裁剪到图形 or 保留白边）
    plot.margin = margin(0.5, 0.5, 0.5, 0.5, "cm")  # 增加外侧边距
  )
