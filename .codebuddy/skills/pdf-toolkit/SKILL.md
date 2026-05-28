---
name: pdf-toolkit
description: PDF 全栈处理：解析（提取文字/表格/图片）、生成（从 markdown/html/数据）、操作（合并/拆分/水印/压缩）。当用户说 "解析 PDF"/"提取 PDF 文字"/"PDF 转 X"/"生成 PDF"/"合并 PDF"/"PDF 加水印" 等时使用。覆盖：工具链选型、Python 主推、跨平台命令行 fallback。不要用于：扫描件 OCR（需要专门 OCR 工具如 tesseract/paddleocr）、签名/加密 PDF（需要专门库且场景复杂）。
---

# PDF Toolkit

## 触发场景

按"想做什么"分三类：

| 场景 | 关键词 | 主推工具 |
|---|---|---|
| 解析 | 提取文字 / 提取表格 / 提取图片 / PDF 转 markdown | pymupdf (fitz) / pdfplumber |
| 生成 | markdown 转 PDF / HTML 转 PDF / 数据生成 PDF | weasyprint / reportlab / pandoc |
| 操作 | 合并 / 拆分 / 旋转 / 加水印 / 压缩 | pypdf / pdftk / qpdf / ghostscript |

## 工具链选型

### Python 优先（个人项目首选）

| 工具 | 适合场景 | 不适合 |
|---|---|---|
| **pymupdf** (`fitz`) | 高速解析、提取文字/图片、渲染页面、修改 PDF | 复杂 layout 输出 |
| **pdfplumber** | 提取表格、按坐标提取、调试 PDF 结构 | 大文件慢 |
| **pypdf** | 合并/拆分/旋转/读元数据 | 文字提取质量一般 |
| **weasyprint** | HTML/CSS → PDF（高质量，CSS 兼容好） | 部署需要原生依赖 |
| **reportlab** | 程序化生成 PDF（精确布局） | 学习曲线陡 |
| **fpdf2** | 简单生成（轻量替代 reportlab） | 复杂版面有限 |

### 命令行 fallback（跨平台批处理 / CI）

| 工具 | 适合场景 |
|---|---|
| **pandoc** | markdown → PDF（配合 LaTeX） |
| **pdftk** / **pdftk-java** | 合并 / 拆分 / 加密 / 元数据（脚本化最爽） |
| **qpdf** | 修复 / 加密 / 线性化（pdftk 替代） |
| **ghostscript** (`gs`) | 压缩 / 转图片 / PDF/A 合规 |
| **mutool** (mupdf 自带) | pymupdf 的命令行版本 |

## 解析任务

### 提取所有文字

```python
import fitz  # pymupdf

doc = fitz.open("input.pdf")
text = "\n".join(page.get_text() for page in doc)
doc.close()
```

### 提取保留 layout 的文字

```python
import fitz
doc = fitz.open("input.pdf")
for page in doc:
    # "blocks" 模式按段落输出
    for block in page.get_text("blocks"):
        x0, y0, x1, y1, text, block_no, block_type = block
        print(f"[{block_no}] {text}")
```

### 提取表格

```python
import pdfplumber

with pdfplumber.open("input.pdf") as pdf:
    for page in pdf.pages:
        tables = page.extract_tables()
        for table in tables:
            for row in table:
                print(row)  # row 是 list[str | None]
```

