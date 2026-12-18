#!/usr/bin/env python3
"""Python runner and input validator for web-svg-canvas-chart-rendering."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
