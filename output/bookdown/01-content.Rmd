# 一页总览（At a Glance）

Boosting（提升法）的核心是：**按顺序训练一组弱学习器（weak learners），每一步重点修正当前模型的错误，最后把它们加权组合成强学习器（strong learner）**。现代结构化数据（structured data）任务中，弱学习器几乎总是浅层回归树（shallow regression tree）。

::: {.boost-flow aria-label="Boosting 训练流程"}
初始化模型　→　计算当前误差　→　训练一棵弱树　→　缩放并累加　→　重复直到早停
:::

  **方法**         核心机制                                主要优势                             典型使用场景
  ---------------- --------------------------------------- ------------------------------------ --------------------------
  **AdaBoost**     提高错分样本权重                        思想直观、经典理论清晰               教学、小中型干净二分类
  **GBDT / GBM**   拟合损失的负梯度                        可适配多种损失，统一框架             通用回归与分类基线
  **XGBoost**      二阶近似、正则化、稀疏感知、直方图      稳健、生态完整、约束与分布式能力强   通用表格数据、竞赛、生产
  **LightGBM**     直方图、leaf-wise 生长、GOSS/EFB 思想   大样本高维训练快、内存效率高         大规模表格数据、快速迭代
  **CatBoost**     有序 Boosting、有序目标统计、对称树     原生类别特征，减少目标泄漏偏差       类别变量多或高基数的数据
  **HistGBDT**     原生直方图实现                          依赖少、与 sklearn 流程紧密          中大型数据的可靠基线
  **扩展方法**     DART、LambdaMART、NGBoost 等            面向过拟合、排序或不确定性           专门任务

  : 主流方法的定位

::: {.key-point}
**要点：**“XGBoost、LightGBM、CatBoost”主要是成熟的梯度提升树系统；它们不是与 GBDT 完全并列的数学范式，而是在目标函数、树生长、类别处理和系统优化上的不同实现。
:::

# 统一数学视角（Unified Mathematical View）

## 加法模型（Additive Model）

给定样本 $\mathcal D=\{(\mathbf{x}_i,y_i)\}_{i=1}^n$，Boosting 构造 $$F_M(\mathbf{x})=F_0(\mathbf{x})+\sum_{m=1}^{M}\eta\,\rho_m h_m(\mathbf{x}),$$ 其中 $h_m$ 是第 $m$ 个弱学习器，$\rho_m$ 是步长，$\eta\in(0,1]$ 是学习率（shrinkage）。目标是最小化经验风险 $$\min_F\sum_{i=1}^n L\bigl(y_i,F(\mathbf{x}_i)\bigr).$$ 它与普通集成的关键差别是：学习器**串行依赖**。Bagging/随机森林并行降低方差；Boosting 逐步降低偏差，同时通过收缩、采样和树约束控制方差。

## 梯度提升（Gradient Boosting）：在函数空间做梯度下降

第 $m$ 轮计算伪残差 $$r_{im}=-\left.\frac{\partial L(y_i,F(\mathbf{x}_i))}{\partial F(\mathbf{x}_i)}\right|_{F=F_{m-1}},$$ 再用弱学习器拟合 $\{(\mathbf{x}_i,r_{im})\}$，并通过线搜索确定 $\rho_m$： $$\begin{aligned}
h_m &\approx \arg\min_h \sum_i(r_{im}-h(\mathbf{x}_i))^2,\\
\rho_m&=\arg\min_\rho\sum_i L\bigl(y_i,F_{m-1}(\mathbf{x}_i)+\rho h_m(\mathbf{x}_i)\bigr),\\
F_m&=F_{m-1}+\eta\rho_m h_m.\end{aligned}$$ 平方误差下，负梯度就是普通残差 $y_i-F_{m-1}(x_i)$；二元对数损失下，它反映概率预测与标签之间的偏差。

## 偏差--方差（Bias--Variance）与关键旋钮

-   $M$ 增大通常降低偏差，但训练变慢并可能过拟合；使用验证集早停。

-   $\eta$ 减小使每棵树贡献更小，通常需要更大的 $M$，但泛化更稳。

-   树越深或叶子越多，交互表达越强，方差也越大。

