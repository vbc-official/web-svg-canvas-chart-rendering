# Interactive Data Visualization with SVG and Canvas (Trực quan hóa Dữ liệu Tương tác với SVG và HTML5 Canvas)

> **Category / Danh mục:** Frontend & Web Engineering | **Repository:** `vbc-official/web-svg-canvas-chart-rendering` | **License:** MIT

- **EN:** Architects crisp, responsive, accessible data visualizations by choosing appropriately between SVG and HTML5 Canvas, handling HiDPI scaling, hover hit-testing, and color-blind safe palettes.
- **VI:** **Trực quan hóa Dữ liệu Tương tác với SVG và HTML5 Canvas** - Thiết kế biểu đồ dữ liệu sắc nét, responsive và dễ tiếp cận bằng cách chọn đúng giữa SVG và HTML5 Canvas, xử lý HiDPI scaling, hit-testing và bảng màu thân thiện người mù màu.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Interactive Data Visualization with SVG and Canvas** (**Trực quan hóa Dữ liệu Tương tác với SVG và HTML5 Canvas**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Building custom line, bar, scatter, heatmap, or real-time streaming charts without bloated chart wrappers.
- Fixing SVG DOM lag when plotting > 2,000-5,000 data points, transitions, or dense scatter plots.
- Making charts responsive to container resizing (`ResizeObserver`) and legible on Retina/HiDPI screens.
- Adding accessible keyboard tooltips, tabular data fallbacks, and color-blind safe encodings.

**Sample Prompts (EN / VI):**
- *"Use `web-svg-canvas-chart-rendering` to execute Interactive Data Visualization with SVG and Canvas for my current project."*
- *"Áp dụng skill `web-svg-canvas-chart-rendering` (Trực quan hóa Dữ liệu Tương tác với SVG và HTML5 Canvas) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Interactive Data Visualization with SVG and Canvas."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Use SVG for low-to-medium element counts (< 1,500 marks) where crisp DOM events, CSS styling, and ARIA nodes shine; switch to Canvas (or hybrid SVG axes + Canvas plot layer) for high-density marks.
- Always scale HTML5 Canvas backing stores by `window.devicePixelRatio` while keeping CSS dimensions in logical pixels.
- Decouple data scales (`d3-scale` or pure math) from rendering so tooltips, axes, and zoom share exact coordinate transforms.
- Never rely on color alone to encode meaning; pair color with shape, pattern, direct labels, or accessible tooltips.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Chart Type & Data Volume** | Visualization type (time series, scatter, heatmap, bar) and typical/peak point counts. |
| **Interactivity Needs** | Crosshair tooltips, brush/zoom, click-to-filter, or real-time streaming cadence. |
| **Design & Accessibility Specs** | Brand palette, dark/light mode tokens, number/date formatting, and screen-reader requirements. |
| **Tech Stack** | Vanilla SVG/Canvas, D3 primitives (`d3-scale`, `d3-shape`), Visx, Chart.js, or ECharts. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Chart Type & Data Volume": "<Visualization type (time series, scatter, heatma>",
  "Interactivity Needs": "<Crosshair tooltips, brush/zoom, click-to-filter,>",
  "Design & Accessibility Specs": "<Brand palette, dark/light mode tokens, number/da>",
  "Tech Stack": "<Vanilla SVG/Canvas, D3 primitives (`d3-scale`, `>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Select Rendering Surface (SVG vs. Canvas Hybrid)
  - Evaluate peak mark count and animation frequency: choose SVG for <= 1,500 marks, or hybrid (Canvas data layer + SVG axes/crosshair overlay) for larger datasets.
  - Apply LTTB (Largest-Triangle-Three-Buckets) downsampling when plotting dense time series beyond pixel width.

### Step 2: Implement Responsive Container and HiDPI Scaling
  - Observe container dimensions via `ResizeObserver` and debounce/rAF layout recalculations.
  - For Canvas, set `canvas.width = width * dpr`, `canvas.height = height * dpr`, and `ctx.setTransform(dpr, 0, 0, dpr, 0, 0)`.

### Step 3: Build Deterministic Scales, Axes, and Hit-Testing
  - Compute explicit margins (`top`, `right`, `bottom`, `left`) and clamp domain padding so data points never clip at edges.
  - Implement fast pointer hit-testing via bisector (`d3.bisector`) on sorted X values or spatial quadtree/Delaunay for 2D scatter.

### Step 4: Add Accessibility and Empty/Edge States
  - Provide `role='img'` with a descriptive `aria-label` summary, keyboard-navigable data points or a toggleable accessible `<table>` view.
  - Handle zero-data, single-point, negative-value, and all-null series gracefully without `NaN` path attributes.

### Step 5: Profile Redraws and Memory Cleanup
  - Verify `ResizeObserver` and `requestAnimationFrame` loops disconnect/cancel cleanly on component unmount.
  - Confirm hover crosshair movement updates only the lightweight overlay layer rather than redrawing 50,000 Canvas points.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- HiDPI Canvas Formula: `canvas.width = Math.round(cssW * dpr); canvas.height = Math.round(cssH * dpr); ctx.setTransform(dpr, 0, 0, dpr, 0, 0);`
- SVG Mark Threshold: switch data layer from SVG to Canvas or downsample when rendered DOM marks exceed 1,500.
- NaN Path Guard: filter or break line segments (`defined(d => Number.isFinite(d.y))`) before generating SVG `d` strings.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Drawing on Canvas using CSS pixel width/height without `devicePixelRatio` scaling, resulting in blurry text and lines on Retina displays.
- [!] Mutating D3 DOM nodes directly inside React without separating ownership, causing React reconciliation conflicts.
- [!] Rendering overlapping X-axis tick labels on narrow mobile widths instead of adapting tick count to container width.

### Verification Checklist
- [ ] Responsive SVG or Canvas+SVG hybrid chart component.
- [ ] HiDPI-aware Canvas setup and `ResizeObserver` cleanup.
- [ ] Fast bisector/quadtree tooltip hit-testing and edge-case (`NaN`, empty, single-point) guards.
- [ ] Color-blind safe palette and keyboard/screen-reader accessible summary.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/web-svg-canvas-chart-rendering.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\web-svg-canvas-chart-rendering` (Windows) or `~/.gemini/config/plugins/web-svg-canvas-chart-rendering` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/web-svg-canvas-chart-rendering/` into `.agents/skills/web-svg-canvas-chart-rendering` or `.claude/skills/web-svg-canvas-chart-rendering`.

### Repository Layout / Cấu trúc tệp
```text
web-svg-canvas-chart-rendering/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/web-svg-canvas-chart-rendering/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
