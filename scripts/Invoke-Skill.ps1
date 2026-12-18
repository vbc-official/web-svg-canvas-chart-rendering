<#
.SYNOPSIS
PowerShell runner for standalone skill repository web-svg-canvas-chart-rendering.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/web-svg-canvas-chart-rendering'
)

$ErrorActionPreference = 'Stop'
$SkillId = '015'
$SkillSlug = 'web-svg-canvas-chart-rendering'
$RepoUrl = 'https://github.com/vbc-official/web-svg-canvas-chart-rendering.git'

$RequiredInputs = @(
    @{ Field = 'Chart Type & Data Volume'; Detail = 'Visualization type (time series, scatter, heatmap, bar) and typical/peak point counts.' },
    @{ Field = 'Interactivity Needs'; Detail = 'Crosshair tooltips, brush/zoom, click-to-filter, or real-time streaming cadence.' },
    @{ Field = 'Design & Accessibility Specs'; Detail = 'Brand palette, dark/light mode tokens, number/date formatting, and screen-reader requirements.' },
    @{ Field = 'Tech Stack'; Detail = 'Vanilla SVG/Canvas, D3 primitives (`d3-scale`, `d3-shape`), Visx, Chart.js, or ECharts.' }
)
$Checklist = @(
    'Responsive SVG or Canvas+SVG hybrid chart component.',
    'HiDPI-aware Canvas setup and `ResizeObserver` cleanup.',
    'Fast bisector/quadtree tooltip hit-testing and edge-case (`NaN`, empty, single-point) guards.',
    'Color-blind safe palette and keyboard/screen-reader accessible summary.'
)

$WorkflowSteps = @(
    @{ Step = 'Select Rendering Surface (SVG vs. Canvas Hybrid)'; Actions = @('Evaluate peak mark count and animation frequency: choose SVG for <= 1,500 marks, or hybrid (Canvas data layer + SVG axes/crosshair overlay) for larger datasets.', 'Apply LTTB (Largest-Triangle-Three-Buckets) downsampling when plotting dense time series beyond pixel width.') },
    @{ Step = 'Implement Responsive Container and HiDPI Scaling'; Actions = @('Observe container dimensions via `ResizeObserver` and debounce/rAF layout recalculations.', 'For Canvas, set `canvas.width = width * dpr`, `canvas.height = height * dpr`, and `ctx.setTransform(dpr, 0, 0, dpr, 0, 0)`.') },
    @{ Step = 'Build Deterministic Scales, Axes, and Hit-Testing'; Actions = @('Compute explicit margins (`top`, `right`, `bottom`, `left`) and clamp domain padding so data points never clip at edges.', 'Implement fast pointer hit-testing via bisector (`d3.bisector`) on sorted X values or spatial quadtree/Delaunay for 2D scatter.') },
    @{ Step = 'Add Accessibility and Empty/Edge States'; Actions = @('Provide `role=''img''` with a descriptive `aria-label` summary, keyboard-navigable data points or a toggleable accessible `<table>` view.', 'Handle zero-data, single-point, negative-value, and all-null series gracefully without `NaN` path attributes.') },
    @{ Step = 'Profile Redraws and Memory Cleanup'; Actions = @('Verify `ResizeObserver` and `requestAnimationFrame` loops disconnect/cancel cleanly on component unmount.', 'Confirm hover crosshair movement updates only the lightweight overlay layer rather than redrawing 50,000 Canvas points.') }
)
$Rules = @(
    'HiDPI Canvas Formula: `canvas.width = Math.round(cssW * dpr); canvas.height = Math.round(cssH * dpr); ctx.setTransform(dpr, 0, 0, dpr, 0, 0);`',
    'SVG Mark Threshold: switch data layer from SVG to Canvas or downsample when rendered DOM marks exceed 1,500.',
    'NaN Path Guard: filter or break line segments (`defined(d => Number.isFinite(d.y))`) before generating SVG `d` strings.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Interactive Data Visualization with SVG and Canvas'
            Category = 'Frontend & Web Engineering'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
