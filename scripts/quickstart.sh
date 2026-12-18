#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="015"
SKILL_SLUG="web-svg-canvas-chart-rendering"
REPO_URL="https://github.com/vbc-official/web-svg-canvas-chart-rendering.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Chart Type & Data Volume" "Visualization type (time series, scatter, heatmap, bar) and typical/peak point counts."
  printf '  - %s: %s\n' "Interactivity Needs" "Crosshair tooltips, brush/zoom, click-to-filter, or real-time streaming cadence."
  printf '  - %s: %s\n' "Design & Accessibility Specs" "Brand palette, dark/light mode tokens, number/date formatting, and screen-reader requirements."
  printf '  - %s: %s\n' "Tech Stack" "Vanilla SVG/Canvas, D3 primitives (`d3-scale`, `d3-shape`), Visx, Chart.js, or ECharts."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Responsive SVG or Canvas+SVG hybrid chart component."
  printf '%s\n' "2. [ ] HiDPI-aware Canvas setup and `ResizeObserver` cleanup."
  printf '%s\n' "3. [ ] Fast bisector/quadtree tooltip hit-testing and edge-case (`NaN`, empty, single-point) guards."
  printf '%s\n' "4. [ ] Color-blind safe palette and keyboard/screen-reader accessible summary."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