-   行/列采样引入随机性，常可降低方差并加速。

-   叶子最小样本数、最小 Hessian、分裂最小增益和 $L_1/L_2$ 正则化抑制复杂度。

# 经典算法（Classical Algorithms）

## AdaBoost：样本重加权（Sample Reweighting）

### 历史出发点：从弱学习（Weak Learning）到自适应资源分配

Boosting 最初要回答的理论问题是：一个只比随机猜测略好的**弱学习器**，能否被系统地转化为任意准确的**强学习器**？Freund 与 Schapire 的 AdaBoost 来自更一般的在线决策与乘法权重思想：把当前权重看成有限"注意力资源"，本轮预测正确的样本减少资源，预测错误的样本保留或增加资源，于是下一轮弱学习器会看到一个更困难的分布[@freund1997]。

这里有一个容易混淆的历史细节：原始 AdaBoost 是从乘法权重与弱学习理论推导的；"最小化指数损失"是后来极有解释力的统计视角，它解释了同一组更新为何自然，但不应倒置成唯一的原始动机[@friedman2000]。

二分类令 $y_i\in\{-1,+1\}$，初始分布 $w_i^{(1)}=1/n$。第 $m$ 轮弱学习器在当前分布上训练 $h_m(x)\in\{-1,+1\}$，其加权错误率为 $$\epsilon_m=\sum_{i=1}^n w_i^{(m)}\mathbb I\{y_i\ne h_m(x_i)\},
\qquad \sum_iw_i^{(m)}=1.$$ 若 $\epsilon_m<1/2$，该学习器优于随机猜测。最终模型采用加权多数投票 $$F_M(x)=\sum_{m=1}^M\alpha_mh_m(x),\qquad H(x)=\operatorname{sign}\{F_M(x)\}.$$

### 为什么指数损失（Exponential Loss）是一个合理选择？

分类真正关心的是 $0$--$1$ 损失 $\mathbb I\{yF(x)\le0\}$，但它不连续、几乎处处梯度为零，难以逐步优化。定义 margin 为 $yF(x)$，则 $$\mathbb I\{yF(x)\le0\}\le \exp\{-yF(x)\}.$$ 指数损失因此是训练错误的光滑上界。它还有两个特殊优点：一是加法更新后能够乘法分解，从而形成样本权重；二是每轮步长有闭式解。代价是它会指数级惩罚负 margin，因此对离群点和错误标签敏感。

指数损失也具有正确的分类方向。令 $p(x)=P(Y=1\mid X=x)$，固定 $x$ 时的条件风险为 $$R(F\mid x)=p(x)e^{-F(x)}+[1-p(x)]e^{F(x)}.$$ 令导数为零，得到 $$\begin{aligned}
-p e^{-F}+(1-p)e^F&=0,\\
e^{2F}&=\frac{p}{1-p},\\
F^*(x)&=\frac12\log\frac{p(x)}{1-p(x)}.\end{aligned}$$ 所以 $\operatorname{sign}(F^*)$ 与 Bayes 最优分类方向一致，并且可由 $p(x)=1/[1+\exp\{-2F(x)\}]$ 恢复概率意义。需要注意，AdaBoost 的原始分数通常并未良好校准，实践中仍应单独检查概率校准。

### 由指数损失逐步推出弱学习器权重

在第 $m$ 轮固定已有模型 $F_{m-1}$ 和候选弱学习器 $h_m$，只选择步长 $\alpha$： $$\begin{aligned}
\mathcal L(\alpha)
&=\sum_i\exp\{-y_i[F_{m-1}(x_i)+\alpha h_m(x_i)]\}\\
&=\sum_i \underbrace{\exp\{-y_iF_{m-1}(x_i)\}}_{\widetilde w_i^{(m)}}
          \exp\{-\alpha y_ih_m(x_i)\}.\end{aligned}$$ 将 $\widetilde w_i$ 归一化为 $w_i$。正确分类时 $y_ih_m=+1$，错分时为 $-1$，于是忽略与 $\alpha$ 无关的常数后 $$\mathcal L(\alpha)=(1-\epsilon_m)e^{-\alpha}+\epsilon_me^{\alpha}.$$ 求导并令其为零： $$\begin{aligned}
