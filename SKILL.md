---
name: gold-x9-panel-redesign
description: Redesign and implement a professional Gold X9 Magma War Room dashboard for MetaTrader 4 using native MQL4 chart objects, while preserving trading logic and EA behavior. Use when modifying Gold_X9_EA_MT4-v4.61 or its dashboard.
---

# Gold X9 Magma War Room — UI Redesign Skill

## Objective
Redesign the Gold X9 EA dashboard as a polished, compact, premium MT4 panel inspired by a dark graphite trading terminal with restrained gold/orange accents, cyan highlights, and clear risk/status colors. The UI must be a real, functional MQL4 implementation, not an image pasted onto the chart.

## Non-negotiable safety and scope
- Preserve the existing trading logic, strategy definitions, order management, risk limits, magic-number handling, persistence, and behavior unless the user explicitly requests logic changes.
- UI redesign is not permission to alter trade behavior.
- Do not silently change inputs, defaults, calculations, entry rules, exits, drawdown handling, order filtering, or execution.
- Use MQL4 and MT4-native chart objects only for panel construction. Do not use MQL5 classes/libraries, HTML/CSS, DLLs, external GUI frameworks, or web-based panels.
- Use only object types and properties supported by MT4/MQL4. Check official MQL4 documentation when uncertain.
- Do not claim compilation or testing occurred unless it was actually performed.

## Visual direction
- Theme: premium "Magma War Room": graphite/near-black surfaces, deep navy secondary surfaces, gold/amber primary accent, cyan secondary accent.
- Reserve green for positive/active/safe, red for destructive/negative, yellow/amber for caution, muted gray for secondary information.
- Use restrained glow-like edge accents simulated with layered flat objects; avoid excessive gradients, shadows, or clutter.
- Typography: use readable fonts commonly installed on Windows (e.g., Segoe UI; use fallback-safe names). Use bold for values/headings and consistent font sizes.
- Align content to a spacing grid; keep the panel readable at typical MT4 laptop/desktop chart sizes.
- Avoid emoji. Prefer Unicode symbols only if they render reliably; otherwise use simple native shapes or optional bitmap assets.
- Buttons must have clear labels, sizes, state feedback, and destructive actions must be visually distinct.

## Suggested layout
1. **Header / identity strip**: Gold X9 branding, EA version, symbol/timeframe, ACTIVE/PAUSED/HALTED status, minimize control and Pause/Resume.
2. **Account metric cards**: Balance, Equity, Floating P/L, Drawdown, Spread. Values should be real data, not fabricated.
3. **Strategy grid**: Nine strategies, timeframe and short description, active/inactive state, optional per-strategy settings affordance. Do not introduce controls that change behavior unless backed by existing logic.
4. **Risk protection card**: daily DD limit, total DD limit, risk sizing method, lot-size setting, safeguard state. Display actual configured/runtime values.
5. **Action bar**: Close All, Close Buys, Close Sells, Delete Pending, Breakeven All, Trailing All, Show/Hide Levels, Refresh. Maintain existing handlers and semantics. Use extra confirmation for destructive action only if implemented safely and consistently.
6. **Footer/status strip**: EA status, last refresh/status message and a compact visual identity.

## UI behavior
- Implement with MT4 native objects such as OBJ_RECTANGLE_LABEL, OBJ_LABEL, OBJ_BUTTON, OBJ_EDIT, OBJ_BITMAP_LABEL where appropriate, and chart-event handling via OnChartEvent.
- Use a stable object prefix and deterministic object names.
- Build reusable helper functions for panel surfaces, labels, buttons, dividers, status badges and cards.
- Update existing objects in place; do not recreate the entire panel on every tick unnecessarily.
- Keep rendering separate from trading logic.
- Ensure chart corner/position and dimensions are configurable and handle chart resize events where practical.
- Implement minimize/restore behavior without losing EA state.
- Ensure button state resets after clicks where appropriate.
- Avoid overlapping objects, clipping, excessive redraws and stale values.
- Object cleanup must delete only this EA's UI objects and preserve unrelated chart objects.
- Retain the existing swing-line prefix and drawing logic unless explicitly asked to change it.

## Existing Gold X9 interface functionality to preserve
From the provided source, existing panel events include:
- BtnMin: minimize/restore dashboard
- BtnPause: user pause/resume
- BtnLevels: toggle swing lines
- BtnCloseAll: close EA positions and pending orders
- BtnCloseBuys: close EA buy positions
- BtnCloseSells: close EA sell positions
- BtnDelPend: delete EA pending orders
- BtnBEAll: apply break-even to eligible positions
- BtnTrailAll: apply trailing to eligible positions
- BtnRefresh: redraw dashboard

Existing dashboard inputs include panel visibility, swing lines, chart theme, panel background/card/header/text/muted colors and X/Y position. Keep these inputs functional and consider adding optional styling inputs only if useful and non-invasive.

## Implementation process
1. Inspect the complete repository and full EA file. Identify all existing UI rendering functions, object names, click handlers, chart-theme functions, and drawing prefixes. Do not assume snippets are complete.
2. Document a UI-only change plan and map every existing control to its current handler.
3. Create a visual layout specification and palette.
4. Refactor/rebuild UI rendering only. Avoid touching strategy/trading code except narrowly required wiring for existing controls.
5. Keep the source in the existing repository structure; do not create a duplicate EA unless requested.
6. Check all object names and coordinates, panel dimensions, font choices, states, chart resize behavior, minimization, event routing and cleanup.
7. Inspect the diff for accidental changes to trade logic or input defaults.
8. Compile in MetaEditor if available. Report compile status honestly. If unavailable, provide a manual compilation checklist and don't claim success.
9. Provide the final changed files, summary, and a test checklist.

## Acceptance checklist
- [ ] Trading/strategy/risk logic unchanged
- [ ] Existing controls and handlers remain functional
- [ ] Native MQL4 objects only
- [ ] No MQL5-only APIs
- [ ] Panel fits and is readable
- [ ] Correct live values are displayed
- [ ] Minimize/restore works
- [ ] Pause/resume state is clear
- [ ] Destructive buttons are distinguishable
- [ ] Object cleanup preserves unrelated objects
- [ ] No object-name collisions
- [ ] Compile/test claims are verified
