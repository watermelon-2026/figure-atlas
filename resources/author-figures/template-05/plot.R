# 在包含 data.xlsx 的目录中运行此脚本。

# 公众号：理域未来青年

#---------------
# 1.设置工作环境
#---------------
library(readxl)   # 读取数据
library(scales)   # 显示百分数
library(ggplot2)  # 绘图
library(tidyr)    # 数据重塑
library(showtext) # 支持中文字体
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
# 2.1 数据读取
data_df <- read_excel("data.xlsx")
# 2.2 数据转换(宽格式转为长格式)
df_long <- pivot_longer(
  data_df,             # 原始宽格式数据框
  cols = 2:10,         # 选择Excel中要融化的列(第一列保留，融化2:10列)
  names_to = "Algae",  # 指定新列的名称，用于存储原列名的信息
  values_to = "Value"  # 指定新列的名称，用于存储原列名的数值
)

# 2.3 调整列的显示顺序
df_long$Algae  <- factor(df_long$Algae,
                         levels = rev(c("Algae 1", "Algae 2", "Algae 3",
                                        "Algae 4", "Algae 5", "Algae 6",
                                        "Algae 7", "Algae 8", "Algae 9")))  # 可以通过删除rev()来翻转顺序
df_long$Station <- factor(df_long$Station,
                         levels = rev(c("W1", "W2", "W3", "W4", "W5", "W6", "W7", "GAI",
                                        "K11", "JK2", "JK3", "M1", "M2", "M3", "M4", "M5",
                                        "M6", "M7", "M8", "M9", "M11", "M12", "M13"))) # 可以通过删除rev()来翻转顺序


#---------------
# 3.绘图
#---------------
ggplot(df_long, aes(x = Value, y = Station, fill = Algae)) +
  # 3.1 绘制堆叠柱状图
  geom_col(width = 0.73) + # 柱子的宽度
  # 3.2 给堆叠柱上色
  scale_fill_manual(values = rev(c("#469EB4", "#87CFA4", "#CBE99D",
                                   "#FFE89A", "#FDB96A", "#F57547",
                                   "#D6404E", "#9E0142", "#CA01BA")) )+
  # 3.3 横轴设置
  scale_x_continuous(expand = c(0, 0),                        # 横轴左右侧无扩展
                     labels = percent_format(accuracy = 1))+  # 横轴显示为百分比，精度为整数

  # 3.4 图例设置
  guides(fill = guide_legend(
    reverse = TRUE,         # 反转图例顺序(保证图例顺序和上方调整一致)
    title = "Groups",       # 图例标题
    ncol = 1,               # 设置图例为单列（垂直排列）
    byrow = TRUE            # 按行填充
  )) +
  # 3.5 坐标轴标题
  labs( x    = "X_Title",   # 修改横轴标题
        y    = "Y_Title",   # 修改纵轴标题
        )+
  # 3.6 反转坐标轴
  coord_flip()+

  # 3.7 主题设置
  theme_classic() +
  theme(
    legend.position = "right",            # 图例在右侧
    legend.box = "vertical",              # 垂直排列图例框
    legend.key.height = unit(0.5, "cm"),  # 增加图例项高度
    legend.key.width = unit(0.7, "cm"),   # 设置图例项宽度
    # 3.7.1 横纵轴标题的细节
    axis.title.x = element_text(
      family = "sans",            # serif是系统的衬线字体，sans是系统的非衬线字体; Simsun宋体,Simhei黑体
      size = 12,
      face = "italic",            # 常规字体(plain); 粗体(bold); 斜体(italic); 粗斜体(bold.italic)
      margin = margin(t = 5),     # 增加到横轴距离
      color = "black"
    ),
    axis.title.y = element_text(
      family = "sans",            # serif是系统的衬线字体，sans是系统的非衬线字体; Simsun宋体,Simhei黑体
      size = 12,
      face = "italic",            # 常规字体(plain); 粗体(bold); 斜体(italic); 粗斜体(bold.italic)
      angle = 90,
      margin = margin(r = 5),     # 增加到纵轴距离
      color = "black"
    ),
    # 3.7.2 坐标轴刻度格式设置
    axis.text.x = element_text(   # 注释同上，不再赘述
      family = "sans",
      size = 10,
      face = "italic",
      angle = 40,
      margin = margin(t = 5),
      color = "black"
    ),
    axis.text.y = element_text(   # 注释同上，不再赘述
      family = "sans",
      size = 10,
      face = "italic",
      angle = 0,
      margin = margin(r = 3),
      color = "black"
    ),
    # 3.7.3 图形外侧边距设置（是否裁剪到图形 or 保留白边）
    plot.margin = margin(0.5, 0.5, 0.5, 0.5, "cm")  # 增加外侧边距
  )
