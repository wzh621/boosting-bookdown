# Boosting Bookdown 讲义

这是 `boosting_guide.pdf` 的 Bookdown 版本，采用官方 `bs4_book` 输出格式和定制中文主题。

专业名词首次出现时采用“中文（English original term，常用缩写）”格式；书末的“中英术语表”集中收录 100 余个 Boosting、树模型、验证、解释与部署术语。

## 在 Positron 中预览

1. 用 Positron 打开本目录。
2. 在 R Console 中运行：

```r
bookdown::serve_book()
```

## 完整渲染

```r
bookdown::render_book("index.Rmd", "bookdown::bs4_book")
```

生成的网站位于 `_book/index.html`。PDF 输出可运行：

```r
bookdown::render_book("index.Rmd", "bookdown::pdf_book")
```
