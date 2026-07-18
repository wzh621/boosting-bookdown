---
title: "Boosting：从原理到实践"
subtitle: "从 AdaBoost、GBDT 到现代梯度提升树"
author: "系统学习讲义"
date: "2026-07-17"
site: bookdown::bookdown_site
documentclass: book
bibliography: references.bib
link-citations: true
description: "一本强调公式推导、基础树实现与代码逐行对应的 Boosting 中文讲义。"
---

# 前言 {-}

<div class="book-hero">
  <div class="hero-eyebrow">MACHINE LEARNING · FROM FIRST PRINCIPLES</div>
  <div class="hero-title">Boosting：从原理到实践</div>
  <p>用“加法模型（additive model）+ 损失优化（loss optimization）”统一理解 AdaBoost、GBDT 与现代梯度提升树，并把每个核心公式落实到可以亲手追踪的基础代码。</p>
  <div class="hero-tags">公式逐步推导　·　弱学习树从零实现　·　Python + R　·　模拟实验</div>
</div>

Boosting（提升法）最容易被误学成一组软件参数：学习率（learning rate）、树深（tree depth）、叶子数（number of leaves）、采样率（sampling rate），以及 XGBoost、LightGBM、CatBoost 之间的选型表。本讲义换一条路线——先回答“为什么”，再回答“怎样写”。

你将从弱学习（weak learning）问题出发，理解 AdaBoost（Adaptive Boosting，自适应提升）为什么会得到指数损失（exponential loss）和乘法权重（multiplicative weights）；随后把它推广为函数空间梯度下降（gradient descent in function space），亲手实现以 CART（Classification and Regression Tree，分类与回归树）为弱学习器（weak learner）的 GBDT（Gradient Boosting Decision Tree，梯度提升决策树）；最后再理解现代库究竟在数学目标、树生长和工程系统上增加了什么。

::: {.key-point}
**术语标注规则：**专业名词首次出现时采用“中文（English original term，常用缩写）”；后文使用中文或公认缩写。书末“中英术语表”可集中检索全部术语。
:::

## 建议阅读方式 {-}

1. 先阅读“统一数学视角”和“AdaBoost”，手算一轮样本权重更新。
2. 同步打开 Python 与 R Notebook，对照讲义中的公式—代码映射运行每个小单元。
3. 修改模拟数据中的噪声、异常值和树深，观察训练误差、测试误差与决策边界如何变化。
4. 最后阅读现代算法与实践章节，把底层原理映射到成熟库的参数。

::: {.reading-note}
**配套材料：**本书是理论主线；`output/notebooks/` 中的 Python 与 R Notebook 是可执行实验册。两者使用相同符号和核心算法，适合并排学习。
:::
