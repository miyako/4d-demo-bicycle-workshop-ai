# Capacity Cockpit — Bicycle Workshop

A 4D 21 LTS desktop back-office tool for a bicycle service workshop. It turns a
service-job queue into a mechanic day plan, guards mechanic capacity, keeps a
bike's service card at hand, and reconciles a remaining-capacity report against
the stored schedule.

Built from the brief in [`ASSIGNMENT.md`](ASSIGNMENT.md).

![Cockpit form preview](evidence/cockpit-static-preview.png)

## Launch

Requires 4D 21.3 LTS (100719) on macOS arm64; developed and tested with
`tool4d` from the same installation.

1. Open `4D.app` from `/Applications/4D 21.3 LTS (100719)/`.
2. Open the project `Project/CapacityCockpit.4DProject`.
3. The first launch creates a data file and runs `onStartup` → `App_Boot`, which
   calls the idempotent `Seed_Ensure` and opens the **Capacity Cockpit** form.

If 4D asks where to store the data file, save it inside the application folder
(or pick any local path); no data is shipped in Git.

The cockpit opens on today's date. The sample data deliberately places the
sample-day jobs on the day the project is first run:

- Queue: `BW-1001` 90 min, `BW-1002` 120 min, `BW-1003` 60 min, `BW-1004` 45 min.
- Today: `BW-0998` 60 min and `BW-0997` 90 min on Jonas Weber; `BW-0990`
  30 min Done on Priya Nair.
- Today's capacity: Mara Okafor 240 min, Jonas Weber 240 min, Priya Nair 180 min.
- Queue references continue from `BW-1005`.

### Sample acceptance walkthrough

You can use the in-app **Tutorial** button for the same five steps; its
position is saved in `AppMeta` (`tutorialStep`).

1. Select `BW-1001` in **Service Queue**, select Mara Okafor in
   **Mechanic Capacity**, and click **Place selected job**. Her remaining
   capacity goes from 240 to 150.
2. Select `BW-1002`, keep Mara selected, and place it. Remaining becomes 30 and
   her state changes to **TIGHT**.
3. Select `BW-1003` (60 min), select Mara, and click **Place selected job**.
   The guard warns that the job is over by 30 minutes and does not save it.
   Choose another slot, use the day arrow to go to tomorrow, select Mara and
   place it there. Tomorrow still has 180 minutes free.
4. Return to the sample day, select `BW-1002` on the **Day plan** board and
   click **Mark complete**.
5. Click **Report**. Mara's line reads exactly
   `Mara Okafor | 240 min | 210 min | 30 min`, and the stored-minutes
   reconciliation line says `equals total used: True`.

Rescheduling is done by selecting a board job, choosing the destination day
with the header arrows and mechanic in capacity, then **Move selected job**.
Over-capacity moves are refused the same way as placements; an explicit
overbook is possible only after confirming and giving a reason, which is stored
in `ServiceJob.ExceptionNote`.

## What is in the app

| Area | Behaviour |
|---|---|
| **Service Queue** | Unscheduled jobs with reference, customer, service, duration. Keyboard/pointer selection updates the service card. |
| **Mechanic Capacity** | Per mechanic for the selected day: used minutes, remaining minutes, a 12-block text gauge, and OPEN / TIGHT / FULL / OVER state. |
| **Day plan** | Scheduled and Done jobs in placement order with `08:00`-style work-duration blocks (cumulative from 08:00), mechanic, minutes and status. |
| **Service card** | Right-hand expandable panel. Selecting a queue or board job loads it; **New job** clears it; **Save service card** creates or updates. Fields: customer, bike, service, minutes, priority, notes. |
| **Tutorial** | Five-step field guide, resumable, opened from the header. |
| **Report** | Recomputes remaining capacity from stored rows on every open. Copy to clipboard. |

### Capacity rule (business choice)

