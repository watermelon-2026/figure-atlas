# 在包含 data.xlsx 的目录中运行此脚本。

# 1.清除所有对象
rm(list = ls())


# 2.准备工作环境
library(vegan) # 专用于群落生态学数据分析的包(vegan 默认要求数据为数据框，其中行是样本，列是物种/OTU)
library(readxl)
library(linkET)
library(ggplot2)
library(dplyr)


# 3.读取数据
Species_df   <- read_xlsx("data.xlsx", sheet = "Species")
Chemistry_df <- read_xlsx("data.xlsx", sheet = "Chemistry")

#----------------------------------------------------------
# linkET包函数学习

# 1.  correlate函数可以计算数据的相关性
#correlate(Chemistry_df, method = "spearman") # ("pearson", "spearman", "kendall")
#----------------------------------------------------------


# 4.Mantel分析
mantel_result <- mantel_test(Species_df, Chemistry_df,
                                spec_select = list(Group1 = 1:7,
                                                   Group2 = 8:18,
                                                   Group3 = 19:37,
                                                   Group4 = 38:44
                                )) %>%


mutate(
  # rd代表相关性
  rd = cut(r, breaks = c(-Inf, 0.2, 0.4, Inf),
           labels    = c("< 0.2", "0.2 - 0.4", ">= 0.4")
           ),
  # pd代表显著性
  pd = cut(p, breaks = c(-Inf, 0.01, 0.05, Inf),
           labels    = c("< 0.01", "0.01 - 0.05", ">= 0.05")
           )
       )


# 5.绘图
qcorrplot(correlate(Chemistry_df, method = "pearson"),
          type = "lower",
          diag = FALSE)+
  geom_square()+
  geom_couple(aes(color = pd, size = rd),
              data = mantel_result,
              curvature = 0.1)+
  scale_fill_gradientn(colours = RColorBrewer::brewer.pal(5, "BrBG"))+
  scale_fill_gradientn(colours = colorRampPalette(colors = c("#3fa9f5", "white", "#e74a32"),
                                                  space = "Lab")(10),
                       limits = c(-1, 1),
                       breaks = seq(-1, 1 ,0.5))+
  scale_size_manual(values = c(0.5, 1, 2))+
  scale_colour_manual(values = color_pal(3))+
  guides(size = guide_legend(title = "Mantel's r",
                             override.aes = list(colour = "grey35"),
                             order = 2),
         colour = guide_legend(title = "Mantel's p",
                               override.aes = list(size = 3),
                               order = 1),
         fill = guide_colorbar(title = "Spearson's r", order = 3))+



# 6.添加显著性标记
geom_mark(size = 4,
          only_mark = T,
          sig_level = c(0.05, 0.01, 0.001),
          sig_thres = 0.05,
          colour = "black")
