# 在包含 data.xlsx 的目录中运行此脚本。

# 使用corrplot包绘制热图
#--------------------
# 1.准备工作环境
library(readxl)
library(corrplot)
library(dplyr)
library(reshape2)


# 2.设置全局字体(影响所有字体)
par(family = "serif" , # 字体
    font = 4           # 字体样式( 1=常规, 2=粗体, 3=斜体, 4=粗斜体)
    )

# 3.读取数据
data_path <- "data.xlsx"
data <- read_excel(data_path)
# 检查数据结构(一定要确保数据为数值型)
#--------------------------------------
str(data)    #显示数据的结构(structure)
head(data)   #显示数据的前几行
#--------------------------------------


# 4.数据清洗
clean_data <- na.omit(data)     # 删除缺失值
# 注: na.omit()的主要作用是删除包含任何缺失值（NA）的行，返回一个"干净"的数据集
#-------------------------------------------
# 检查数据清洗后维度(行数×列数)
dim(clean_data)
#pairs(clean_data)  # 绘制散点图看是否线性关系



# 5.计算相关系数矩阵
cor_matrix <- cor(clean_data, method = "spearman")  # "pearson"(数据正态); "spearman"(数据非正态,异常值)


# # 计算 p 值矩阵 (关键修改：使用实际数据计算p值)
p_matrix <- cor.mtest(clean_data, method = "spearman")$p




# 6.使用corrplot包绘制热图


# 6.0 设置图形边距 (下左上右)
par(oma = c(0.5, 0.5, 0.5, 0.5))         # 增加外侧边距 (单位：行)

# 6.1 绘制下三角(椭圆、添加显著性)
corrplot(cor_matrix,                 # 需要可视化的矩阵
         method = "ellipse",         # 可视化方法 (圆形circle, 方形square, 椭圆ellipse, 数值number, 阴影shade, 色块color, 饼图pie)
         type   = "lower",           # 显示区域 (上三角upper, 下三角lower, 全部full)
         col = COL2("PRGn", 256),    # 自定义色带
         #outline = "n",

         # 聚类分析(将行为相似的变量聚集在一起, 揭示数据中的自然分组结构)
         order = "hclust",           # 层次聚类( 请自行了解其他聚类排序方法: “original”, “AOE”, “FPC”, “hclust”, “alphabet”)
         hclust.method = "ward.D2",  # 聚类方法
         addrect = 3,                # 分组数量

         # 聚类方法说明
         # 方法、特点、适用场景
         # —————————————————————
         # ward.D2  |   最小化组内方差, 形成紧凑簇  |  生态学首选, 组大小均衡  |
         # —————————————————————
         # complete |  	基于最大距离(最远邻)        |  识别紧凑圆形簇          |
         # —————————————————————
         # single   |   基于最小距离(最近邻)        |  易形成链状簇            |
         # —————————————————————
         # average  |   基于平均距离                |  平衡簇大小和形状        |
         # —————————————————————

         # 标签设置
         tl.col = "black",          # 标签颜色
         tl.srt = 45,               # 标签旋转角度
         tl.cex = 0.8,              # 标签大小
         tl.pos = "lt",              # 标签位置(左上"lt", )


         # ===== 添加显著性标记 =====
         p.mat = p_matrix,
         sig.level = c(0.05),
         insig = "pch",   # 显著性标注样式("pch", "p-value", "blank", "n", "label_sig")
         pch.cex = 0.8,         # 显著性标记大小
         pch.col = "black",      # 显著性标记颜色

         # ===== 修改colorbar位置 =====
         cl.pos = "r",              # 颜色条位置：右侧
         cl.ratio = 0.15,            # 颜色条宽度比例
         cl.align.text = "l",        # 文本对齐方式
         cl.offset = 0.3,           # 颜色条偏移量
         cl.length = 11,             # 颜色条刻度数量
         cl.cex = 0.8              # 颜色条文本大小


         )

# 6.2 绘制上三角(相关性系数、不显著叉号)
corrplot(cor_matrix,
         add = TRUE,
         col = COL2("PRGn", 256),    # 自定义色带
         method = "number",
         type = "upper",
         number.cex = 0.78,        # 相关性系数大小
         tl.pos = 'n',            # 标签位置
         cl.pos = 'n',
         # 聚类分析(将行为相似的变量聚集在一起, 揭示数据中的自然分组结构)
         order = "hclust",           # 层次聚类( 请自行了解其他聚类排序方法: “original”, “AOE”, “FPC”, “hclust”, “alphabet”)
         hclust.method = "ward.D2",  # 聚类方法
         addrect = 3,                # 分组数量

         diag = TRUE   # 对角线有无
         )