`remaining = capacity − (scheduled minutes + completed minutes)` for each
mechanic and day. Queued jobs consume no capacity. Completed work stays in
used minutes because that time was spent. Only queued → scheduled moves are
capacity-checked; moving a scheduled job is checked against the destination
mechanic/day, excluding its own previous allocation. A warning is returned,
not saved, until the operator chooses another slot or records a reason to
overbook. Manual durations are whole minutes, minimum 5.

## Project map

| Path | Purpose |
|---|---|
| `Project/Sources/catalog.4DCatalog` | Tables `Mechanic`, `ServiceJob`, `AppMeta`, relation `ServiceJob.MechanicID → Mechanic.ID`. |
| `Project/Sources/Methods/Seed_Ensure.4dm` | Idempotent transactional sample data, marker `AppMeta.seedVersion=1`. |
| `Project/Sources/Methods/Cockpit_State.4dm` | Read model for queue, board and capacity chart. |
| `Project/Sources/Methods/Plan_AttemptPlace.4dm` | Capacity guard; returns `status=placed|warning` with `overBy` and message. |
| `Project/Sources/Methods/Plan_Complete.4dm` | Scheduled → Done only; completed time remains counted. |
| `Project/Sources/Methods/Job_Create/Update/Delete.4dm` | Service-card persistence and validation. |
| `Project/Sources/Methods/Report_Text.4dm` | Plain-text report and stored-minutes reconciliation. |
| `Project/Sources/Forms/Cockpit/` | Main window, fixed 1280×748, inline service card. |
| `Project/Sources/Forms/Tutorial/`, `Report/` | Resumable guide and read-only report windows. |
| `Project/Sources/Methods/Test_RunAll.4dm` | Headless acceptance scenario plus guards. |
| `Project/Sources/Methods/Test_UI.4dm` | Headless check of the form-facing wrapper methods. |
| `Project/Sources/Methods/Dev_Compile.4dm`, `Dev_Forms.4dm` | Compile check and form-load smoke test. |
| `Resources/cockpit-mark.svg` | Original local vector artwork (no image generation used). |

Schema and design detail are in [`Documentation/Design.md`](Documentation/Design.md).
The field-guide text is in [`Documentation/Tutorial.md`](Documentation/Tutorial.md).
Commands and observed results are in [`Documentation/Validation.md`](Documentation/Validation.md).
The trial and learning record is in [`TRIAL-NOTES.md`](TRIAL-NOTES.md).

## Headless verification

```sh
TOOL="/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d"

# compile the whole project
"$TOOL" --project "$PWD/Project/CapacityCockpit.4DProject" \
  --startup-method=Dev_Compile --dataless --skip-onstartup
# inspect output/compile.json: success=true, errors=[]

# acceptance scenario on a fresh data file
rm -rf Data output && mkdir -p output
"$TOOL" --project "$PWD/Project/CapacityCockpit.4DProject" \
  --data "$PWD/Data/test.4DD" --create-data \
  --startup-method=Test_RunAll --skip-onstartup
# stdout: TEST PASS

# UI-wrapper behaviour without a window
"$TOOL" --project "$PWD/Project/CapacityCockpit.4DProject" \
  --data "$PWD/Data/uitest.4DD" --create-data \
  --startup-method=Test_UI --skip-onstartup
# stdout: UI PASS

# confirm 4D can load every form definition
"$TOOL" --project "$PWD/Project/CapacityCockpit.4DProject" \
  --startup-method=Dev_Forms --dataless --skip-onstartup
# stdout: FORMS PASS
```

`tool4d` forbids interactive dialogs (`CONFIRM`, `Request`, non-`*` `DIALOG`),
so the warning/overbook confirmation and the actual window clicks are
validated by the 4D GUI window and by exercising the wrapper methods headlessly;
see [`Documentation/Validation.md`](Documentation/Validation.md) for exactly
what was and was not exercised.

## Deferred by the brief

Parts procurement and stock, real notifications (SMS/e-mail/push), payroll and
invoicing, authentication/roles, multi-tenant sizing, and any server-side
scheduling optimiser. There is no undo for deletes beyond the confirmation
dialog. The data file is local; no sync between machines.