复杂表格用 `extract_tables(table_settings=...)` 调参，看 [pdfplumber 文档](https://github.com/jsvine/pdfplumber#extracting-tables)。

### 提取图片

```python
import fitz
doc = fitz.open("input.pdf")
for page_idx, page in enumerate(doc):
    for img_idx, img in enumerate(page.get_images()):
        xref = img[0]
        pix = fitz.Pixmap(doc, xref)
        if pix.n - pix.alpha < 4:  # GRAY or RGB
            pix.save(f"page{page_idx}_img{img_idx}.png")
        else:  # CMYK
            pix2 = fitz.Pixmap(fitz.csRGB, pix)
            pix2.save(f"page{page_idx}_img{img_idx}.png")
```

### PDF 转 markdown

推荐 `pymupdf4llm`（pymupdf 官方扩展，专门给 LLM 喂数据）：

```python
import pymupdf4llm
md = pymupdf4llm.to_markdown("input.pdf")
with open("output.md", "w", encoding="utf-8") as f:
    f.write(md)
```

### 渲染页面为图片

```python
import fitz
doc = fitz.open("input.pdf")
for i, page in enumerate(doc):
    pix = page.get_pixmap(dpi=200)  # 200 DPI 适合预览
    pix.save(f"page_{i}.png")
```

## 生成任务

### Markdown → PDF（推荐 pandoc）

```bash
# 基本
pandoc input.md -o output.pdf

# 带样式（需要 LaTeX，推荐 xelatex 支持中文）
pandoc input.md -o output.pdf --pdf-engine=xelatex \
  -V mainfont="Microsoft YaHei" -V geometry=margin=2cm

# 带 TOC + 编号
pandoc input.md -o output.pdf --toc --number-sections
```

### Markdown → PDF（纯 Python，无 LaTeX）

```python
# 用 markdown -> HTML -> weasyprint
import markdown
from weasyprint import HTML, CSS

with open("input.md", encoding="utf-8") as f:
    md_text = f.read()

html_text = markdown.markdown(md_text, extensions=["tables", "fenced_code"])
full_html = f"""
<!DOCTYPE html>
<html><head><meta charset="utf-8">
<style>
  body {{ font-family: 'Microsoft YaHei', sans-serif; max-width: 800px; margin: 2cm auto; }}
  pre {{ background: #f5f5f5; padding: 1em; border-radius: 4px; }}
  table {{ border-collapse: collapse; }}
  th, td {{ border: 1px solid #ccc; padding: 0.5em; }}
</style>
</head><body>{html_text}</body></html>
"""
HTML(string=full_html).write_pdf("output.pdf")
```

### 程序化生成（reportlab，适合发票 / 报表 / 证书）

```python
from reportlab.pdfgen import canvas
from reportlab.lib.pagesizes import A4
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont

# 注册中文字体（必须，否则中文乱码）
pdfmetrics.registerFont(TTFont("YaHei", "C:/Windows/Fonts/msyh.ttc"))

c = canvas.Canvas("output.pdf", pagesize=A4)
c.setFont("YaHei", 14)
c.drawString(100, 800, "标题")
c.setFont("YaHei", 11)
c.drawString(100, 770, "正文内容...")
c.showPage()  # 翻页
c.save()
```

### HTML/CSS → PDF（最像浏览器渲染，适合复杂排版）

```python
from weasyprint import HTML
HTML("https://example.com").write_pdf("output.pdf")
# 或
HTML(filename="page.html").write_pdf("output.pdf")
```

CSS `@page` 控制页面：

```css
@page {
  size: A4;
  margin: 2cm;
  @bottom-center { content: counter(page); }
}
```

## 操作任务

### 合并多个 PDF

```python
from pypdf import PdfWriter

writer = PdfWriter()
for pdf in ["a.pdf", "b.pdf", "c.pdf"]:
    writer.append(pdf)
writer.write("merged.pdf")
writer.close()
```

命令行 fallback：

```bash
pdftk a.pdf b.pdf c.pdf cat output merged.pdf
# 或 qpdf
qpdf --empty --pages a.pdf b.pdf c.pdf -- merged.pdf
```

### 拆分 PDF（按页 / 按范围）

```python
from pypdf import PdfReader, PdfWriter

reader = PdfReader("input.pdf")
# 拆每页一个文件
for i, page in enumerate(reader.pages):
    writer = PdfWriter()
    writer.add_page(page)
    writer.write(f"page_{i+1}.pdf")
```

```bash
# 拆 1-3 页
pdftk input.pdf cat 1-3 output part1.pdf
# 单独提一页
qpdf input.pdf --pages . 5 -- page5.pdf
```

### 旋转

```python
from pypdf import PdfReader, PdfWriter
reader = PdfReader("input.pdf")
writer = PdfWriter()
for page in reader.pages:
    page.rotate(90)
    writer.add_page(page)
writer.write("rotated.pdf")
```

### 加水印

```python
from pypdf import PdfReader, PdfWriter
base = PdfReader("input.pdf")
watermark = PdfReader("watermark.pdf").pages[0]
writer = PdfWriter()
for page in base.pages:
    page.merge_page(watermark)
    writer.add_page(page)
writer.write("watermarked.pdf")
```

水印 PDF 自己用 reportlab 一次生成（透明 / 斜体 / 半透明文字）。

### 压缩

```bash
# ghostscript（最常用，质量等级可调）
gs -sDEVICE=pdfwrite -dCompatibilityLevel=1.4 \
   -dPDFSETTINGS=/ebook \  # /screen /ebook /printer /prepress 由小到大
   -dNOPAUSE -dQUIET -dBATCH \
   -sOutputFile=output.pdf input.pdf
```

### 提取 / 修改元数据

```python
from pypdf import PdfReader, PdfWriter
reader = PdfReader("input.pdf")
print(reader.metadata)

writer = PdfWriter(clone_from=reader)
writer.add_metadata({
    "/Title": "新标题",
    "/Author": "你",
})
writer.write("output.pdf")
```

## 常见踩坑

### 1. 中文乱码 / 字体问题

- **reportlab 生成**：必须 `registerFont` 注册 TTF
- **weasyprint 生成**：CSS `font-family` 指定系统字体名（`'Microsoft YaHei'` / `'PingFang SC'`），或用 `@font-face` 加载 TTF
- **pandoc 生成**：`--pdf-engine=xelatex` + `-V mainfont=...`
- **解析时乱码**：先确认 PDF 是不是扫描件（图片型），是的话需要 OCR

### 2. 扫描件没文字

```python
# 判断是否是图片型 PDF
import fitz
doc = fitz.open("input.pdf")
text = doc[0].get_text().strip()
if not text:
    print("可能是扫描件，需要 OCR")
```

OCR 不在本 skill 范围，需要的话推荐 `paddleocr` / `tesseract` / `easyocr`。

### 3. 大文件 OOM

- pymupdf 一般足够（流式）
- pdfplumber 大文件易爆，分页处理：
  ```python
  for page_num in range(num_pages):
      with pdfplumber.open("big.pdf") as pdf:
          page = pdf.pages[page_num]
          # 处理
  ```

### 4. 生成的 PDF 文件大小过大

- weasyprint：图片用合适分辨率，避免嵌入过大原图
- reportlab：图片用 `Image(path, width=..., height=...)` 限尺寸
- 最后用 ghostscript 压缩一遍

### 5. 表格提取不准

- pdfplumber 默认 `vertical_strategy="lines"`，无线表格要改 `"text"`：
  ```python
  page.extract_tables({"vertical_strategy": "text", "horizontal_strategy": "text"})
  ```
- 还不行就看 `page.debug_tablefinder()` 调试

## 选型决策树

```
要解析 PDF？
├─ 只要文字 → pymupdf
├─ 要表格 → pdfplumber
├─ 要图片 → pymupdf
├─ 喂给 LLM → pymupdf4llm
└─ 是扫描件 → 不在 skill 范围（OCR 工具链）

要生成 PDF？
├─ 来源是 markdown
│   ├─ 接受 LaTeX 依赖 → pandoc
│   └─ 纯 Python → markdown→html→weasyprint
├─ 来源是 HTML/CSS → weasyprint
├─ 程序化布局（发票/证书）→ reportlab
└─ 简单文字流（轻量）→ fpdf2

要操作 PDF？
├─ 合并/拆分/旋转 → pypdf 或 pdftk
├─ 加水印 → pypdf
├─ 压缩 → ghostscript
└─ 加密/修复 → qpdf
```

## 安装速查

```bash
# Python 工具链
pip install pymupdf pdfplumber pypdf weasyprint reportlab markdown pymupdf4llm

# 命令行（Windows，scoop / choco）
scoop install pandoc poppler ghostscript pdftk
choco install pandoc ghostscript

# 命令行（macOS, brew）
brew install pandoc poppler ghostscript pdftk-java qpdf

# 命令行（Linux）
apt install pandoc poppler-utils ghostscript pdftk qpdf
```

## 反 pattern

- 用 `subprocess` 调命令行只为了做 pymupdf 能做的事
- 用 weasyprint 做精确布局（用 reportlab）
- 用 reportlab 做内容多变的报告（用 weasyprint + HTML 模板）
- 不处理字体直接生成中文（必乱码）
- 大量小操作每次 `open/close` PDF（一次打开循环处理）
- 不验证输入 PDF 是否损坏 / 加密就操作