-(1-\epsilon_m)e^{-\alpha}+\epsilon_me^\alpha&=0,\\
e^{2\alpha}&=\frac{1-\epsilon_m}{\epsilon_m},\\
\alpha_m&=\boxed{\frac12\log\frac{1-\epsilon_m}{\epsilon_m}}.\end{aligned}$$ 因此 $\epsilon_m$ 越小，投票权越大；$\epsilon_m=1/2$ 时 $\alpha_m=0$；若大于 $1/2$，可翻转二分类器的输出方向。

### 由加法模型推出样本权重更新

下一轮的未归一化权重等于新的指数损失贡献： $$\begin{aligned}
\widetilde w_i^{(m+1)}
&=\exp\{-y_iF_m(x_i)\}\\
&=\exp\{-y_iF_{m-1}(x_i)\}\exp\{-\alpha_my_ih_m(x_i)\}\\
&=\widetilde w_i^{(m)}\exp\{-\alpha_my_ih_m(x_i)\}.\end{aligned}$$ 归一化后得到标准 AdaBoost 更新 $$\boxed{w_i^{(m+1)}=
\frac{w_i^{(m)}\exp\{-\alpha_my_ih_m(x_i)\}}{Z_m}},
\quad
Z_m=\sum_iw_i^{(m)}\exp\{-\alpha_my_ih_m(x_i)\}.$$ 正确点乘 $e^{-\alpha_m}$，错分点乘 $e^{+\alpha_m}$。因此真正变化的是**相对权重**；除以 $Z_m$ 只是把总和恢复为 1。

### 训练错误为什么会下降？

因为 $0$--$1$ 损失被指数损失上界控制，且每轮归一化常数为 $$Z_m=(1-\epsilon_m)e^{-\alpha_m}+\epsilon_me^{\alpha_m}
=2\sqrt{\epsilon_m(1-\epsilon_m)},$$ 所以训练错误率满足 $$\widehat R_{\mathrm{train}}
\le \frac1n\sum_i e^{-y_iF_M(x_i)}
=\prod_{m=1}^M Z_m.$$ 若写 $\epsilon_m=1/2-\gamma_m$，则可进一步得到常用上界 $$\widehat R_{\mathrm{train}}\le
\exp\left(-2\sum_{m=1}^M\gamma_m^2\right).$$ 这说明只要每轮都保持正的弱学习优势 $\gamma_m>0$，训练错误上界会快速下降；但该结论不保证在标签噪声下仍有良好测试误差。

## 梯度提升 / 梯度提升决策树（Gradient Boosting / GBDT）

Friedman 将 Boosting 推广为对任意可微损失的函数空间优化[@friedman2001]。其关键变化是：不再把"错分样本加权"当作唯一机制，而把新学习器理解为经验风险在**函数空间中的下降方向**。

### 第一步：逐步加法优化（Stagewise Additive Optimization）

理想目标是 $$F^*=\arg\min_F\sum_{i=1}^nL(y_i,F(x_i)).$$ 直接在所有函数中搜索不可行，因此采用前向逐步策略。在已有 $F_{m-1}$ 后，只寻找一个新函数 $h_m$ 和步长 $\rho_m$： $$(\rho_m,h_m)=\arg\min_{\rho,h}
\sum_iL\bigl(y_i,F_{m-1}(x_i)+\rho h(x_i)\bigr).$$ 即使 $h$ 被限制为浅树，联合优化树结构与步长仍很困难，于是进一步采用梯度近似。

### 第二步：计算函数空间负梯度（Negative Functional Gradient）

把每个训练点上的函数值 $F(x_i)$ 看成一个坐标。经验风险对第 $i$ 个坐标的负梯度为 $$r_{im}=-\left.
\frac{\partial L(y_i,F(x_i))}{\partial F(x_i)}
\right|_{F=F_{m-1}}.$$ 如果允许为每个样本单独修改预测，最速下降会直接沿向量 $(r_{1m},\ldots,r_{nm})$ 移动。但那只会记住训练样本，无法对新 $x$ 泛化。因此用弱学习器类 $\mathcal H$ 中的一棵树去逼近这个方向： $$h_m=\arg\min_{h\in\mathcal H}\sum_i[r_{im}-h(x_i)]^2.$$ 这里的平方拟合损失只是把梯度向量投影到"可由浅树表示的函数集合"；它不要求原任务本身使用平方损失。

