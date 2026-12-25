# Trial record — bicycle-workshop / Capacity Cockpit

## Identity

| Field | Value |
|---|---|
| Trial ID | `2026-12-25-bicycle-workshop` |
| Brief | Bicycle workshop back-office capacity cockpit |
| Operator role | sole designer/developer, coding agent |
| Repository | `4d-brief-challenges` workspace app `2026-12-25/apps/bicycle-workshop` (local Git, branch `main`) |
| Submitted commit | see final `git log`; this file is committed with the code |
| Tested commit | same commit after the final validation run recorded in `Documentation/Validation.md` |
| Skillset | `miyako-probable-sniffle/4d-skills`, create-new-application-from-brief plus owning 4D skills |
| Evidence | `evidence/` in this app; sanitised copies retained here |

## Environment

- macOS 27.3 arm64 (Darwin), shell in JST.
- 4D 21.3 LTS build 100719; tool4d from the same installation.
- Project compatibility version 2100, tokenized text off.
- Local tools: boon (form schema), fourdform v0.1.12 (static preview),
  tool4d-lsp, xmllint (catalog DTD).
- GUI capabilities: full 4D app launches the project; `tool4d` runs headless
  and forbids dialogs.
- No secrets used. Sample names are fictional generic sample data.

## Timing

- Controller window: start 2026-12-25T06:55Z, deadline 2026-12-25T10:55Z.
- Feature freeze for this submission: ~06:48Z.
- Final validation: ~06:47Z. Actual stop at submission; stop reason: complete
  runnable slice with known limitations listed below.

## Scope and design

- Acceptance: 240-minute mechanic day; 90 + 120 fit; 60 triggers warning before
  save; reschedule; complete another; remaining-capacity report must match
  stored schedule. All pass (see Validation).
- Two sketches considered:
  1. a two-window design (queue window + day grid) with a separate service
     card dialog;
  2. one 1280×748 cockpit with queue/capacity left, duration-block board below,
     and an inline expandable service card.
  Chosen: the one-window design, to keep selection, capacity change and card
  context visible together and avoid cross-window refresh bugs.
- Distinctive working interaction: inline card expansion and the explicit
  warning → choose another slot → optional reasoned overbook flow, with every
  displayed number recomputed from stored rows.
- Deferred: parts procurement, notifications, payroll (per brief); also auth,
  multi-user concurrency, calendar/timeline scheduling beyond nominal 08:00
  cumulative blocks.

## Assets

- No image generation request was made: the brief allowed a local vector
  alternative, and an original SVG mark was authored as
  `Resources/cockpit-mark.svg`. Cost: none. Endpoint/model: not used.
- GUI form previews were rendered locally by fourdform (no network asset).
- All data is sample data written by the seed.

## Validation

See `Documentation/Validation.md` for commands, expected/actual per gate,
timestamps, and the list of paths not exercised.

Summary:

- Catalog DTD: pass.
- Method syntax (LSP): 0 diagnostics across all methods.
- Compile project: success 0 errors.
- Form schema: 3/3 valid. Form audit: 0 findings. Layout overlap: none.
- FORM LOAD headless: all 3 forms load.
- Runtime acceptance: `TEST PASS` (17 checks).
- Form-facing wrapper methods headless: `UI PASS`.
- Real 4D GUI: window opens and renders the sample data; screenshot retained.
- Full interactive click-through of final build: not completed (Accessibility
  permission for synthetic input unavailable). Dialogs likewise not driven.
  These are untested paths, not passed gates.

## Outcome

- **Complete** for the brief's acceptance slice; intermediate/non-blocking
  limitations remain.
- Last passing checkpoint: final compile + acceptance + UI wrapper + form
  load run at ~06:47Z on the committed source.
- Defects: none known in the tested paths. Limitations: no undo beyond confirm;
  single-user; nominal 08:00 blocks; no drag-and-drop reschedule; live pointer
  click-through and confirmation dialogs unverified in the final build.
- Reproducible next action: open `CapacityCockpit.4DProject` in 4D, log in
  with a full GUI session and run the five-step tutorial; or run the three
  headless commands in the README.

## Preservation

- Git: local repo in this app directory, branch `main`; run `git log`.
- Data fixtures: deterministic `Seed_Ensure`; no data committed.
- Tutorial: in-app + `Documentation/Tutorial.md`.
- Evidence: `evidence/`; organizer destination
  `4d-brief-challenges/2026-12-25/evidence/bicycle-workshop` is populated with
  sanitised copies.
- Independent verification of remote backup: not performed (local repository
  only in this workspace). Reviewer access: local paths above.

## Reviewer status

- Actual user walkthrough: **pending**.
- 4D developer code/design review: **pending**.
- Agent self-review is not counted as either; no reviewer findings recorded.

## Lessons

### L-01 — Date text round-trip in navigation

