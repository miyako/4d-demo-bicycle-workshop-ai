# Design

## Scope

The back-office job is to answer three operator questions in one window:

1. What is waiting, and for how long?
2. Who has room in their day, and for how many minutes?
3. What exactly is promised, and when does the workshop hit its limit?

The brief's acceptance scenario sets the hard edges: two jobs (90 and 120)
fit a 240-minute mechanic day, a third 60-minute job must trigger a warning
before it is added, it must then be rescheduled, another job completed, and
the remaining-capacity report must match the stored schedule.

Deferred intentionally: parts, notifications, payroll, invoicing, auth.
The delivered slice is a single-machine 4D desktop application.

## Data model

`ServiceJob` (the only business table with relationships):

| Field | Type | Notes |
|---|---|---|
| `ID` | Longint | primary key, auto-increment |
| `Reference` | Text | `BW-nnnn`, from `AppMeta.nextJobRef` |
| `Customer` | Text | free text |
| `Bike` | Text | free text |
| `Service` | Text | free text |
| `DurationMin` | Longint | whole minutes, minimum 5 |
| `Status` | Text | `Queued` / `Scheduled` / `Done` |
| `Priority` | Text | `Low` / `Normal` / `High` |
| `Notes` | Text | free text |
| `MechanicID` | Longint | FK to `Mechanic.ID`; 0 while queued |
| `DayKey` | Text | `yyyy-MM-dd`; empty while queued |
| `SlotOrder` | Longint | placement order in that mechanic/day |
| `CompletedAt` | Text | timestamp string when Done |
| `CreatedAt` | Text | timestamp string |
| `ExceptionNote` | Text | reason recorded when a lead intentionally overbooks |

`Mechanic`:

| Field | Type | Notes |
|---|---|---|
| `ID` | Longint | primary key, auto-increment |
| `Name` | Text | |
| `Specialty` | Text | display information only |
| `CapacityMin` | Longint | minutes available per day, default 240 / 180 |
| `Active` | Longint | 1 = offered in capacity and placement |

`AppMeta`: key/value text store. Used for `seedVersion`, `nextJobRef`,
`tutorialStep` — intentionally tiny, not a settings UI.

The relation is `ServiceJob.MechanicID → Mechanic.ID`. `MechanicID` is only
meaningful while a job is Scheduled or Done. Referential cleanup is handled by
`Job_Delete`; mechanics are not deleted by the UI.

### Why DayKey is text

The day is a workshop-local calendar date, not a timestamp. Storing
`yyyy-MM-dd` keeps the capacity report readable and stable across time zones.
`Cockpit_State` and `Plan_AttemptPlace` take the day as a parameter; the UI
maintains it as an offset from `Current date`, avoiding locale parsing of
date strings.

### Status transitions

```text
(create) → Queued --place--> Scheduled --complete--> Done
              ^                  |
              +----requeue?------+   (no requeue button in this slice)
```

`Plan_AttemptPlace` only accepts Queued or Scheduled jobs. `Plan_Complete`
only accepts Scheduled. Completion never frees used minutes.

## Capacity model

For each mechanic and day:

```text
used      = Σ DurationMin where MechanicID = m and DayKey = d
            and Status in (Scheduled, Done)
remaining = CapacityMin − used
```

- A queued job contributes zero.
- A scheduled job moved to another day/mechanic is excluded from its old
  allocation and measured against the destination's used minutes.
- State: `OVER` if used > capacity; `FULL` if remaining = 0; `TIGHT` if
  remaining < 60; otherwise `OPEN`.
- The gauge uses 12 fixed text blocks; the filled count is rounded half up.

`Plan_AttemptPlace($jobID; $mechanicID; $dayKey; $allowOverbook; $note)`
returns an object, never a bare boolean:

```text
{ status: "placed", message: "…", used: n, remaining: n }
{ status: "warning", message: "…", overBy: n, remaining: n }
```

Callers must not save the warning state; the only path to an over-capacity
Scheduled row is `allowOverbook=True` with a non-empty exception note. This
makes the good/needs-confirmation outcomes explicit in both UI and tests.

## Interaction design

### One window, three zones

- Left: service queue and mechanic capacity.
- Lower centre: day plan blocks.
- Right: service card (expandable/collapsible).