### 第三步：确定步长（Step Size）并更新

树结构确定后，沿该方向做一维线搜索： $$\rho_m=\arg\min_\rho\sum_i
L\bigl(y_i,F_{m-1}(x_i)+\rho h_m(x_i)\bigr),
\qquad
F_m=F_{m-1}+\eta\rho_mh_m.$$ 其中 $\eta\in(0,1]$ 是 shrinkage。线搜索给出本轮理想步长，$\eta$ 再有意缩小它，相当于只部分相信单棵树，以更多轮换取更细的优化路径和更强正则化。

### 树叶中的线搜索（Leaf-wise Line Search）

回归树把输入空间划成叶区 $R_{jm}$，第 $m$ 棵树写成 $$h_m(x)=\sum_{j=1}^{J_m}\gamma_{jm}\mathbb I(x\in R_{jm}),\quad
\gamma_{jm}=\arg\min_\gamma\sum_{x_i\in R_{jm}}L(y_i,F_{m-1}(x_i)+\gamma).$$ 不同叶子可选择不同的 $\gamma_{jm}$，因此比全树共享一个 $\rho_m$ 更灵活。最终更新为 $$F_m(x)=F_{m-1}(x)+\eta\sum_{j=1}^{J_m}\gamma_{jm}\mathbb I(x\in R_{jm}).$$

### 平方损失（Squared Loss）为何变成普通残差（Residual）？

令 $L(y,F)=\frac12(y-F)^2$，则 $$\begin{aligned}
\frac{\partial L}{\partial F}&=F-y,\\
r_{im}&=-(F_{m-1}(x_i)-y_i)=y_i-F_{m-1}(x_i).\end{aligned}$$ 初始常数由 $$F_0=\arg\min_c\sum_i\frac12(y_i-c)^2$$ 得到。对 $c$ 求导：$\sum_i(c-y_i)=0$，所以 $F_0=\bar y$。固定叶区后，叶值同样是该叶中残差均值： $$\gamma_{jm}=\frac{1}{|R_{jm}|}\sum_{x_i\in R_{jm}}
[y_i-F_{m-1}(x_i)].$$ 这正对应从零实现代码中的"初始化为均值、计算 residual、用树拟合 residual、按学习率累加"四行。

### 二元对数损失（Binary Log Loss）的伪残差（Pseudo-Residual）

若 $y_i\in\{0,1\}$，令 $p_i=\sigma(F_i)=1/(1+e^{-F_i})$，二元交叉熵可写成 $$L(y_i,F_i)=\log(1+e^{F_i})-y_iF_i.$$ 于是 $$\frac{\partial L}{\partial F_i}=p_i-y_i,\qquad
r_{im}=y_i-p_i.$$ 所以分类 GBDT 拟合的不是硬标签错误，而是"真实标签减当前概率"。一个被模型以 $0.99$ 概率正确预测的样本梯度很小；一个真实为 1 却只预测 $0.1$ 的样本梯度很大。

常见损失包括平方误差、绝对误差、Huber、Quantile、二元/多元交叉熵、Poisson 与 Tweedie。损失应由业务分布和决策代价决定，不应只沿用默认值。

## 随机梯度提升（Stochastic Gradient Boosting）

每轮只从训练集无放回抽取一部分样本训练新树，即 $\texttt{subsample}<1$。它把 Bagging 的随机性引入 Boosting，常带来更好的泛化与更低成本。若再做列采样，可进一步去相关；代价是单轮梯度估计噪声变大。

# 现代梯度提升树系统（Modern Gradient-Boosted Tree Systems）

## XGBoost