```text
Lesson ID / trial ID: L-01 / 2026-12-25-bicycle-workshop
Observed at / elapsed minutes: during implementation, ~2 h in
Environment and commit: 4D 21.3 LTS, pre-submission working tree
Task and owning skill route: share of form logic; owning route 4dlang/4dform
Expectation: Date("2026-12-25") − 1 day formats as 2026-12-24
Observed result: live UI navigation landed on 2026-12-19; locale/format
  interpretation of the date string was not what the code assumed
Attempts and time cost: replaced previous/next handlers with a numeric
  day offset relative to Current date; ~15 min
Minimal reproduction / evidence location: Cockpit/method.4dm prev/next;
  Documentation/Validation.md "Runtime defects found and fixed"
Fix or workaround: do arithmetic on 4D Date values or offsets, never on
  display text; format only at the boundary
Retest expected / actual: compile clean; the original live click-through
  could not be repeated under synthetic input limits
Evidence limits and untested cases: one observed jump; not a general claim
  about all 4D date parsing
Classification: observed fact
Generalization candidate and applicability boundary: display-format strings
  are not safe arithmetic input; applies to day/month navigation in forms
Disposition: retain locally; route as a candidate to 4dlang/4dform notes
```

### L-02 — Dialog commands in headless runs

```text
Lesson ID / trial ID: L-02 / 2026-12-25-bicycle-workshop
Observed at / elapsed minutes: compile phase, ~2 h in
Environment and commit: 4D 21.3 LTS + tool4d
Task and owning skill route: confirmation/overbook UI; owning route 4dlang
Expectation: $ok:=CONFIRM(...) returns a Boolean usable in an If
Observed result: Compile project rejects the construction; CONFIRM/DIALOG are
  procedures whose outcome is the OK system variable; tool4d forbids them
Attempts and time cost: rewrote Cockpit_Place and Cockpit_Delete to call
  CONFIRM then test OK=1; ~20 min including compile loops
Minimal reproduction / evidence location: compile.json history (not kept);
  final methods; 4dlang pitfalls reference
Fix or workaround: call as a command, test OK, and keep confirmation paths out
  of the headless acceptance test
Retest expected / actual: compile 0 errors; headless tests avoid dialogs
Evidence limits and untested cases: interactive OK/Cancel branches not run in
  a GUI
Classification: observed fact
Generalization candidate and applicability boundary: 4D command-vs-function
  signatures and headless dialog policy; covered by existing 4dlang skills
Disposition: retain locally; no new skill text needed (already documented)
```

### L-03 — Layout facts are not visible in the form editor

```text
Lesson ID / trial ID: L-03 / 2026-12-25-bicycle-workshop
Observed at / elapsed minutes: after first form generation, ~2 h 30 m in
Environment and commit: 4D 21.3 LTS
Task and owning skill route: form authoring; owning route 4dform/polish-ui-pass
Expectation: a schema-valid form is visually correct
Observed result: audit found 7 inputs without explicit fill paints, one
  board-column sum wider than its list box, and 3 object overlaps; these were
  invisible to schema validation
Attempts and time cost: ran form_audit.py/form_layout_calc.py/fourdform,
  adjusted fills and widths; ~20 min
Minimal reproduction / evidence location: Documentation/Validation.md gate
  table; form JSON diffs in Git history
Fix or workaround: explicit fills, rebalanced columns, moved overlapping
  status labels/buttons
Retest expected / actual: 0 audit findings, layout reports none; form loads
  headlessly
Evidence limits and untested cases: static tool results, not full visual
  review by a human
Classification: observed fact
Generalization candidate and applicability boundary: run the existing audit
  and overlap scripts at done-time on every form
Disposition: retain locally; covered by existing 4dform guidance
```

### L-04 — Scope choice: inline card instead of modal

```text
Lesson ID / trial ID: L-04 / 2026-12-25-bicycle-workshop
Observed at / elapsed minutes: design phase, ~1 h in
Environment and commit: pre-implementation
Task and owning skill route: brief-to-workflow translation
Expectation: a separate card window would be simpler to build
Observed result: selection and capacity feedback would require cross-window
  refreshes; an inline collapsible card removes that state channel
Attempts and time cost: compared two sketches; chose inline; no failed build
Minimal reproduction / evidence location: Documentation/Design.md
Fix or workaround: OBJECT SET VISIBLE on named card objects via toggle button
Retest expected / actual: form loads; wrapper toggle test passes
Evidence limits and untested cases: visual comfort of the inline panel was
  not evaluated by a human
Classification: business-only choice
Generalization candidate and applicability boundary: for capacity tools,
  keep the service card in the same window as the board
Disposition: retain locally
```

### L-05 — Saving the acceptance contract as a headless test

```text
Lesson ID / trial ID: L-05 / 2026-12-25-bicycle-workshop
Observed at / elapsed minutes: test phase, ~3 h in
Environment and commit: 4D 21.3 LTS + tool4d
Task and owning skill route: demo-sample-data + validation
Expectation: scenario checks could be run reliably without a GUI
Observed result: a single Test_RunAll method recreates and asserts the whole
  acceptance path, including refusal before save and report reconciliation;
  Test_UI adds coverage of form wrapper methods
Attempts and time cost: several compile-fix cycles on 4D syntax and one
  type fix in the test log loop; ~45 min
Minimal reproduction / evidence location: Test_RunAll.4dm, Test_UI.4dm,
  evidence/test-output.json, evidence/ui-test.txt
Fix or workaround: keep assertions in project methods and run via
  --startup-method + --skip-onstartup
Retest expected / actual: TEST PASS and UI PASS on fresh data
Evidence limits and untested cases: does not cover real dialogs or pointer
  events
Classification: observed fact
Generalization candidate and applicability boundary: turn the brief's
  acceptance scenario into a headless contract test and keep one wrapper test
  layer for the form methods
Disposition: retain locally; propose as a reusable demo evidence pattern
```
