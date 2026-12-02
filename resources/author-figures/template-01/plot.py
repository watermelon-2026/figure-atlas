# -*- coding: utf-8 -*-
"""
Created on Mon Apr 13 11:50:57 2026

@author: 小西瓜吖儿
"""

# 1. 设置工作环境
# =============================================================================
# 1.1 导入必要的库
import pandas as pd
import matplotlib.pyplot as plt
import numpy as np
from pathlib import Path

# 1.2 设置工作空间
template_dir = Path(__file__).resolve().parent


# 2. 读取数据
# =============================================================================
data_df = pd.read_excel(template_dir / "data.xlsx")
print("数据预览：")
print(data_df.head())

# 确认列名（x, y, group）
if not {'x', 'y', 'group'}.issubset(data_df.columns):
    raise KeyError("数据必须包含 'x', 'y', 'group' 三列！")



# 3. 定义每条折线的绘图参数
# =============================================================================
groups = data_df['group'].unique()
print(f"检测到组别: {groups.tolist()}")

# 参数顺序务必与 groups 一一对应，若组别数量不为6，请调整列表长度
line_params = {
    'color':      ['#1F77B4', '#FF7F0E', '#2CA02C', 'black', '#9467BD', 'red'], # 线条颜色
    'linestyle':  ['--',      '--',      '--',      '--',    '--',     '--'],   # 线型
    'linewidth':  [2.5,       2.5,       2.5,       2.5,     2.5,      2.5],    # 线宽
    'marker':     ['o',       'v',       '^',       '+',     '*',      's'],    # 标记点符号
    'markersize': [8.5,       8.5,       8.5,       8.5,     8.5,      8.5],    # 标记点大小
    'markeredgewidth': [2.0] * 6,                                               # 用于控制标记点（marker）边框的线条宽度
    'alpha':      [1.0] * 6                                                     # 透明度（折线和标记点全部被控制）
}


# 线型 (linestyle) 参数可用值说明
# =============================================================================
# 字符串简写 | 完整名称      | 线型效果
# ---------------------------------------------------------
# '-'        | 'solid'       | 实线 ——————————
# '--'       | 'dashed'      | 虚线 ---- ---- ----
# '-.'       | 'dashdot'     | 点划线 —·—·—·—·—·—
# ':'        | 'dotted'      | 点线 ···········
# 'None'     | 'none' / ''   | 无线条（不画线）



# Matplotlib 标记点 (marker) 名称与数字代码对照表
# =============================================================================
# 数字代码（部分） |  名称/字符    |  描述
# ---------------------------------------------------------
# 0              |  'o'         |  实心圆
# 1              |  'v'         |  下三角
# 2              |  '^'         |  上三角
# 3              |  '<'         |  左三角
# 4              |  '>'         |  右三角
# 5              |  '8'         |  八边形
# 6              |  's'         |  正方形
# 7              |  'p'         |  五边形
# 8              |  '*'         |  星形
# 9              |  'h'         |  六边形1
# 10             |  'H'         |  六边形2
# 11             |  '+'         |  加号
# 12             |  'x'         |  叉号
# 13             |  'D'         |  菱形
# 14             |  'd'         |  瘦菱形
# 15             |  '|'         |  竖线
# 16             |  '_'         |  横线
# 17             |  0 (整数)    |  票号 (tick left)
# 18             |  1 (整数)    |  票号 (tick right)
# 19             |  2 (整数)    |  票号 (tick up)
# 20             |  3 (整数)    |  票号 (tick down)
# 21             |  4 (整数)    |  细菱形
# 22             |  '.'         |  点
# 23             |  ','         |  像素
# 24             |  'None'      |  无标记
# 注：Matplotlib 中 marker 可传入整数对应的名称，也可直接使用字符。
# 推荐直接使用名称字符以提高可读性。

if len(groups) != len(line_params['color']):
    raise ValueError(f"参数列表长度（{len(line_params['color'])}）与数据中组别数量（{len(groups)}）不一致，请调整！")

# 坐标轴范围（用于后面自适应调整的参考）
x_min, x_max = data_df['x'].min(), data_df['x'].max()
y_min, y_max = data_df['y'].min(), data_df['y'].max()




# 4. 绘制图形
# =============================================================================
plt.figure(figsize=(9, 8))   # 图片大小： 宽×高

# 逐条绘制折线与标记点
for i, grp in enumerate(groups):
    subset = data_df[data_df['group'] == grp].sort_values('x')
    plt.plot(
        subset['x'], subset['y'],
        color=line_params['color'][i],
        linestyle=line_params['linestyle'][i],
        linewidth=line_params['linewidth'][i],
        marker=line_params['marker'][i],
        markersize=line_params['markersize'][i],
        markeredgewidth=line_params['markeredgewidth'][i],
        alpha=line_params['alpha'][i],
        label=grp                      # 图例标签
    )



# 5. 设置坐标轴

# 5.1 坐标轴标题
plt.xlabel("X_Title")
plt.ylabel("Y_Title")

