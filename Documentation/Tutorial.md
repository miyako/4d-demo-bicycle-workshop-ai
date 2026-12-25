# Operator field guide (in-app Tutorial)

Open the guide with **Tutorial** in the cockpit header. The step index is stored
in `AppMeta.tutorialStep` so closing and reopening resumes where you were;
**Restart guide** resets it. This is the same text shown in the Tutorial form.

## 1 / 5 — The capacity rule

Capacity Cockpit turns a service queue into a day plan. Each mechanic has a
daily capacity in minutes. Remaining capacity = capacity minus the minutes of
every scheduled and completed job on that day. Queued jobs use no capacity
until they are placed.

On the sample day Mara Okafor has 240 minutes and currently no work, so the
board shows 240 minutes free.

## 2 / 5 — Fill the day

In **Service Queue** click `BW-1001` (90 min, full drivetrain tune). In
**Mechanic Capacity** click the Mara Okafor row. Click **Place selected job**.

Then click `BW-1002` (120 min, brake bleed) and repeat. The day plan now shows
two work blocks for Mara, 08:00–09:30 and 09:30–11:30, and her capacity row
shows 210 used / 30 left with a TIGHT state.

Nothing is promised to a customer until a job is placed here.

## 3 / 5 — Meet the guard and reschedule

Click `BW-1003` (60 min, rear hub service), keep Mara selected and click
**Place selected job**. The capacity guard refuses: only 30 minutes are left,
so a 60-minute job is over by 30. Nothing is saved.

Choose another slot in the dialog. Use the arrow next to the day label to go
to tomorrow, select Mara and **Place selected job** again. The job is now
scheduled on tomorrow and Mara's tomorrow still has 180 minutes free.

## 4 / 5 — Complete work

Go back to the sample day with the day arrow. In the **Day plan** select
`BW-1002` and click **Mark complete**. Its state becomes Done. Completion does
not free capacity: completed work stays in the used minutes, because that time
was really spent.

You can open any job's expandable **Service Card** on the right to read or edit
its details, or use **New job** to add a queued service.

## 5 / 5 — Reconcile the report

Click **Report** in the header. The remaining-capacity report is computed from
exactly the same stored rows as the board: Mara shows 240 capacity, 210 used,
30 remaining, and the report's stored-minutes line says it equals total used.

The report also lists each scheduled and completed block. That is the end of
the acceptance scenario: 90 + 120 scheduled, 60 warned and rescheduled, another
job completed, report reconciled.

Click **Finish** to return to the cockpit.
