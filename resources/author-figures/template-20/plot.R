# 在包含 data.xlsx 的目录中运行此脚本。

# 设置工作环境
library(readxl)
library(tidyr)
library(ggplot2)
library(showtext)
# library(ggbeeswarm) # 限制抖动点在小提琴内部



# 添加中文字体支持
font_dir <- Sys.getenv("FIGURE_ATLAS_FONT_DIR", unset = file.path(Sys.getenv("WINDIR"), "Fonts"))
simsun_path <- file.path(font_dir, "simsun.ttc")
if (file.exists(simsun_path)) font_add("simsun", simsun_path) # 宋体
simhei_path <- file.path(font_dir, "simhei.ttf")
if (file.exists(simhei_path)) font_add("simhei", simhei_path) # 黑体
showtext_auto() # 启用字体渲染



# 读取数据
data_df <- read_excel("data.xlsx")

# 创建箱线图颜色列表
Box_params <- list(
  color1 = c("#A257C2",  "orange",  "skyblue",  "#176246")

)


# 宽数据转换为长数据
long_df <- data_df %>%
  pivot_longer(
    cols = everything(),  # 选择所有列
    names_to = "variable",  # 新列名：存储原列名
    values_to = "value",    # 新列名：存储数值
    values_drop_na = TRUE   # 自动删除NA值
  )


# # 调整列的显示顺序
# long_df$variable  <- factor(long_df$variable,
#                           levels = c("Player.1", "Player.2", "Player.3", "Player.4")) # 可以通过改为 levels = rev(c()) 来翻转顺序


# 创建一个 [抖动点] 共享的位置调整对象
pos <- position_jitter(
  width = 0.2,  # 水平抖动范围
  seed = 123    # 设置相同的随机种子
)

# 绘制箱线图+抖动点
ggplot(long_df, aes(x = variable, y = value, fill = variable, colour = variable)) +




  # 绘制随机抖动的数据点(内部填充)
  geom_jitter(
    position = pos,        # 使用相同的位置调整(和width参数二者同时只能使用其一)
    #width = 0.2,          # 水平抖动范围(和position参数二者同时只能使用其一)
    size = 3.5,            # 点的大小
    shape = 16,            # 21为带边框的圆形 --- 1(圆形框); 16(实心圆形); 21(填充圆形，有边框)
    stroke = 1.2,          # 边框厚度 (21号填充圆形用)
    alpha = 0.4            # 内部填充透明度
  )+



  # 绘制随机抖动的数据点(外部边框)
  geom_jitter(
    position = pos,        # 使用相同的位置调整(和width参数二者同时只能使用其一)
    #width = 0.2,          # 水平抖动范围(和position参数二者同时只能使用其一)
    size = 3.5,            # 点的大小
    shape = 1,             # 21为带边框的圆形 --- 1(圆形框); 16(实心圆形); 21(填充圆形，有边框)
    stroke = 1,            # 边框厚度 (21号填充圆形用)
    alpha = 1              # 边框透明度
  )+



  # 绘制小提琴图
  geom_violin(linewidth = 0.8,      # 小提琴边框线的宽度
              width = 0.8,          # 小提琴的"胖瘦"(宽窄小提琴)
              color = "black",      # 小提琴边框的颜色
              alpha = 0             # 内部填充色的透明度(0-1之间)
  ) +

  # 绘制箱线图
  geom_boxplot(linewidth = 0.8,      # 箱线的宽度
               width = 0.3,          # 箱子的"胖瘦"(宽窄箱子)
               outlier.shape = NA,   # 异常值的显示方式(NA代表隐藏异常值，不绘制数据点)
               alpha = 0,            # 透明度
               fatten = 1.5,         # 中位线宽度(ggplot2版本4.0.0为median.linewidth参数)
               color = "black"
  )+




  # 设置坐标轴
  scale_y_continuous(limits = c(0, 50),
                     breaks = seq(0, 50, by = 10),
                     labels = function(y) sprintf("%.0f", y),
                     expand = c(0, 0)
  )+

  # 坐标轴标题
  labs(x = "X_Title", # 横轴标题
       y = "Y_Title"  # 纵轴标题
       ) +


  # 把预设颜色搞里头
  scale_fill_manual(values = Box_params$color1) +
  scale_color_manual(values = Box_params$color1) +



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
