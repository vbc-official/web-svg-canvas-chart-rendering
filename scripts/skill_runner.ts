import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
  "id": "015",
  "slug": "web-svg-canvas-chart-rendering",
  "title": "Interactive Data Visualization with SVG and Canvas",
  "description": "Architects crisp, responsive, accessible data visualizations by choosing appropriately between SVG and HTML5 Canvas, handling HiDPI scaling, hover hit-testing, and color-blind safe palettes.",
  "category": "Frontend & Web Engineering",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Chart Type & Data Volume",
      "detail": "Visualization type (time series, scatter, heatmap, bar) and typical/peak point counts."
    },
    {
      "field": "Interactivity Needs",
      "detail": "Crosshair tooltips, brush/zoom, click-to-filter, or real-time streaming cadence."
    },
    {
      "field": "Design & Accessibility Specs",
      "detail": "Brand palette, dark/light mode tokens, number/date formatting, and screen-reader requirements."
    },
    {
      "field": "Tech Stack",
      "detail": "Vanilla SVG/Canvas, D3 primitives (`d3-scale`, `d3-shape`), Visx, Chart.js, or ECharts."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Select Rendering Surface (SVG vs. Canvas Hybrid)",
      "actions": [
        "Evaluate peak mark count and animation frequency: choose SVG for <= 1,500 marks, or hybrid (Canvas data layer + SVG axes/crosshair overlay) for larger datasets.",
        "Apply LTTB (Largest-Triangle-Three-Buckets) downsampling when plotting dense time series beyond pixel width."
      ]
    },
    {
      "stepTitle": "Implement Responsive Container and HiDPI Scaling",
      "actions": [
        "Observe container dimensions via `ResizeObserver` and debounce/rAF layout recalculations.",
        "For Canvas, set `canvas.width = width * dpr`, `canvas.height = height * dpr`, and `ctx.setTransform(dpr, 0, 0, dpr, 0, 0)`."
      ]
    },
    {
      "stepTitle": "Build Deterministic Scales, Axes, and Hit-Testing",
      "actions": [
        "Compute explicit margins (`top`, `right`, `bottom`, `left`) and clamp domain padding so data points never clip at edges.",
        "Implement fast pointer hit-testing via bisector (`d3.bisector`) on sorted X values or spatial quadtree/Delaunay for 2D scatter."
      ]
    },
    {
      "stepTitle": "Add Accessibility and Empty/Edge States",
      "actions": [
        "Provide `role='img'` with a descriptive `aria-label` summary, keyboard-navigable data points or a toggleable accessible `<table>` view.",
        "Handle zero-data, single-point, negative-value, and all-null series gracefully without `NaN` path attributes."
      ]
    },
    {
      "stepTitle": "Profile Redraws and Memory Cleanup",
      "actions": [
        "Verify `ResizeObserver` and `requestAnimationFrame` loops disconnect/cancel cleanly on component unmount.",
        "Confirm hover crosshair movement updates only the lightweight overlay layer rather than redrawing 50,000 Canvas points."
      ]
    }
  ],
  "rules": [
    "HiDPI Canvas Formula: `canvas.width = Math.round(cssW * dpr); canvas.height = Math.round(cssH * dpr); ctx.setTransform(dpr, 0, 0, dpr, 0, 0);`",
    "SVG Mark Threshold: switch data layer from SVG to Canvas or downsample when rendered DOM marks exceed 1,500.",
    "NaN Path Guard: filter or break line segments (`defined(d => Number.isFinite(d.y))`) before generating SVG `d` strings."
  ],
  "pitfalls": [
    "Drawing on Canvas using CSS pixel width/height without `devicePixelRatio` scaling, resulting in blurry text and lines on Retina displays.",
    "Mutating D3 DOM nodes directly inside React without separating ownership, causing React reconciliation conflicts.",
    "Rendering overlapping X-axis tick labels on narrow mobile widths instead of adapting tick count to container width."
  ],
  "checklist": [
    "Responsive SVG or Canvas+SVG hybrid chart component.",
    "HiDPI-aware Canvas setup and `ResizeObserver` cleanup.",
    "Fast bisector/quadtree tooltip hit-testing and edge-case (`NaN`, empty, single-point) guards.",
    "Color-blind safe palette and keyboard/screen-reader accessible summary."
  ]
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
