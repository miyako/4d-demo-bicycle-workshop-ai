# Validation

All times are UTC on 2026-12-25. Environment: macOS 27.3 arm64, 4D 21.3 LTS
build 100719, project compatibility version 2100. Artifacts in `evidence/`
are copies; the commands below regenerate them.

## Gate results

| Gate | Expected | Actual | Evidence |
|---|---|---|---|
| Catalog DTD | `xmllint --dtdvalid` exits 0 | exit 0; non-fatal I/O warning for the document's remote DTD URL under `--nonet`, validation used the explicit local DTD | `evidence/tool-checks.txt` |
| Method syntax | 0 diagnostics | 35 methods, 0 diagnostics, exit 0 | `evidence/lsp-validate.txt` |
| Compile | 0 errors | `success: true`, 0 errors | `evidence/compile.json` |
| Form schema | 3 forms valid | `formsSchema.json: ok` for Cockpit, Tutorial, Report | command below |
| Form load in 4D | all 3 load | `FORMS PASS` (`Cockpit=loaded`, `Tutorial=loaded`, `Report=loaded`) | `evidence/forms.txt` |
| Form audit | 0 findings | 0 findings across 3 forms | command below |
| External layout overlap check | no visual overlaps | `none` for all 3 forms | command below |
| Runtime acceptance | scenario passes | `TEST PASS`, 17 checks | `evidence/test-run.txt`, `evidence/test-output.json` |
| UI wrapper behaviour | wrappers pass | `UI PASS` (init, selection, place, complete, create, update, toggle) | `evidence/ui-test.txt` |
| GUI render | cockpit visible with sample data | window opened, title `Capacity Cockpit - Bicycle Workshop`, sample queue/board/capacity readable | `evidence/app-window-live.png` |

### Exact commands

```sh
TOOL="/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d"
SK="/Users/miyako/.copilot/repos/copilot-worktrees/skills/miyako-probable-sniffle/4d-skills"

# catalog
tools/4dcatalog/xmllint --noout --nonet \
  --dtdvalid "$SK/schemas/4dcatalog/base.dtd" \
  Project/Sources/catalog.4DCatalog

# form schema
for f in Cockpit Tutorial Report; do
  tools/4dform/boon "$SK/schemas/4dform/formsSchema.json" \
    "Project/Sources/Forms/$f/form.4DForm"
done

# static audit and layout
python3 "$SK/skills/4dform/scripts/form_audit.py" \
  Project/Sources/Forms/*/form.4DForm --project .
for f in Cockpit Tutorial Report; do
  python3 "$SK/skills/4dform/scripts/form_layout_calc.py" \
    --form "Project/Sources/Forms/$f/form.4DForm"
done

# LSP (absolute paths required)
tools/4dlsp/tool4d-lsp-stdio validate --workspace "$PWD/Project" --tool "$TOOL" \
  "$PWD/Project/Sources/Methods"/*.4dm

# compile
"$TOOL" --project "$PWD/Project/CapacityCockpit.4DProject" \
  --startup-method=Dev_Compile --dataless --skip-onstartup
# read output/compile.json: success=true, errors=[]

# forms
"$TOOL" --project "$PWD/Project/CapacityCockpit.4DProject" \
  --startup-method=Dev_Forms --dataless --skip-onstartup

# acceptance + guards
rm -rf Data/test.4DD Data/test.4DIndx
"$TOOL" --project "$PWD/Project/CapacityCockpit.4DProject" \
  --data "$PWD/Data/test.4DD" --create-data \
  --startup-method=Test_RunAll --skip-onstartup

# UI wrappers
rm -rf Data/uitest.4DD Data/uitest.4DIndx
"$TOOL" --project "$PWD/Project/CapacityCockpit.4DProject" \
  --data "$PWD/Data/uitest.4DD" --create-data \
  --startup-method=Test_UI --skip-onstartup
```

## Acceptance scenario, in detail

Run at ~06:47 UTC against a fresh data file.

1. Seed: mechanics Mara (240), Jonas (240, already 150 used), Priya (180,
   30 used); queue of four; board includes two scheduled and one done.
2. `BW-1001` (90) placed with Mara → 150 remain. `place90=placed remaining=150`.
3. `BW-1002` (120) placed with Mara → 30 remain, state TIGHT.
   `place120=placed remaining=30`.
4. `BW-1003` (60) attempted with Mara → `warning overBy=30`; remaining stays
   30; nothing saved.
5. Placed with Mara on tomorrow → 180 remain.
   `reschedule60=placed remainingTomorrow=180`.
6. `BW-1002` moved back to today and completed → `complete120=done`.
7. Mara total used 210, remaining 30, state TIGHT (90 today + 120 done; 60
   moved to tomorrow).
8. Report contains the Mara line and its stored-minute reconciliation is true.
9. Guards: missing mechanic, empty customer, invalid duration, completing a
   queued job all return errors. A valid create and delete round-trip leaves
   the job count unchanged (7 → 7).

The report's per-mechanic line is generated as
`<name> | <capacity> min | <used> min | <remaining> min`; the test looks for
`Mara Okafor | 240 min | 210 min | 30 min` and for
`equals total used: True` in the full text.

## What was not fully exercised

- **Interactive confirmation dialogs.** `tool4d` forbids `CONFIRM`/`Request`
  (HDLS), and synthetic mouse control of the final GUI build was not available
  (the controlling process lacked macOS Accessibility permission). The warning
  branch of `Cockpit_Place` therefore calls the guard and would display the
  dialog only in a real GUI; the guard's warning/cancel/overbook decisions are
  covered at the `Plan_AttemptPlace` layer, and the wrapper's placed path is
  covered by `Test_UI`.
- **Keyboard focus order and tab navigation** were not driven end to end.
- **The report copy button and tutorial restart button** were not clicked in a
  live window.
- **Render previews** (`evidence/*-static-preview.png`) come from fourdform,
  not from 4D; the live window capture is from the real 4D GUI.
- **Currency/permissions/payroll** are out of scope by the brief.

## Runtime defects found and fixed

| Defect | Symptom | Fix | Retest |
|---|---|---|---|
| Date parsing in day navigation | clicking the previous-day arrow jumped from 2026-12-25 to 2026-12-19 | keep a numeric `Form.dayOffset` and compute the day key with `Current date+offset` | compile clean; navigation logic reviewed; no further GUI click-through available |
| Board status column truncation | `Scheduled` clipped to `Schedu` in the live window | rebalanced board column widths to fit the 408 px list box less scrollbar | layout audit 0 findings; preview regenerated |
| Form audit findings | inputs without fill over panels; column widths overflow | explicit fills, reduced widths | 0 findings |

## Reproducibility caveats

- The GUI run used the machine's local stack and created `Data/data.4DD`;
  that data is not committed. A retained GUI instance may hold the local data
  file. Headless commands use separate `test`/`uitest` data files.
- Runtime-generated compiler JSON contains absolute paths; `evidence/compile.json`
  is kept only in the sanitised evidence copy and is excluded from Git by
  `output/` ignore.
