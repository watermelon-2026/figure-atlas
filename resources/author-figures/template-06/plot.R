# 在包含 data.xlsx 的目录中运行此脚本。

# 公众号：理域未来青年

#---------------
# 1.设置工作环境
#---------------
library(ggplot2)  # 绘图
library(showtext) # 添加中文字体支持
library(readxl)   # 读取数据
library(tidyr)    # 数据重塑
library(dplyr)    # 数据处理
library(purrr)    # 数据处理

# 添加中文字体支持
font_dir <- Sys.getenv("FIGURE_ATLAS_FONT_DIR", unset = file.path(Sys.getenv("WINDIR"), "Fonts"))
simsun_path <- file.path(font_dir, "simsun.ttc")
if (file.exists(simsun_path)) font_add("simsun", simsun_path) # 宋体
simhei_path <- file.path(font_dir, "simhei.ttf")
if (file.exists(simhei_path)) font_add("simhei", simhei_path) # 黑体
showtext_auto() # 启用字体渲染


#---------------
# 2.数据读取与格式转换
#---------------

# 2.1 读取横坐标（时间）和纵坐标（活性值）
data_x <- read_excel("data.xlsx", sheet = "x")
data_y <- read_excel("data.xlsx", sheet = "y")

# 2.2 创建16条曲线颜色列表
Area_params <- list(
  colors = c("#a30643", "#c42c4b", "#df5756", "#f47044", "#fa9756", "#fdba6b",
             "#fdd985", "#feeea3", "#f9fcb6", "#ecf6aa", "#cdea9d", "#aadca3",
             "#7fcba4", "#52acad", "#3389bc", "#4b66ad")

)

# 2.3 数据重塑(合并两个工作表 + 转为长数据)
# 使用 map2_df 函数遍历两个列表 data_x 和 data_y
# map2_df 会遍历两个列表的对应元素，并将结果合并为一个数据框
cell_data <- map2_df(
  .x = seq_along(data_x),  # 创建 data_x 的索引序列 (1, 2, 3, ..., length(data_x))
  .y = seq_along(data_y),  # 创建 data_y 的索引序列 (1, 2, 3, ..., length(data_y))
  .f = function(i, j) {    # 对每个索引对(i, j)执行此函数
    # 确保只处理对应的列
    if (names(data_x)[i] == names(data_y)[j]) {
      # 创建包含三个变量的tibble(小数据框)
      tibble(
        Time = data_x[[i]],
        Value = data_y[[j]],
        Cell = names(data_x)[i]
      )
    }
  }
) %>%
  filter(!is.na(Time) & !is.na(Value)) %>%             # 移除缺失值
  mutate(Color = factor(Cell, levels = unique(Cell)))  # 添加新列颜色变量


#---------------
# 3.绘图
#---------------
ggplot(cell_data, aes(x = Time, y = Value, group = Cell, fill = Color, color = Color)) +

  # 3.1 绘制16条曲线面积图
  geom_area(position = "identity", alpha = 0.3, linewidth = 1.0) +

  # 3.2 给面积图上色
  scale_fill_manual(values = Area_params$colors) +   # 填充区域
  scale_color_manual(values = Area_params$colors) +  # 框线

  # 3.3 设置坐标轴范围
  scale_x_continuous(limits = c(0, 1.1),                      # X轴范围
                     breaks = seq(0, 1.1, by = 0.1),          # 标签从0到1.1
                     labels = function(y) sprintf("%.1f", y), # 显示1位小数
                     expand = c(0, 0)                         # X轴除了规定范围无扩展
  )+
  scale_y_continuous(limits = c(0, 1),                        # 同理同上，不赘述
                     breaks = seq(0, 1, by = 0.2),
                     labels = function(y) sprintf("%.1f", y),
                     expand = c(0, 0)
  )+

  # 3.4 设置坐标轴标题
  labs(x = "Cortical depth(normalized)", # X轴标题
       y = "Cell density",               # Y轴标题
       fill = "Cell type") +             # 图例标题

  # 3.5 多重图例设置
  guides(fill = guide_legend(ncol = 1,
                             override.aes = list(alpha = 1)),  # 显示面积图的填充图例，并设置完全不透明
         color = "none")+                                      # 不显示面积图的框线图例


  # 3.6 设置主题
  theme_classic() +
  theme(
    # 3.6.1 设置网格线
    panel.grid.major.y = element_line(color = "gray90", linewidth = 0.4),
    panel.grid.minor.y = element_blank(),
    panel.grid.major.x = element_blank(),
    panel.grid.minor.x = element_blank(),

    # 3.6.2 设置图例宽高
    legend.key.height = unit(0.30, "cm"),
    legend.key.width  = unit(0.75, "cm"),

    # 3.6.3 横纵轴标题的细节
    axis.title.x = element_text(
      family = "sans",            # serif是系统的衬线字体，sans是系统的非衬线字体; Simsun宋体,Simhei黑体
      size = 12,
      face = "italic",            # 常规字体(plain); 粗体(bold); 斜体(italic); 粗斜体(bold.italic)
      margin = margin(t = 5),     # 到横轴距离
      color = "black"
    ),
    axis.title.y = element_text(
      family = "sans",            # 同理同上，不再赘述
      size = 12,
      face = "italic",
      angle = 90,
      margin = margin(r = 5),     # 到纵轴距离
      color = "black"
    ),

    # 3.6.4 坐标轴刻度格式设置
    axis.text.x = element_text(   # 同理同上，不再赘述
      family = "sans",
      size = 10,
      face = "italic",
      angle = 0,
      margin = margin(t = 3),
      color = "black"
    ),
    axis.text.y = element_text(   # 同理同上，不再赘述
      family = "sans",
      size = 10,
      face = "italic",
      angle = 0,
      margin = margin(r = 3),
      color = "black"
    ),

    # 3.6.5 图例文字大小
    legend.title = element_text(size = 10), # 图例标题大小
    legend.text = element_text(size = 8),   # 图例文字大小

    # 3.6.6 设置边距(是否裁剪白边；是否裁剪到图形)
    plot.margin = margin(0.5, 0.5, 0.5, 0.5, "cm")
  )
