from pathlib import Path

import nbformat


ROOT = Path(__file__).resolve().parents[1]
NOTEBOOKS = [
    ROOT / "output/notebooks/boosting_from_scratch_python.ipynb",
    ROOT / "output/notebooks/boosting_from_scratch_R.ipynb",
]

GLOSSARY = """## 术语约定与核心中英词汇（Terminology and Core Glossary）

本 Notebook 采用“中文（English original term，缩写）”的写法：术语首次出现时给出英文原始表达，之后使用中文或公认缩写。完整术语表见 Bookdown 的“中英术语表”章节。

| 中文术语 | 英文原始表达 | 缩写/说明 |
|---|---|---|
| 提升法 | Boosting | 集成学习范式 |
| 自适应提升 | Adaptive Boosting | AdaBoost |
| 梯度提升 | Gradient Boosting | GBM |
| 梯度提升决策树 | Gradient Boosting Decision Tree | GBDT |
| 弱学习器 / 强学习器 | Weak Learner / Strong Learner | 单模型 / 组合模型 |
| 分类与回归树 | Classification and Regression Tree | CART |
| 回归树 | Regression Tree | 叶节点输出连续值 |
| 决策树桩 | Decision Stump | 深度为 1 的树 |
| 加法模型 | Additive Model | 多个基学习器相加 |
| 损失函数 | Loss Function | 衡量预测误差 |
| 平方损失 | Squared Loss | Squared Error Loss |
| 指数损失 | Exponential Loss | AdaBoost 的统计解释 |
| 经验风险 | Empirical Risk | 训练样本损失之和/均值 |
| 残差 | Residual | Observed minus Predicted |
| 伪残差 | Pseudo-Residual | 当前损失的负梯度 |
| 函数空间梯度下降 | Gradient Descent in Function Space | Functional Gradient Descent |
| 学习率 | Learning Rate | 控制单轮更新步幅 |
| 收缩 | Shrinkage | 用学习率缩小更新 |
| 样本权重 | Sample Weight | AdaBoost 的关注度分布 |
| 加权错误率 | Weighted Error Rate | AdaBoost 每轮错误率 |
| 分类边际 | Classification Margin | $yF(x)$ |
| 分裂阈值 | Split Threshold | 决策树切分点 |
| 叶节点 | Leaf Node | Terminal Node |
| 平方误差和 | Sum of Squared Errors | SSE |
| 正则化 | Regularization | 控制模型复杂度 |
| 过拟合 / 欠拟合 | Overfitting / Underfitting | 泛化问题 |
| 训练集 / 验证集 / 测试集 | Training / Validation / Test Set | 数据划分 |
| 早停 | Early Stopping | 验证损失不再改善时停止 |
| 均方误差 | Mean Squared Error | MSE |
| 决策边界 | Decision Boundary | 分类区域分界 |
| 随机种子 | Random Seed | 保证实验可复现 |
| 数值稳定性 | Numerical Stability | 避免溢出、除零等问题 |
| 偏差--方差权衡 | Bias--Variance Trade-off | 泛化分析框架 |
| 消融实验 | Ablation Study | 单独改变一个因素 |
"""

REPLACEMENTS = [
    ("训练/测试划分", "训练/测试划分（train/test split）"),
    ("均方误差", "均方误差（Mean Squared Error, MSE）"),
    ("CART 回归树", "CART 回归树（Classification and Regression Tree, CART regression tree）"),
    ("分裂搜索", "分裂搜索（split search）"),
    ("递归生长", "递归生长（recursive growth）"),
    ("弱学习器", "弱学习器（weak learner）"),
    ("Gradient Boosting 回归", "梯度提升回归（Gradient Boosting Regression）"),
    ("决策树桩（decision stump）", "决策树桩（Decision Stump）"),
    ("平方损失", "平方损失（squared loss）"),
    ("平方误差和", "平方误差和（Sum of Squared Errors, SSE）"),
    ("叶子", "叶节点（leaf node）"),
    ("正则化", "正则化（regularization）"),
    ("残差", "残差（residual）"),
    ("负梯度", "负梯度（negative gradient）"),
    ("伪残差", "伪残差（pseudo-residual）"),
    ("函数空间做梯度下降", "函数空间做梯度下降（gradient descent in function space）"),
    ("学习率", "学习率（learning rate）"),
    ("训练损失", "训练损失（training loss）"),
    ("验证损失", "验证损失（validation loss）"),
    ("早停", "早停（early stopping）"),
    ("加权错误率", "加权错误率（weighted error rate）"),
    ("样本权重", "样本权重（sample weight）"),
    ("分类边界", "分类边界（decision boundary）"),
    ("数值稳定", "数值稳定（numerical stability）"),
    ("随机种子", "随机种子（random seed）"),
    ("过拟合", "过拟合（overfitting）"),
]


def replace_once_in_markdown(notebook, old, new):
    for cell in notebook.cells:
        if (
            cell.cell_type == "markdown"
            and "Terminology and Core Glossary" not in cell.source
            and old in cell.source
        ):
            cell.source = cell.source.replace(old, new, 1)
            return


for path in NOTEBOOKS:
    nb = nbformat.read(path, as_version=4)
    if not any("Terminology and Core Glossary" in c.source for c in nb.cells if c.cell_type == "markdown"):
        nb.cells.insert(1, nbformat.v4.new_markdown_cell(GLOSSARY))
    for old, new in REPLACEMENTS:
        replace_once_in_markdown(nb, old, new)
    nbformat.validate(nb)
    nbformat.write(nb, path)
