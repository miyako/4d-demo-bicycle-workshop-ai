#DECLARE($dayKey : Text) -> $state : Object
// Builds the read model for the cockpit. Remaining capacity is
// capacity - (Scheduled + Done minutes) for that mechanic and day, so it
// always agrees with stored rows. Queued jobs never consume capacity.
var $queue : Collection
var $board : Collection
var $capacity : Collection
var $mechanics : cs.MechanicSelection
var $jobs : cs.ServiceJobSelection
var $job : cs.ServiceJobEntity
var $m : cs.MechanicEntity
var $row : Object
var $offset : Integer
var $used : Integer
var $remaining : Integer
var $cap : Integer
var $blocks : Integer
var $filled : Integer
var $i : Integer
var $gauge : Text
var $stateText : Text
var $startText : Text
var $endText : Text
var $mins : Integer

$queue:=New collection()
$board:=New collection()
$capacity:=New collection()

$jobs:=ds.ServiceJob.query("Status = :1"; "Queued").orderBy("ID")
For each ($job; $jobs)
	$queue.push(New object("id"; $job.ID; "reference"; $job.Reference; "customer"; $job.Customer; "bike"; $job.Bike; "service"; $job.Service; "duration"; $job.DurationMin; "priority"; $job.Priority; "status"; $job.Status; "notes"; $job.Notes; "dayKey"; $job.DayKey; "mechanicID"; $job.MechanicID))
End for each

$mechanics:=ds.Mechanic.query("Active = :1"; 1).orderBy("ID")
For each ($m; $mechanics)
	$used:=0
	$offset:=8*60
	$jobs:=ds.ServiceJob.query("MechanicID = :1 AND DayKey = :2 AND Status # :3"; $m.ID; $dayKey; "Queued").orderBy("SlotOrder, ID")
	For each ($job; $jobs)
		$mins:=$job.DurationMin
		$startText:=String($offset\60; "00")+":"+String($offset%60; "00")
		$offset:=$offset+$mins
		$endText:=String($offset\60; "00")+":"+String($offset%60; "00")
		$used:=$used+$mins
		$board.push(New object("id"; $job.ID; "reference"; $job.Reference; "customer"; $job.Customer; "bike"; $job.Bike; "service"; $job.Service; "duration"; $mins; "priority"; $job.Priority; "status"; $job.Status; "notes"; $job.Notes; "dayKey"; $job.DayKey; "mechanicID"; $m.ID; "mechanicName"; $m.Name; "startText"; $startText; "endText"; $endText))
	End for each

	$cap:=$m.CapacityMin
	$remaining:=$cap-$used
	$blocks:=12
	$filled:=((($used*$blocks)+($cap\2))\$cap)
	If ($filled<0)
		$filled:=0
	End if
	If ($filled>$blocks)
		$filled:=$blocks
	End if
	$gauge:=""
	For ($i; 1; $blocks)
		If ($i<=$filled)
			$gauge:=$gauge+"■"
		Else
			$gauge:=$gauge+"□"
		End if
	End for

	If ($remaining<0)
		$stateText:="OVER"
	Else
		If ($remaining=0)
			$stateText:="FULL"
		Else
			If ($remaining<60)
				$stateText:="TIGHT"
			Else
				$stateText:="OPEN"
			End if
		End if
	End if

	$capacity.push(New object("id"; $m.ID; "name"; $m.Name; "specialty"; $m.Specialty; "capacity"; $cap; "used"; $used; "remaining"; $remaining; "gauge"; $gauge; "stateText"; $stateText; "state"; $stateText))
End for each

$state:=New object("dayKey"; $dayKey; "dayLabel"; "Day plan - "+$dayKey; "queue"; $queue; "board"; $board; "capacity"; $capacity)