# 5.2 坐标轴范围与刻度（精确设置，可根据需要替换为自适应范围）
# 5.2.1 横轴范围
plt.xlim(-0.1, 1.1)
plt.xticks(np.arange(0, 1.11, 0.1), [f"{t:.1f}" for t in np.arange(0, 1.11, 0.1)])

# 5.2.1 纵轴范围
plt.ylim(0.87, 2.34)
plt.yticks(np.arange(0.94, 2.35, 0.2), [f"{t:.2f}" for t in np.arange(0.94, 2.35, 0.2)])

# ##如果数据范围不确定，可先用以下两行自动缩放，再根据输出调整精确值：
# plt.xlim(x_min - 0.1*(x_max-x_min), x_max + 0.1*(x_max-x_min))
# plt.ylim(y_min - 0.1*(y_max-y_min), y_max + 0.1*(y_max-y_min))



# 6. 主题美化
# =============================================================================
ax = plt.gca()

# 6.1 隐藏上、右边框
ax.spines['top'].set_visible(False)
ax.spines['right'].set_visible(False)
ax.spines['left'].set_linewidth(0.8)
ax.spines['bottom'].set_linewidth(0.8)

# 6.2 网格线：仅 Y 轴主网格，浅灰色
ax.yaxis.grid(True, which='major', color='0.9', linewidth=1.5)   # 使用 '0.9' 灰度值
ax.xaxis.grid(False)
ax.set_axisbelow(True)

# 6.3 刻度线方向朝外
ax.tick_params(axis='both', direction='out', length=4, width=0.8)


# 7. 字体设置（不全局设置，分开指定）
# =============================================================================
# 横轴标题设置
ax.xaxis.label.set_family('DejaVu Sans')   # 字体
ax.xaxis.label.set_size(24)                # 字号
ax.xaxis.label.set_style('italic')         # 字体样式（常规"normal"、斜体"italic"、倾斜体"oblique"）
ax.xaxis.label.set_color('black')          # 字体颜色

# 纵轴标题设置
ax.yaxis.label.set_family('DejaVu Sans')  # 字体
ax.yaxis.label.set_size(24)               # 字号
ax.yaxis.label.set_style('italic')        # 字体样式（常规"normal"、斜体"italic"、倾斜体"oblique"）
ax.yaxis.label.set_color('black')         # 字体颜色

# 横轴刻度标签设置
for label in ax.get_xticklabels():
    label.set_family('DejaVu Sans')       # 字体
    label.set_size(14)                    # 字号
    label.set_style('italic')             # 字体样式（常规"normal"、斜体"italic"、倾斜体"oblique"）
    label.set_weight('bold')              # 字体粗细（可选值：'light'、'normal'、'bold'、'heavy'、'black' 或数值 0-1000）
    label.set_color('black')              # 字体颜色

# 纵轴刻度标签设置
for label in ax.get_yticklabels():
    label.set_family('DejaVu Sans')       # 字体
    label.set_size(14)                    # 字号
    label.set_style('italic')             # 字体样式（常规"normal"、斜体"italic"、倾斜体"oblique"）
    label.set_weight('bold')              # 字体粗细（可选值：'light'、'normal'、'bold'、'heavy'、'black' 或数值 0-1000）
    label.set_color('black')              # 字体颜色

# 8. 调整坐标轴标题到坐标轴距离
ax.xaxis.labelpad = 12   # 横轴标题距离
ax.yaxis.labelpad = 12   # 纵轴标题距离

# 9. 图例设置
# 创建图例，放置在坐标轴右侧外部居中
legend = ax.legend(
    frameon=False,
    handlelength=3.6,
    handletextpad=0.5,
    loc='center left',                       # 图例的“左侧中心”作为对齐点
    bbox_to_anchor=(1.02, 0.5)               # 对齐点位于坐标轴右侧边界外（x=1.02），y=0.5 即垂直居中
)


# 如果想让图例放在图片内部，可以运行这部分代码
# legend = ax.legend(frameon=False,          # 是否显示图例的边框
#                    handlelength =3.6,      # 图例中代表线条/标记的线段长度
#                    handletextpad =0.5,     # 图例符号与文字之间的水平间距
#                    loc='best')             # 图例的放置位置（'best' → 自动选择遮挡最少的位置）


for text in legend.get_texts():
    text.set_family('DejaVu Sans')           # 图例的字体
    text.set_size(16)                        # 图例的字体大小


# 图形边距(这里不用调整)
plt.subplots_adjust(left=0.12, right=0.95, top=0.92, bottom=0.12)


# 保存图片
plt.savefig(template_dir / "折线图_Python.png",   # 可保存为 PNG、PDF、SVG、EPS 等多种格式
            dpi=300,               #分辨率
            bbox_inches='tight')  # 控制保存时的边界裁剪范围(自动计算并裁剪掉图形周围多余的空白边距，使保存的图片仅包含有效内容区域)


# 显示图形
plt.show()
