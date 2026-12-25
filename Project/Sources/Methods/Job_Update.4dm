#DECLARE($jobID : Integer; $customer : Text; $bike : Text; $service : Text; $duration : Integer; $priority : Text; $notes : Text) -> $result : Object
var $job : cs.ServiceJobEntity
var $save : Object
var $row : Object
var $remaining : Integer
var $state : Object
$result:=New object("status"; "error"; "message"; "")
$job:=ds.ServiceJob.get($jobID)
If ($job=Null)
	$result.message:="That job no longer exists."
	return $result
End if
If (($job.Status # "Queued") & ($job.Status # "Scheduled"))
	$result.message:="Completed jobs are read-only."
	return $result
End if
If (Trim($customer)="")
	$result.message:="Customer name is required."
	return $result
End if
If (Trim($service)="")
	$result.message:="Describe the service."
	return $result
End if
If (($duration<15) | ($duration>480))
	$result.message:="Duration must be between 15 and 480 minutes."
	return $result
End if
If (($priority#"High") & ($priority#"Normal") & ($priority#"Low"))
	$priority:="Normal"
End if
If ($job.Status="Scheduled")
	// A scheduled job can grow only while its slot has the minutes to spare.
	$remaining:=0
	$state:=Cockpit_State($job.DayKey)
	For each ($row; $state.capacity)
		If ($row.id=$job.MechanicID)
			$remaining:=$row.remaining+$job.DurationMin
		End if
	End for each
	If ($duration>$remaining)
		$result.message:="A "+String($duration)+"-minute job does not fit this slot ("+String($remaining)+" min available including its current time). Move it first."
		return $result
	End if
End if
$job.Customer:=Trim($customer)
$job.Bike:=Trim($bike)
$job.Service:=Trim($service)
$job.DurationMin:=$duration
$job.Priority:=$priority
$job.Notes:=$notes
$save:=$job.save()
If ($save.success#True)
	$result.message:="Could not save the job: "+String($save.errorMessage)
	return $result
End if
$result.status:="updated"
$result.message:=$job.Reference+" updated."
