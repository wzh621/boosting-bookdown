# 中英术语表（Chinese--English Glossary） {-}

本表给出讲义中专业名词的英文原始表达。缩写保持英文文献与主流软件中的通常写法；同一术语在正文首次出现后，后文可能只使用中文或缩写。

| 中文术语 | 英文原始表达 | 缩写或说明 |
|:---|:---|:---|
| 提升法 | Boosting | 集成学习范式 |
| 自适应提升 | Adaptive Boosting | AdaBoost |
| 梯度提升 | Gradient Boosting | GBM |
| 梯度提升决策树 | Gradient Boosting Decision Tree | GBDT |
| 极端梯度提升 | eXtreme Gradient Boosting | XGBoost |
| 轻量梯度提升机 | Light Gradient Boosting Machine | LightGBM |
| 类别特征提升 | Categorical Boosting | CatBoost 名称来源 |
| 弱学习器 | Weak Learner | 略优于随机猜测的学习器 |
| 强学习器 | Strong Learner | 组合后的高精度模型 |
| 基学习器 | Base Learner / Base Estimator | 组成集成模型的单个模型 |
| 决策树 | Decision Tree | DT |
| 分类与回归树 | Classification and Regression Tree | CART |
| 决策树桩 | Decision Stump | 深度为 1 的树 |
| 回归树 | Regression Tree | 叶节点输出连续值 |
| 加法模型 | Additive Model | Additive Expansion |
| 逐步加法建模 | Forward Stagewise Additive Modeling | Stagewise Modeling |
| 集成学习 | Ensemble Learning | 多模型组合 |
| 自助聚合 | Bootstrap Aggregating | Bagging |
| 随机森林 | Random Forest | RF |
| 损失函数 | Loss Function | 衡量预测误差 |
| 目标函数 | Objective Function | Loss + Regularization |
| 经验风险 | Empirical Risk | ERM 表示经验风险最小化 |
| 0--1 损失 | Zero--One Loss | 分类错误损失 |
| 指数损失 | Exponential Loss | AdaBoost 的统计解释 |
| 平方损失 | Squared Loss | Squared Error Loss |
| 绝对损失 | Absolute Loss | L1 Loss |
| Huber 损失 | Huber Loss | 稳健损失 |
| 分位数损失 | Quantile Loss | Pinball Loss |
| 对数损失 | Logarithmic Loss | Log Loss |
| 交叉熵 | Cross-Entropy | CE |
| 负对数似然 | Negative Log-Likelihood | NLL |
| 边际 | Margin | 分类中常指 $yF(x)$ |
| 梯度 | Gradient | 一阶导数 |
| Hessian 矩阵 | Hessian Matrix | 二阶导数矩阵 |
| 函数空间梯度下降 | Gradient Descent in Function Space | Functional Gradient Descent |
| 伪残差 | Pseudo-Residual | 损失对当前预测的负梯度 |
| 残差 | Residual | Observed minus Predicted |
| 线搜索 | Line Search | 搜索更新步长 |
| 学习率 | Learning Rate | eta |
| 收缩 | Shrinkage | 缩小单轮更新 |
| 正则化 | Regularization | 控制模型复杂度 |
| 早停 | Early Stopping | 验证性能不再改善时停止 |
| 过拟合 | Overfitting | 训练好、泛化差 |
| 欠拟合 | Underfitting | 模型容量不足 |
| 偏差 | Bias | 系统性误差 |
| 方差 | Variance | 对训练数据扰动的敏感度 |
| 偏差--方差权衡 | Bias--Variance Trade-off | 泛化分析框架 |
| 泛化 | Generalization | 对未见数据的性能 |
| 训练集 | Training Set | 用于拟合模型 |
| 验证集 | Validation Set | 用于选择模型与早停 |
| 测试集 | Test Set | 用于最终无偏评估 |
| 交叉验证 | Cross-Validation | CV |
| 分层交叉验证 | Stratified Cross-Validation | 保持类别比例 |
| 嵌套交叉验证 | Nested Cross-Validation | Nested CV |
| 数据泄漏 | Data Leakage | 使用预测时不可获得的信息 |
| 目标编码 | Target Encoding | Mean Encoding |
| 有序目标统计 | Ordered Target Statistics | CatBoost 类别编码机制 |
| 有序提升 | Ordered Boosting | CatBoost 偏差控制机制 |
| 类别特征 | Categorical Feature | Nominal/Ordinal Feature |
| 高基数类别 | High-Cardinality Categorical Feature | 类别取值很多 |
| 独热编码 | One-Hot Encoding | OHE |
| 缺失值 | Missing Value | NA / NaN |
| 直方图算法 | Histogram-Based Algorithm | Histogram Binning |
| 叶优先生长 | Leaf-wise Growth | Best-first Growth |
| 层优先生长 | Level-wise / Depth-wise Growth | 按层生长 |
| 分裂增益 | Split Gain | 分裂带来的目标下降 |
| 叶权重 | Leaf Weight | 叶节点预测值 |
| 行采样 | Row Subsampling | Instance Subsampling |
| 列采样 | Column Subsampling | Feature Subsampling |
| 基于梯度的单边采样 | Gradient-based One-Side Sampling | GOSS |
| 互斥特征捆绑 | Exclusive Feature Bundling | EFB |
| 随机梯度提升 | Stochastic Gradient Boosting | SGB |
| 退出式加法回归树 | Dropouts meet Multiple Additive Regression Trees | DART |
| 学习排序 | Learning to Rank | LTR |
| 归一化折损累计增益 | Normalized Discounted Cumulative Gain | NDCG |
| 平均准确率均值 | Mean Average Precision | MAP |
| 平均倒数排名 | Mean Reciprocal Rank | MRR |
| 自然梯度提升 | Natural Gradient Boosting | NGBoost |
| 不确定性估计 | Uncertainty Estimation | Predictive Uncertainty |
| 概率校准 | Probability Calibration | Calibration |
| 可靠性图 | Reliability Diagram | Calibration Curve |
| Platt 缩放 | Platt Scaling | Logistic Calibration |
| 等距回归校准 | Isotonic Regression Calibration | Isotonic Calibration |
| 温度缩放 | Temperature Scaling | 分类概率校准方法 |
| 特征重要性 | Feature Importance | Model-based Importance |
| 置换重要性 | Permutation Importance | 打乱特征后的性能下降 |
| 沙普利加性解释 | SHapley Additive exPlanations | SHAP |
| 树模型 SHAP | TreeSHAP | Tree-specific SHAP |
| 部分依赖图 | Partial Dependence Plot | PDP |
| 累积局部效应 | Accumulated Local Effects | ALE |
| 超参数 | Hyperparameter | 训练前设定的参数 |
| 贝叶斯优化 | Bayesian Optimization | BO |
| 网格搜索 | Grid Search | Exhaustive Search |
| 随机搜索 | Random Search | Randomized Search |
| 连续减半 | Successive Halving | 多保真调参方法 |
| 消融实验 | Ablation Study | Ablation |
| 类别不平衡 | Class Imbalance | Imbalanced Classification |
| 精确率--召回率曲线下面积 | Area Under the Precision--Recall Curve | PR-AUC |
| ROC 曲线下面积 | Area Under the Receiver Operating Characteristic Curve | ROC-AUC |
| 均方误差 | Mean Squared Error | MSE |
| 均方根误差 | Root Mean Squared Error | RMSE |
| 平均绝对误差 | Mean Absolute Error | MAE |
| 期望校准误差 | Expected Calibration Error | ECE |
| 数据漂移 | Data Drift | Input/Covariate Drift |
| 概念漂移 | Concept Drift | $P(Y\mid X)$ 发生变化 |
| 推理 | Inference | 用训练好的模型预测 |
| 延迟 | Latency | P50/P95/P99 等分位统计 |
| 吞吐量 | Throughput | 单位时间处理量 |

