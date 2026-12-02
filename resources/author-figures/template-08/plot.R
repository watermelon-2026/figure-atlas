# 在包含 data.xlsx 的目录中运行此脚本。

# 公众号：理域未来青年

#---------------
# 1.设置工作环境
#---------------
library(readxl)   # 数据读取
library(tidyr)    # 数据重塑
library(ggplot2)  # 绘图
library(showtext) # 支持中文字体

# 添加中文字体支持
font_dir <- Sys.getenv("FIGURE_ATLAS_FONT_DIR", unset = file.path(Sys.getenv("WINDIR"), "Fonts"))
simsun_path <- file.path(font_dir, "simsun.ttc")
if (file.exists(simsun_path)) font_add("simsun", simsun_path) # 宋体
simhei_path <- file.path(font_dir, "simhei.ttf")
if (file.exists(simhei_path)) font_add("simhei", simhei_path) # 黑体
showtext_auto() # 启用字体渲染

#---------------
# 2.读取数据
#---------------
data_df <- read_excel("data.xlsx")

# 2.1 创建箱线图颜色列表
Box_params <- list(
  color1 = c("#1E53E6", "#1D60D8", "#1D6ECB", "#1D7BBE",
             "#1D89B1", "#1D96A4", "#1CA496", "#1CB289",
             "#1CBF7C", "#1CCD6F", "#1CDB62"))

# 2.2 宽数据转换为长数据
long_df <- data_df %>%
  pivot_longer(
    cols = 1:11,            # 融化1:6列
    names_to = "variable",  # 指定新列的名称，用于存储原列名的信息
    values_to = "value",    # 指定新列的名称，用于存储原列名的数值
    values_drop_na = TRUE   # 自动删除NA值
  )


# 2.3 调整列的显示顺序
long_df$variable  <- factor(long_df$variable,
                            levels = rev(c("Kyrie Irving","Tony Parker", "Kobe Bryant",
                                           "Kevin Durant", "Lebron James", "Stephen Curry","James Harden" ,  "Deron Williams",
                                           "Carmelo Anthony", "Russell Westbrook", "Lamarcus Aldridge"))) # 可以通过改为 levels = rev(c()) 来翻转顺序

#---------------
# 3.绘制箱线图+抖动点
#---------------
ggplot(long_df, aes(x = variable, y = value, fill = variable, colour = variable)) +

  # 3.1 绘制随机抖动的数据点
  geom_jitter(
    width = 0.15,          # 水平抖动范围
    size = 1.4,            # 点的大小
    shape = 21,            # 21为带边框的圆形
    fill = "white",        # 填充颜色
    stroke = 0.5           # 边框厚度
  )+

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
# 代码 |       20       |        21         |       22        |      23     |       24        |       25


  # 3.2 绘制箱线图
  geom_boxplot(linewidth = 0.7,      # 箱线的宽度
               width = 0.55,         # 箱子的"胖瘦"(宽窄箱子)
               outlier.shape = NA,   # 异常值的显示方式(NA代表隐藏异常值，不绘制数据点)
               alpha = 0.21,         # 箱体内填充色的透明度
               fatten = 2,           # 中位线宽度(ggplot2版本4.0.0已经fatten参数，改为median_linewidth)
               staplewidth = 0.7     # 须帽长度
  ) +

  # 3.3 设置坐标轴范围
  scale_y_continuous(limits = c(0, 50),                       # Y轴显示范围0~50
                     breaks = seq(0, 50, by = 10),            # Y轴标签从0~50，步长每10打一个标签
                     labels = function(y) sprintf("%.0f", y), # Y轴保留整数
                     expand = c(0, 0)                         # Y轴除了limits()范围无扩展
  )+

  # 3.4 坐标轴标题
  labs(x = "X_Title",  # 横轴标题
       y = "Y_Title"   # 纵轴标题
       ) +

  # 3.5 把预设颜色搞里头
  scale_fill_manual(values = Box_params$color1) +    # 箱线图内部填充色
  scale_color_manual(values = Box_params$color1) +   # 箱体和数据点的边框色

  # 3.6 移除图例(因为在这里颜色只作辅助，横轴信息已足够；若是分组箱线图，就可以加图例了)
  guides(fill = "none", color = "none")+

  # 3.7 翻转XY轴
  coord_flip()+

  # 3.8 设置主题
  theme_bw()+
  theme(

    # 3.8.1 设置网格线
    panel.grid.major.x = element_line(color= "gray90", linewidth = 0.4),    # 显示X轴主网格线
    panel.grid.minor.x = element_blank(),                                   # X轴次网格线不显示
    panel.grid.major.y = element_blank(),                                   # Y轴主网格不显示
    panel.grid.minor.y = element_blank(),                                   # Y轴次网格线不显示

    # 3.8.2 设置刻度线
    axis.ticks.length = unit(-0.1, "cm"),   # 刻度线朝向及长度（正号朝外，负号朝内）

    # 3.8.3 横纵轴标题的细节
    axis.title.x = element_text(
      color = "black",
      family = "sans",            # serif是系统的衬线字体，sans是系统的非衬线字体;Simsun宋体,Simhei黑体
      size = 12,
      face = "italic",            # 常规字体(plain); 粗体(bold); 斜体(italic); 粗斜体(bold.italic)
      angle = 0,
      margin = margin(t = 5)      # 到横轴距离
    ),
    axis.title.y = element_text(
      color = "black",
      family = "sans",            # serif是系统的衬线字体，sans是系统的非衬线字体; Simsun宋体,Simhei黑体
      size = 12,
      face = "italic",            # 常规字体(plain); 粗体(bold); 斜体(italic); 粗斜体(bold.italic)
      angle = 90,
      margin = margin(r = 5)      # 到纵轴距离
    ),

    # 3.8.4 坐标轴刻度格式设置
    axis.text.x = element_text(   # 注释同理同上，不再赘述
      color = "black",
      family = "serif",
      size = 10,
      face = "bold.italic",
      angle = 0,
      margin = margin(t = 3)
    ),
    axis.text.y = element_text(   # 注释同理同上，不再赘述
      color = "black",
      family = "serif",
      size = 10,
      face = "bold.italic",
      angle = 0,
      margin = margin(r = 3)
    ),

    # 3.8.5 设置图例字体细节
    legend.title = element_text(size = 10),
    legend.text = element_text(size = 8),

    # 3..6 是否裁剪至图形 (是否保留白边)
    plot.margin = margin(0.5, 0.5, 0.5, 0.5, "cm")  # 增加外侧边距
  )
