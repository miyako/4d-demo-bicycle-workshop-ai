#DECLARE($step : Integer) -> $state : Object
// Five-step operator tutorial. Step is persisted in AppMeta so it resumes.
var $steps : Collection
var $total : Integer
$steps:=New collection()
$steps.push(New object("title"; "1 / 5  -  The capacity rule"; "body"; "Capacity Cockpit turns a service queue into a day plan. Each mechanic has a daily capacity in minutes. Remaining capacity = capacity minus the minutes of every scheduled AND completed job on that day. Queued jobs use no capacity until they are placed." + Char(13) + Char(13) + "On the sample day Mara Okafor has 240 minutes and currently no work, so the board shows 240 minutes free."))
$steps.push(New object("title"; "2 / 5  -  Fill the day"; "body"; "In SERVICE QUEUE click BW-1001 (90 min, full drivetrain tune). In MECHANIC CAPACITY click the Mara Okafor row. Click Place selected job." + Char(13) + Char(13) + "The mechanic row stays selected, so click BW-1002 (120 min, brake bleed) and Place selected job again. The day plan now shows two work blocks for Mara, 08:00-09:30 and 09:30-11:30, and her capacity row shows 210 used / 30 left with a TIGHT state." + Char(13) + Char(13) + "Nothing is promised to a customer until a job is placed here."))
$steps.push(New object("title"; "3 / 5  -  Meet the guard and reschedule"; "body"; "Click BW-1003 (60 min, rear hub service), keep Mara selected and click Place selected job. The capacity guard refuses: only 30 minutes are left, so a 60-minute job is over by 30. Nothing is saved." + Char(13) + Char(13) + "Choose another slot in the dialog. Use the arrow next to the day label to go to tomorrow, select Mara and Place selected job again. The job is now scheduled on tomorrow and Mara's tomorrow still has 180 minutes free."))
$steps.push(New object("title"; "4 / 5  -  Complete work"; "body"; "Go back to the sample day with the day arrow. In the DAY PLAN select BW-1002 and click Mark complete. Its state becomes Done. Completion does not free capacity: completed work stays in the used minutes, because that time was really spent." + Char(13) + Char(13) + "You can open any job's expandable SERVICE CARD on the right to read or edit its details, or use New job to add a queued service."))
$steps.push(New object("title"; "5 / 5  -  Reconcile the report"; "body"; "Click Report in the header. The remaining-capacity report is computed from exactly the same stored rows as the board: Mara shows 240 capacity, 210 used, 30 remaining, and the report's stored-minutes line says it equals total used." + Char(13) + Char(13) + "The report also lists each scheduled and completed block. That is the end of the acceptance scenario: 90 + 120 scheduled, 60 warned and rescheduled, another job completed, report reconciled." + Char(13) + Char(13) + "Click Finish to return to the cockpit."))
$total:=$steps.length
If ($step<0)
	$step:=0
End if
If ($step>=$total)
	$step:=$total-1
End if
$state:=New object("step"; $step; "total"; $total; "title"; $steps[$step].title; "body"; $steps[$step].body; "stepLabel"; "Step "+String($step+1)+" of "+String($total); "isLast"; ($step=$total-1); "isFirst"; ($step=0))