XGBoost 在第 $t$ 轮最小化带树复杂度正则的目标[@chen2016]： $$\mathcal L^{(t)}=\sum_i l\bigl(y_i,\hat y_i^{(t-1)}+f_t(x_i)\bigr)+\Omega(f_t),\qquad
\Omega(f)=\gamma T+\frac12\lambda\lVert\mathbf{w}\rVert_2^2+\alpha\lVert\mathbf{w}\rVert_1.$$ 对损失做二阶 Taylor 近似，令 $g_i=\partial_{\hat y}l$、$h_i=\partial^2_{\hat y}l$。对叶子 $j$ 的样本集合 $I_j$，有 $$\begin{aligned}
l(y_i,\hat y_i^{(t-1)}+f_t(x_i))
&\approx l(y_i,\hat y_i^{(t-1)})+g_if_t(x_i)+\frac12h_if_t^2(x_i).\end{aligned}$$ 去掉与新树 $f_t$ 无关的常数，并令样本 $i$ 落入叶 $q(x_i)$、叶权重为 $w_{q(x_i)}$，可把目标按叶子重新分组： $$\begin{aligned}
\widetilde{\mathcal L}^{(t)}
&=\sum_i\left[g_iw_{q(x_i)}+\frac12h_iw_{q(x_i)}^2\right]
 +\gamma T+\frac12\lambda\sum_{j=1}^Tw_j^2\\
&=\sum_{j=1}^T\left[G_jw_j+\frac12(H_j+\lambda)w_j^2\right]+\gamma T,\end{aligned}$$ 其中 $G_j=\sum_{i\in I_j}g_i$、$H_j=\sum_{i\in I_j}h_i$。对每个 $w_j$ 求导并令零： $$G_j+(H_j+\lambda)w_j=0
\quad\Longrightarrow\quad
\boxed{w_j^*=-\frac{G_j}{H_j+\lambda}}.$$ 代回目标，固定树结构的最优分数为 $$\widetilde{\mathcal L}^{(t)}(q)
=-\frac12\sum_{j=1}^T\frac{G_j^2}{H_j+\lambda}+\gamma T.$$ 忽略 $L_1$ 时，一个候选分裂的增益为 $$\mathrm{Gain}=\frac12\left[
\frac{G_L^2}{H_L+\lambda}+\frac{G_R^2}{H_R+\lambda}-\frac{(G_L+G_R)^2}{H_L+H_R+\lambda}
\right]-\gamma.$$

**实践特征：**二阶统计、显式正则、缺失值默认方向、稀疏感知、直方图近似、CPU/GPU 与分布式训练。XGBoost 官方稳定文档目前提供 `hist` 树方法、类别特征、单调约束、交互约束和 DART booster 等能力[@xgbdocs]。

## LightGBM

LightGBM 的主轴是高效率直方图树学习。其论文提出 GOSS（基于梯度的单边采样）与 EFB（互斥特征捆绑），以降低大样本、高维稀疏数据的计算量[@ke2017]。工程实现常见特点：

-   **Leaf-wise / best-first 生长：**每次分裂带来最大损失下降的叶子；同叶数下拟合能力强，但小数据更易过拟合，应限制 `num_leaves`、`max_depth` 与 `min_data_in_leaf`。

-   **直方图：**连续值离散到有限 bins，减少内存与分裂搜索成本。

-   **原生类别分裂：**按梯度/Hessian 统计排序类别后寻找划分，避免高基数 one-hot 的深树问题[@lgbdocs]。

-   **并行能力：**支持数据、特征与投票并行，并有 GPU 路径。

## CatBoost

CatBoost 面向类别特征与预测偏移问题。直接用全量训练标签做 target encoding 会把目标信息泄漏进特征；CatBoost 对随机排列中的第 $i$ 个样本，只用它之前的样本构造平滑目标统计，例如 $$\mathrm{CTR}_i(c)=\frac{\sum_{j:\sigma(j)<\sigma(i)}\mathbb I(x_j=c)y_j+aP}
{\sum_{j:\sigma(j)<\sigma(i)}\mathbb I(x_j=c)+a}.$$ 它结合有序目标统计与 ordered boosting 来减弱这种偏差[@prokhorenkova2018]。默认树结构多为对称（oblivious）树：同一层使用相同分裂，推理快且模型结构规整。

