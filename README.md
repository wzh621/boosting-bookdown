# Boosting：从原理到手写实现

这是一套面向学习者的 Boosting 中文讲义，包含完整公式推导、算法思想、树弱学习器（tree-based weak learner）的基础实现，以及相互对应的 R 和 Python Notebook。

## 在线阅读

- [打开 Boosting Bookdown 在线讲义](https://wzh621.github.io/boosting-bookdown/)
- [GitHub 仓库](https://github.com/wzh621/boosting-bookdown)
- [Gitee 镜像仓库](https://gitee.com/wangzh1109/boosting-bookdown)

## 内容入口

- Bookdown 源文件：[`output/bookdown/`](output/bookdown/)
- 已生成的静态网站：[`docs/index.html`](docs/index.html)
- PDF 讲义：[`output/latex/boosting_guide.pdf`](output/latex/boosting_guide.pdf)
- R Notebook：[`output/notebooks/boosting_from_scratch_R.ipynb`](output/notebooks/boosting_from_scratch_R.ipynb)
- Python Notebook：[`output/notebooks/boosting_from_scratch_python.ipynb`](output/notebooks/boosting_from_scratch_python.ipynb)

## 在 Positron 中修改和预览

在 Positron 中打开 `output/bookdown/boosting-bookdown.Rproj`，然后在 R Console 中运行：

```r
bookdown::serve_book()
```

修改完成后，可在项目根目录执行：

```bash
./scripts/build_site.sh
```

该命令会渲染 Bookdown，并把最终网页同步到 `docs/`。

## 自动更新机制

运行一次以下命令安装本仓库的 Git 提交钩子：

```bash
./scripts/install_git_hooks.sh
```

此后，只要提交中包含 Bookdown 源文件，钩子便会在提交前自动：

1. 重新渲染网站；
2. 同步 `output/bookdown/_book/` 到 `docs/`；
3. 将新的网页文件加入本次提交。

若渲染失败，提交会停止，避免把源文件和旧网页一起推送到远端。提交成功后，`post-commit` 钩子会自动将 `main` 分支同时推送到 Gitee 和 GitHub。GitHub Pages 从 `main/docs` 发布，因此网页会随提交自动更新。

也可以随时分别手动运行：

```bash
./scripts/push_to_gitee.sh
./scripts/push_to_github.sh
```

> Gitee 官方已将 Gitee Pages 标记为“功能已下线”，因此公开网页由 GitHub Pages 提供；Gitee 继续作为同步镜像仓库。
