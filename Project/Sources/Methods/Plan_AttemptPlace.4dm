#DECLARE($jobID : Integer; $mechanicID : Integer; $dayKey : Text; $allowOverbook : Boolean; $exceptionNote : Text) -> $result : Object
// Capacity guard. A job may only be placed when its duration fits the
// remaining minutes, unless the operator explicitly overbooks (audited in
// ExceptionNote). Rescheduling is the same operation on another slot.
var $job : cs.ServiceJobEntity
var $state : Object
var $m : cs.MechanicEntity
var $row : Object
var $cap : Integer
var $used : Integer
var $remaining : Integer
var $needed : Integer
var $overBy : Integer
var $maxOrder : Integer
var $other : cs.ServiceJobSelection
var $j : cs.ServiceJobEntity
var $save : Object
var $hadSlot : Boolean

$result:=New object("status"; "error"; "message"; ""; "jobID"; $jobID; "remaining"; 0; "overBy"; 0)

If ($dayKey="")
	$result.message:="Choose a day before placing the job."
	return $result
End if

$job:=ds.ServiceJob.get($jobID)
If ($job=Null)
	$result.message:="That job no longer exists."
	return $result
End if

$m:=ds.Mechanic.get($mechanicID)
If (($m=Null) | ($m.Active#1))
	$result.message:="Select an active mechanic first."
	return $result
End if

$needed:=$job.DurationMin
If ($needed<=0)
	$result.message:="This job has no valid duration."
	return $result
End if

$hadSlot:=($job.Status # "Queued") & ($job.MechanicID=$mechanicID) & ($job.DayKey=$dayKey)
$state:=Cockpit_State($dayKey)
$remaining:=0
For each ($row; $state.capacity)
	If ($row.id=$mechanicID)
		$remaining:=$row.remaining
	End if
End for each
If ($hadSlot)
	$remaining:=$remaining+$needed
End if

$result.remaining:=$remaining
$overBy:=$needed-$remaining
If ($overBy>0)
	$result.overBy:=$overBy
	If (Not($allowOverbook))
		$result.status:="warning"
		$result.message:="Capacity guard: "+$m.Name+" has "+String($remaining)+" min left on "+$dayKey+", but "+$job.Reference+" needs "+String($needed)+" min (over by "+String($overBy)+" min)."
		return $result
	End if
	If (Trim($exceptionNote)="")
		$result.message:="Enter a reason before overbooking."
		return $result
	End if
End if

$maxOrder:=0
$other:=ds.ServiceJob.query("MechanicID = :1 AND DayKey = :2 AND ID # :3 AND Status # :4"; $mechanicID; $dayKey; $jobID; "Queued")
For each ($j; $other)
	If ($j.SlotOrder>$maxOrder)
		$maxOrder:=$j.SlotOrder
	End if
End for each

$job.mechanic:=$m
$job.DayKey:=$dayKey
$job.SlotOrder:=$maxOrder+1
$job.Status:="Scheduled"
$job.CompletedAt:=""
If ($overBy>0)
	$job.ExceptionNote:=$exceptionNote
Else
	$job.ExceptionNote:=""
End if
$save:=$job.save()
If ($save.success#True)
	$result.status:="saveError"
	$result.message:="The job could not be saved: "+String($save.errorMessage)
	return $result
End if

$state:=Cockpit_State($dayKey)
$remaining:=0
For each ($row; $state.capacity)
	If ($row.id=$mechanicID)
		$remaining:=$row.remaining
	End if
End for each
$result.status:="placed"
$result.remaining:=$remaining
$result.message:="Placed "+$job.Reference+" with "+$m.Name+" on "+$dayKey+". "+String($remaining)+" min remain."
