---
name: web-svg-canvas-chart-rendering
description: >-
  Use when: Building custom line, bar, scatter, heatmap, or real-time streaming charts without bloated chart wrappers. Architects crisp, responsive, accessible data visualizations by choosing appropriately between SVG and HTML5 Canvas, handling HiDPI scaling, hover hit-testing, and color-blind safe palettes. Produces: Responsive SVG or Canvas+SVG hybrid chart component. | Kích hoạt khi cần: Trực quan hóa Dữ liệu Tương tác với SVG và HTML5 Canvas - Thiết kế biểu đồ dữ liệu sắc nét, responsive và dễ tiếp cận bằng cách chọn đúng giữa SVG và HTML5 Canvas, xử lý HiDPI scaling, hit-testing và bảng màu thân thiện người mù màu..
---

# Interactive Data Visualization with SVG and Canvas (Trực quan hóa Dữ liệu Tương tác với SVG và HTML5 Canvas)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Frontend & Web Engineering | **Repository:** `vbc-official/web-svg-canvas-chart-rendering`
> **VI Summary:** Thiết kế biểu đồ dữ liệu sắc nét, responsive và dễ tiếp cận bằng cách chọn đúng giữa SVG và HTML5 Canvas, xử lý HiDPI scaling, hit-testing và bảng màu thân thiện người mù màu.

## 1. When to Use / Khi nào kích hoạt
- Building custom line, bar, scatter, heatmap, or real-time streaming charts without bloated chart wrappers.
- Fixing SVG DOM lag when plotting > 2,000-5,000 data points, transitions, or dense scatter plots.
- Making charts responsive to container resizing (`ResizeObserver`) and legible on Retina/HiDPI screens.
- Adding accessible keyboard tooltips, tabular data fallbacks, and color-blind safe encodings.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Use SVG for low-to-medium element counts (< 1,500 marks) where crisp DOM events, CSS styling, and ARIA nodes shine; switch to Canvas (or hybrid SVG axes + Canvas plot layer) for high-density marks.
- Always scale HTML5 Canvas backing stores by `window.devicePixelRatio` while keeping CSS dimensions in logical pixels.
- Decouple data scales (`d3-scale` or pure math) from rendering so tooltips, axes, and zoom share exact coordinate transforms.
- Never rely on color alone to encode meaning; pair color with shape, pattern, direct labels, or accessible tooltips.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Chart Type & Data Volume** | Visualization type (time series, scatter, heatmap, bar) and typical/peak point counts. |
| **Interactivity Needs** | Crosshair tooltips, brush/zoom, click-to-filter, or real-time streaming cadence. |
| **Design & Accessibility Specs** | Brand palette, dark/light mode tokens, number/date formatting, and screen-reader requirements. |
| **Tech Stack** | Vanilla SVG/Canvas, D3 primitives (`d3-scale`, `d3-shape`), Visx, Chart.js, or ECharts. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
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

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- HiDPI Canvas Formula: `canvas.width = Math.round(cssW * dpr); canvas.height = Math.round(cssH * dpr); ctx.setTransform(dpr, 0, 0, dpr, 0, 0);`
- SVG Mark Threshold: switch data layer from SVG to Canvas or downsample when rendered DOM marks exceed 1,500.
- NaN Path Guard: filter or break line segments (`defined(d => Number.isFinite(d.y))`) before generating SVG `d` strings.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Drawing on Canvas using CSS pixel width/height without `devicePixelRatio` scaling, resulting in blurry text and lines on Retina displays.
- [!] Mutating D3 DOM nodes directly inside React without separating ownership, causing React reconciliation conflicts.
- [!] Rendering overlapping X-axis tick labels on narrow mobile widths instead of adapting tick count to container width.

### Verification Checklist
- [ ] Responsive SVG or Canvas+SVG hybrid chart component.
- [ ] HiDPI-aware Canvas setup and `ResizeObserver` cleanup.
- [ ] Fast bisector/quadtree tooltip hit-testing and edge-case (`NaN`, empty, single-point) guards.
- [ ] Color-blind safe palette and keyboard/screen-reader accessible summary.