The service card is **inline**, not a modal, so a selected queue item can be
compared with its scheduled block while observing capacity change. The brief's
"expandable bike service card" is implemented by the `Collapse` / `Expand`
button that hides or shows the card body via `OBJECT SET VISIBLE`; the panel
itself remains to hold selection context.

### Selection and refresh

`Cockpit_Load` is the single refresh function. It rebuilds all three
collections from `Cockpit_State`, preserves `Form.selectedID`, and re-copies
that job's current row into the card. Selection events (`On Selection Change`)
only update `Form.selectedID` and the card; they do not mutate records.

Consequences:

- The report, the board and the capacity list are always computed from the
  same stored rows. There is no separate cached remaining number.
- A long-running window cannot drift from the database; any button action
  reloads after saving.
- After a placement, its source queue row disappears, the board gains a block
  and the destination capacity row updates in the same operation.

### Warning before adding the third job

`Cockpit_Place` calls `Plan_AttemptPlace` with `allowOverbook=False`.

- Placed: status line shows the new remaining, collections reload.
- Warning: the operator sees the guard's message (`60 min needs 60 min; only
  30 min remain — over by 30 min`) and can choose another slot or continue.
- Continuing requires an explicit reason via `Request`. The guard is re-run
  with the reason; it is stored in `ExceptionNote` and shown on the card.

Cancel leaves the job queued and the capacity untouched. A reason is never
invented for the operator.

### Day navigation

`Form.dayOffset` starts at 0. The arrows change the offset and regenerate the
day key with `Current date + offset`, then clear selection and reload. The
initial implementation parsed the day text back into a date, which proved
locale- and format-sensitive in a live run; the offset is monotonic and
numeric. The data, not the navigation model, remains authoritative.

### Service card validation

- Customer, bike and service are required (trimmed non-empty).
- Minutes must be numeric and at least 5; the input is a spinner but manual
  text is still validated.
- Editing a Scheduled job's minutes upward uses the same capacity rule;
  shrinking is always allowed.
- A Done job cannot be edited through the card (fields are read-only; the save
  path revalidates status).
- Delete asks for confirmation and is irreversible.

## Forms and event routing

Each form has one method. `Cockpit/method.4dm` switches on
`FORM Event.objectName` for buttons and on `FORM Event.code` for load and
selection events. The handlers are small named project methods, so the same
guards used by the headless tests are the only place business rules live.

The capacity panel is a collection list box (`Form.capacity`) with one row per
mechanic and readable text gauge cells. The board (`Form.board`) is also a
collection list box, ordered by DayKey, MechanicID, SlotOrder. Text-only
columns and fixed heights keep the screen legible at 1280×748; `truncateMode`
is `none` so long service names stay visible.

The date, state and help texts are routed through form inputs with explicit
fills so they remain readable over the navy band and cream panels (see the
layout audit in `Documentation/Validation.md`).

## Startup and seed

- `DatabaseMethods/onStartup.4dm` calls `App_Boot`.
- `App_Boot` installs an error handler, calls `Seed_Ensure`, then opens the
  Cockpit with a non-blocking `DIALOG`.
- `Seed_Ensure` is transactional and idempotent. It writes
  `AppMeta.seedVersion=1` only after inserting the sample rows. If rows exist
  without the marker, it reports `partial` and does not touch data.
- Sample mechanics, queue, today's scheduled blocks and one Done row are chosen
  to make the acceptance path visible immediately.

For tool4d runs, `--skip-onstartup` and an explicit `--startup-method` bypass
the window and run a headless scenario.

## Artwork and localisation

The only visual asset is a locally authored SVG, `Resources/cockpit-mark.svg`
(a 12-spoke wheel with a gauge arc), created with no image-generation request.
The UI is English; labels are plain form text. No localisation resources are
shipped, and the brief does not require another language.

## Known limitations

- Single user, single machine; no concurrency control beyond 4D's own locking.
- No authentication or role model.
- No parts/inventory, customer records, invoicing or notifications.
- Only the current mechanic capacity model; no calendars, holidays, overtime.
- Rescheduling is a two-step place-from-board interaction, not drag-and-drop.
- Delete is permanent after one confirmation.
- Overbook reasons are a single text line, not an approval workflow.
- The "worked" timeline is a nominal 08:00 start plus cumulative minutes, not a
  real calendar booking grid.
