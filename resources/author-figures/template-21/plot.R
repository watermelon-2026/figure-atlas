# 在包含 data.xlsx 的目录中运行此脚本。

# 设置工作环境
library(readxl)
library(tidyr)
library(ggplot2)
library(showtext)
library(dplyr)
library(rstatix)
library(multcompView)

# 添加中文字体支持
font_dir <- Sys.getenv("FIGURE_ATLAS_FONT_DIR", unset = file.path(Sys.getenv("WINDIR"), "Fonts"))
simsun_path <- file.path(font_dir, "simsun.ttc")
if (file.exists(simsun_path)) font_add("simsun", simsun_path)
simhei_path <- file.path(font_dir, "simhei.ttf")
if (file.exists(simhei_path)) font_add("simhei", simhei_path)
showtext_auto()

# 读取数据
data_df <- read_excel("data.xlsx")

# 宽数据转换为长数据
long_df <- data_df %>%
  pivot_longer(
    cols = everything(),
    names_to = "Group",
    values_to = "value",
    values_drop_na = TRUE
  )

# 创建颜色列表
Box_params <- list(
  color1 = c("#A257C2", "orange", "skyblue", "#176246")
)

# 创建抖动点位置调整对象
pos <- position_jitter(width = 0.2, seed = 123)

# 执行方差分析和事后检验
anova_res <- long_df %>% anova_test(value ~ Group)
tukey_res <- long_df %>% tukey_hsd(value ~ Group)

# 计算各组的均值，并按均值从大到小排序
group_means <- long_df %>%
  group_by(Group) %>%
  summarise(mean_value = mean(value, na.rm = TRUE)) %>%
  arrange(desc(mean_value))

# 获取原始顺序（保持图形不变）
original_order <- unique(long_df$Group)

# 按照均值顺序重新排列组（仅用于字母标记）
ordered_groups <- group_means$Group

# 生成差异矩阵（使用均值排序后的组）
diff_matrix <- matrix(1, nrow = length(ordered_groups), ncol = length(ordered_groups),
                      dimnames = list(ordered_groups, ordered_groups))

# 填充差异矩阵
for(i in 1:nrow(tukey_res)) {
  group1 <- as.character(tukey_res$group1[i])
  group2 <- as.character(tukey_res$group2[i])
  if(group1 %in% ordered_groups & group2 %in% ordered_groups) {
    diff_matrix[group1, group2] <- tukey_res$p.adj[i]
    diff_matrix[group2, group1] <- tukey_res$p.adj[i]
  }
}
diag(diff_matrix) <- 0

# 生成字母标记（按照均值顺序）
letters <- multcompLetters(diff_matrix, threshold = 0.05)

# 创建字母标记数据框（保持原始顺序）
letter_df <- data.frame(
  Group = original_order,
  letter = letters$Letters[match(original_order, names(letters$Letters))]
)

# 计算每个组的最大值位置用于字母标记
max_values <- long_df %>%
  group_by(Group) %>%
  summarise(max_value = max(value, na.rm = TRUE))

letter_df <- merge(letter_df, max_values, by = "Group")

# 确保字母标记数据框的Group顺序与绘图数据一致
letter_df$Group <- factor(letter_df$Group, levels = original_order)
letter_df <- letter_df[order(letter_df$Group), ]

# 打印均值顺序和对应的字母标记，用于验证
cat("各组均值排序（从大到小）:\n")
print(group_means)
cat("\n对应的字母标记（保持原始顺序）:\n")
print(letter_df)

# 绘制图表 - 保持所有图形元素不变，只修改字母标记
p <- ggplot(long_df, aes(x = Group, y = value, fill = Group, colour = Group)) +

  # 数据点
  geom_jitter(position = pos, size = 3.5, shape = 16, stroke = 1.2, alpha = 0.4) +
  geom_jitter(position = pos, size = 3.5, shape = 1, stroke = 1, alpha = 1) +

  # 小提琴图和箱线图
  geom_violin(linewidth = 0.8, width = 0.8, color = "black", alpha = 0) +
  geom_boxplot(linewidth = 0.8, width = 0.3, outlier.shape = NA, alpha = 0,
               fatten = 1.5, color = "black") +

  # 显著性字母标记
  geom_text(data = letter_df,
            aes(x = Group, y = 51, label = letter),
            size = 6, color = "black", fontface = "bold", family = "serif") +

  # 坐标轴设置
  scale_y_continuous(limits = c(0, 55),
                     breaks = seq(0, 50, by = 10),
                     expand = c(0, 0)) +

  # 轴标题
  labs(x = "Player Group",
       y = "Performance Score",
       caption = paste("单因素方差分析: F(", anova_res$DFn, ",", anova_res$DFd, ") = ",
                       round(anova_res$F, 2), ", p = ",
                       ifelse(anova_res$p < 0.001, "<0.001", round(anova_res$p, 3)))) +

  # 应用颜色 - 保持原始颜色顺序
  scale_fill_manual(values = Box_params$color1) +
  scale_color_manual(values = Box_params$color1) +

  # 保持x轴顺序不变
  scale_x_discrete(limits = original_order) +

  theme_bw() +
  theme(
    panel.grid.major.x = element_blank(),
    panel.grid.minor.x = element_blank(),
    panel.grid.major.y = element_line(color = "gray90", linewidth = 0.4),
    panel.grid.minor.y = element_blank(),
    axis.ticks.length = unit(-0.1, "cm"),
    axis.title.x = element_text(color = "black", family = "sans", size = 12,
                                face = "italic", margin = margin(t = 5)),
    axis.title.y = element_text(color = "black", family = "sans", size = 12,
                                face = "italic", angle = 90, margin = margin(r = 5)),
    axis.text.x = element_text(color = "black", family = "serif", size = 10,
                               face = "bold.italic", margin = margin(t = 3)),
    axis.text.y = element_text(color = "black", family = "serif", size = 10,
                               face = "bold.italic", margin = margin(r = 3)),
    plot.caption = element_text(family = "serif", size = 10, hjust = 0.5,
                                margin = margin(t = 10)),
    plot.margin = margin(0.5, 0.5, 0.5, 0.5, "cm")
  ) +
  guides(fill = "none", color = "none")

# 显示图表
print(p)

# 保存图表
ggsave("corrected_letter_order_only.png", plot = p, width = 8, height = 6, dpi = 300)