**适合：**类别列多、高基数、希望减少手工编码的任务。官方明确建议不要在预处理阶段盲目 one-hot，而是将类别列交给 CatBoost 处理[@catdocs]。时间序列仍必须按时间切分，并正确传递时序含义；算法不会替你消除未来信息。

## sklearn HistGradientBoosting

`HistGradientBoostingClassifier/Regressor` 是依赖轻、API 一致的直方图基线。当前稳定接口支持缺失值、类别特征、单调约束、交互约束与早停；官方说明在样本量约一万以上时通常比精确分裂的旧 `GradientBoosting*` 更快[@sklearndocs]。它适合教学、原型和不希望引入额外库的生产管线。

# 专项扩展（Specialized Extensions）

## LogitBoost 与 GentleBoost

从统计视角改造分类 Boosting；GentleBoost 往往比原始 AdaBoost 的权重更新更温和。

## DART

训练新树时随机丢弃已有树并做归一化，以缓解早期树占主导和后期树过度专门化；可用于回归、分类和排序，但训练与预测一致性、早停解释和参数敏感性更复杂[@rashmi2015]。

## LambdaMART

MART/GBDT 与 LambdaRank 的结合，用与排序指标变化相关的 "lambda 梯度" 训练树，是搜索、推荐重排的经典方案[@burges2010]。验证必须按 query 分组，指标常用 NDCG@k、MAP、MRR。

## NGBoost

对条件分布的多个参数做自然梯度提升，输出完整预测分布而非单点，适合需要不确定性估计的回归[@duan2020]。需检查分布假设与概率校准。

## 分位数提升（Quantile Boosting）

分别学习多个条件分位数，构造非参数预测区间；需防止分位数交叉，并评估 coverage 与 interval width。

# 如何选型（Model Selection Guide）

| 情形 | 首选起点 | 理由与提醒 |
|:---|:---|:---|
| 中小型纯数值表格 | XGBoost 或 HistGBDT | 稳健、早停和约束完善；与线性模型、随机森林共同构成基线组。 |
| 样本多、特征多、迭代速度关键 | LightGBM | 直方图与 leaf-wise 通常高效；严控叶数和叶子最小样本。 |
| 类别列多或高基数 | CatBoost | 原生有序类别统计，减少繁琐编码与目标泄漏风险。 |
| 稀疏 one-hot / 文本统计特征 | XGBoost 或 LightGBM | 均有稀疏优化；高维线性模型仍应作为强基线。 |
| 学习排序 | LambdaMART | 按 query 分组切分；选择与线上目标一致的 ranking objective 与指标。 |
| 需要概率分布或区间 | NGBoost、Quantile GBDT | 评价 NLL、CRPS、coverage 和校准，而不只看 RMSE。 |
| 严格单调业务规则 | 支持单调约束的 GBDT | 先确认特征语义与变换方向；约束会牺牲部分拟合自由度。 |
| 噪声标签很多 | 稳健损失的 GBDT/CatBoost + 数据治理 | 原始 AdaBoost 可能持续放大噪声样本；重点检查标签质量。 |

::: {.key-point}
**要点：**没有一个库在所有数据集上都最优。合理做法是固定同一数据划分、指标和计算预算，比较 2--3 个有代表性的候选，而不是对一个库无限调参。
:::

# 可靠的算法实践（Reliable Algorithm Practice）

## 先把验证设计（Validation Design）正确

1.  **随机独立同分布：**分层 K 折；类别不平衡时保持类比例。

2.  **时间数据：**滚动或 expanding-window 验证；任何特征只允许使用预测时刻可见的信息。

3.  **同一主体多行：**按用户、设备、病人、门店等 group 切分，避免同一实体跨训练/验证。

4.  **排序：**整组 query 切分，不能把同一 query 的文档拆散。

5.  **预处理：**编码、填补、标准化、目标统计均在每个训练折内拟合。树通常不需要数值标准化。

测试集只用于最终一次无偏评估；早停使用独立验证集或每折内部验证。若反复看测试集选模型，它就已经变成验证集。

