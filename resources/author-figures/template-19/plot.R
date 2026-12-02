# 在包含 data.xlsx 的目录中运行此脚本。

# 1.设置工作环境
library(agricolae)
library(ggplot2)
library(dplyr)
library(readxl)

# 2.读取数据
data_df <- read_xlsx("data.xlsx")


# 3.进行Kruskal-Wallis检验
kruskal_result <- kruskal(data_df $ Chla,         # 检验的数值列
                          data_df $ Season,       # 检验的数值列的对应分组
                          alpha = 0.05,           # 显著性水平
                          p.adj = "bonferroni",   # 多重比较中校正p值的方法(“none”, “holm”, “hommel”, “hochberg”, “bonferroni”, “BH”, “BY”, “fdr”)
                          group = TRUE,           # 控制输出结果是否包含分组字母标记
)
# # 查看kw检验结果
# print(kruskal_result)
# # 查看字母标记结果
# print(kruskal_result$groups)

# 4.提取字母标记法结果
groups_df <- data.frame(
  Season = rownames(kruskal_result$groups),
  groups = kruskal_result$groups$groups
)

# 5.合并结果(字母标记结果合并到原始数据)
data_df_plot <- data_df %>%
  left_join(groups_df, by = "Season")

# 6.提取每组的最大值(标记位置)和唯一标记字母
group_summary <- data_df_plot %>%
  group_by(Season) %>%              # 按照Season字段分组
  summarise(                        # 输入分组数据集进行总结(通常为group_by结果)
    max_Chla = max(Chla),
    groups = first(groups)
  )

# 7.绘图
ggplot(data_df_plot, aes(x = Season, y = Chla, fill = Season))+
  # 7.1绘制箱线图
  geom_boxplot(linewidth = 0.7,      # 箱线的宽度
               width = 0.55,         # 箱子的"胖瘦"(宽窄箱子)
               outlier.shape = NA,   # 异常值的显示方式(NA代表隐藏异常值，不绘制数据点)
               alpha = 1.0,          # 透明度
               fatten = 1.0,         # 中位线宽度(ggplot2版本4.0.0为median.linewidth参数)
               color = "black",
               staplewidth = 0.8     # 须帽长度
  )+
  # 7.2 绘制抖动点
  geom_jitter(width = 0.15,          # 水平抖动范围
              size = 1.5,            # 点的大小
              shape = 21,            # 21为带边框的圆形
              fill = "white",        # 填充颜色
              stroke = 0.5           # 边框厚度
  )+

  # # 7.3 添加灰色矩形区域
  # geom_rect(
  #   aes(
  #     xmin = -Inf,      # 从x轴最左侧开始
  #     xmax = Inf,       # 到x轴最右侧结束
  #     ymin = 35,        # y轴起始位置
  #     ymax = 40         # y轴结束位置
  #   ),
  #   fill = "gray95",    # 填充灰色
  #   alpha = 1           # 透明度（0-1）
  # ) +

  # 7.4 添加字母标记结果
  geom_text(
    data = group_summary,
    aes(x = Season, y = 37.5, label = groups),
    size = 4,
    fontface = "bold"
  ) +


  # 7.5 设置y轴刻度
  scale_y_continuous(limits = c(-2, 40),
                     breaks = seq(0, 35, by = 5),
                     labels = function(y) sprintf("%.0f", y),
                     expand = c(0, 0)
  )+


  # 8.主题设置
  theme_bw()+
  theme(
    # 设置网格线
    panel.grid.major.x = element_blank(),
    panel.grid.minor.x = element_blank(),
    panel.grid.major.y = element_line(color= "gray90", linewidth = 0.4),
    panel.grid.minor.y = element_blank(),

    # 设置刻度线
    axis.ticks.length = unit(-0.1, "cm"),   # 刻度线朝向（正号朝外，负号朝内）


    #横纵轴标题的细节
    axis.title.x = element_text(
      color = "black",
      family = "sans",            # serif是系统的衬线字体，sans是系统的非衬线字体;Simsun宋体,Simhei黑体
      size = 12,
      face = "italic",            # 常规字体(plain); 粗体(bold); 斜体(italic); 粗斜体(bold.italic)
      angle = 0,
      margin = margin(t = 5)      # 增加到横轴距离
    ),
    axis.title.y = element_text(
      color = "black",
      family = "sans",            # serif是系统的衬线字体，sans是系统的非衬线字体;Simsun宋体,Simhei黑体
      size = 12,
      face = "italic",            # 常规字体(plain); 粗体(bold); 斜体(italic); 粗斜体(bold.italic)
      angle = 90,
      margin = margin(r = 5)      # 增加到纵轴距离
    ),


    # 坐标轴刻度格式设置
    axis.text.x = element_text(
      color = "black",
      family = "serif",
      size = 10,
      face = "bold.italic",
      angle = 0,
      margin = margin(t = 3)
    ),

    axis.text.y = element_text(
      color = "black",
      family = "serif",
      size = 10,
      face = "bold.italic",
      angle = 0,
      margin = margin(r = 3)
    ),


    legend.title = element_text(size = 10),
    legend.text = element_text(size = 8),


    plot.margin = margin(0.5, 0.5, 0.5, 0.5, "cm")  # 增加外侧边距
  )+

  guides(fill = "none", color = "none")
