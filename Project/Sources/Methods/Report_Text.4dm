#DECLARE($dayKey : Text) -> $report : Text
// Remaining-capacity report is computed from the same state builder the
// board uses, so the report cannot drift from the stored schedule.
var $state : Object
var $row : Object
var $totalCap : Integer
var $totalUsed : Integer
var $planned : Integer
$state:=Cockpit_State($dayKey)
$totalCap:=0
$totalUsed:=0
$planned:=0
$report:="CAPACITY COCKPIT - REMAINING CAPACITY REPORT" + Char(13) + "Day: "+$dayKey+"" + Char(13) + "Mechanic | Capacity | Used | Remaining | Status" + Char(13) + ""
For each ($row; $state.capacity)
	$report:=$report+$row.name+" | "+String($row.capacity)+" min | "+String($row.used)+" min | "+String($row.remaining)+" min | "+$row.stateText+"" + Char(13) + ""
	$totalCap:=$totalCap+$row.capacity
	$totalUsed:=$totalUsed+$row.used
End for each
$report:=$report+"---" + Char(13) + "TOTAL | "+String($totalCap)+" min | "+String($totalUsed)+" min | "+String($totalCap-$totalUsed)+" min" + Char(13) + ""
$report:=$report+"---" + Char(13) + "Planned and completed work (stored schedule):" + Char(13) + ""
For each ($row; $state.board)
	$report:=$report+$row.startText+"-"+$row.endText+" | "+$row.mechanicName+" | "+$row.reference+" | "+$row.customer+" | "+$row.service+" | "+String($row.duration)+" min | "+$row.status+"" + Char(13) + ""
	$planned:=$planned+$row.duration
End for each
$report:=$report+"---" + Char(13) + "Stored minutes on this day: "+String($planned)+" (equals total used: "+String($planned=$totalUsed)+")" + Char(13) + ""
$report:=$report+"Open queue (not counted in capacity): "+String($state.queue.length)+" job(s)" + Char(13) + ""
$report:=$report+"Report generated "+Timestamp