## 评价指标（Evaluation Metrics）应匹配决策

  任务         常用指标                                         注意事项
  ------------ ------------------------------------------------ ------------------------------------------------
  回归         MAE、RMSE、RMSLE、Poisson/Tweedie deviance       RMSE 更惩罚大误差；金额/计数需考虑分布和变换。
  不平衡分类   PR-AUC、ROC-AUC、LogLoss、F1、Recall@Precision   AUC 不等于阈值后的业务价值；必须单独选阈值。
  概率预测     LogLoss、Brier、ECE、校准曲线                    排序好不代表概率准；必要时做折外校准。
  排序         NDCG@k、MAP、MRR                                 按 query 聚合，报告线上关注的截断位置。
  预测区间     coverage、平均区间宽度、CRPS/NLL                 同时检查总体及关键分群覆盖率。

## 推荐的超参数调优（Hyperparameter Tuning）顺序

1.  固定数据划分、主指标、随机种子和计算预算；建立简单基线。

2.  先定目标函数与评价指标，再定树复杂度：`max_depth`/`num_leaves`、`min_child_*`。

3.  在较小学习率下用大上限树数 + 早停共同确定有效迭代数。

4.  再调行采样、列采样和 $L_1/L_2$ 正则；检查训练--验证差距。

5.  最后处理类别、类别权重、阈值、概率校准与业务约束。

6.  用重复交叉验证或多个种子确认收益大于随机波动，再在全训练集重训。

  概念         XGBoost                  LightGBM                              CatBoost
  ------------ ------------------------ ------------------------------------- ----------------------------------
  迭代数       `n_estimators`           `n_estimators`                        `iterations`
  学习率       `learning_rate/eta`      `learning_rate`                       `learning_rate`
  树复杂度     `max_depth/max_leaves`   `num_leaves,max_depth`                `depth`
  叶子约束     `min_child_weight`       `min_child_samples`                   `min_data_in_leaf`
  行采样       `subsample`              `subsample/bagging_fraction`          `subsample`
  列采样       `colsample_bytree`       `colsample_bytree/feature_fraction`   `rsm`
  $L_2$ 正则   `reg_lambda`             `reg_lambda`                          `l2_leaf_reg`
  分裂门槛     `gamma`                  `min_split_gain`                      `random_strength`（机制不同）
  不平衡权重   `scale_pos_weight`       `scale_pos_weight`                    `scale_pos_weight/class_weights`

  : 跨库参数概念对照（名称近似，不保证语义完全等价）

## 一个可复用的训练模板

下面以 XGBoost 二分类为例。关键不是默认参数，而是显式验证集、早停、概率指标与可复现性。

``` {.python language="Python"}
from xgboost import XGBClassifier
from sklearn.metrics import average_precision_score, log_loss

model = XGBClassifier(
    objective="binary:logistic",
    eval_metric="logloss",
    tree_method="hist",
    n_estimators=5000,       # large cap; let early stopping decide
    learning_rate=0.03,
    max_depth=6,
    min_child_weight=10,
    subsample=0.8,
    colsample_bytree=0.8,
    reg_lambda=5.0,
    reg_alpha=0.0,
    random_state=42,
)

model.set_params(early_stopping_rounds=100)
model.fit(X_train, y_train, eval_set=[(X_valid, y_valid)], verbose=False)
p = model.predict_proba(X_valid)[:, 1]
print("PR-AUC:", average_precision_score(y_valid, p))
print("LogLoss:", log_loss(y_valid, p))
print("best iteration:", model.best_iteration)
```

类别特征较多时，可将列名直接交给 CatBoost：

``` {.python language="Python"}
from catboost import CatBoostClassifier

cat_cols = ["city", "channel", "device"]
model = CatBoostClassifier(
    loss_function="Logloss", eval_metric="PRAUC",
    iterations=5000, learning_rate=0.03, depth=7,
    l2_leaf_reg=5, random_seed=42, verbose=False,
)
model.fit(
    X_train, y_train, cat_features=cat_cols,
    eval_set=(X_valid, y_valid), early_stopping_rounds=100,
)
```

## 自动调参（Automated Tuning）的边界

优先使用随机搜索、贝叶斯优化或 Hyperband/Successive Halving，而不是高维网格穷举。搜索空间应表达机制知识，例如同时约束叶数和深度、学习率与树数联动。每个 trial 必须复用同一折划分；最终性能用嵌套交叉验证或保留测试集确认。调参无法修复数据泄漏、错误标签或不匹配的指标。

# 解释、校准与部署（Interpretation, Calibration, and Deployment）

## 可解释性（Interpretability）

-   **Gain importance** 快速但会偏向可分裂点多的特征，不应直接解释为因果影响。

-   **Permutation importance** 衡量打乱特征后的性能下降；相关特征会互相替代，应分组解释。

-   **SHAP/TreeSHAP** 可做全局与单样本归因，但仍解释模型而非现实因果；背景分布、相关性假设和数据漂移会改变结论。

-   **PDP/ALE** 展示响应形状；强相关特征下 ALE 往往比 PDP 更可信。

## 概率校准（Probability Calibration）与阈值（Threshold）

Boosting 输出的分数不一定是校准概率。应在独立校准集或折外预测上使用 Platt scaling、isotonic 或 temperature scaling，并用可靠性图、Brier/LogLoss 检查。分类阈值应根据误报/漏报成本、容量或约束选择，不必固定为 0.5。

## 上线检查清单（Deployment Checklist）

-   固化特征定义、类别字典、缺失语义、模型版本、库版本和随机种子。

-   验证离线与在线特征一致性；做批量、单条、缺失值和未知类别测试。

-   记录模型大小、P50/P95/P99 延迟、吞吐、峰值内存与回滚方案。

-   监控输入漂移、输出分布、校准、分群指标和真实业务结果；考虑标签延迟。

-   对高风险场景检查公平性、稳定性、单调约束和人工复核边界。

# 常见误区（Common Pitfalls）

1.  **先全量 target encoding 再交叉验证：**直接泄漏标签。编码必须折内完成，或使用 CatBoost 的有序统计。

2.  **时间数据随机切分：**把未来模式泄漏到过去，离线分数虚高。

3.  **只调树深：**学习率、树数、叶子最小样本、采样与正则共同决定容量。

4.  **把缺失值当普通零：**零可能是有效值；保留 NaN 或显式缺失标记并验证语义。

5.  **只看训练集 feature importance：**高重要性不代表因果，也不代表线上稳定。

6.  **类别不平衡就盲目上采样：**先确定指标、阈值与代价；采样后概率往往还需校准。

7.  **在测试集上早停或选阈值：**测试集失去最终审计作用。

8.  **认为树模型一定无需特征工程：**聚合窗口、业务比率、可用时点和高质量标签通常比微调参数更重要。

# 建议学习路线（Suggested Learning Path）

1.  **理解两种更新：**手算 3 轮 decision stump AdaBoost；再手算平方损失 GBDT 的伪残差。

2.  **从零实现小型 GBDT：**先固定 CART，用 NumPy 完成负梯度、拟合和 shrinkage。

3.  **建立基准实验：**同一数据上比较线性模型、随机森林、HistGBDT、XGBoost、LightGBM、CatBoost。

4.  **做消融：**逐一改变学习率、树深、叶子样本、行列采样，画训练/验证曲线。

5.  **攻克真实问题：**选择含时间、分组或高基数类别的数据，重点练习无泄漏验证。

6.  **进入专项：**排序学习选 LambdaMART；不确定性选 NGBoost/Quantile；高风险任务学习约束与校准。

::: {.key-point}
**要点：**推荐最小实验：选一个公开二分类表格数据集，固定 5 折划分，比较三个现代库在相同 CPU 时间预算下的 PR-AUC、LogLoss、训练时间和模型大小；再写一页误差分析，而不是只报最高分。
:::

# 结论（Conclusion）

Boosting 的主线可以压缩为三层：**AdaBoost 展示"关注错误样本"**；**Gradient Boosting 把它统一为函数空间的损失优化**；**XGBoost、LightGBM、CatBoost 把 GBDT 做成各有侧重的高效系统**。实际效果最依赖的通常不是某个"神奇参数"，而是无泄漏验证、匹配业务的损失与指标、合适的容量控制、早停以及上线后的漂移和校准监控。


# 参考文献 {-}

<div id="refs"></div>
