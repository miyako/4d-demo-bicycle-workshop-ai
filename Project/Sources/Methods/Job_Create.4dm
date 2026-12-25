#DECLARE($customer : Text; $bike : Text; $service : Text; $duration : Integer; $priority : Text; $notes : Text) -> $result : Object
var $job : cs.ServiceJobEntity
var $save : Object
$result:=New object("status"; "error"; "message"; "")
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
$job:=ds.ServiceJob.new()
$job.Reference:=Next_Reference
$job.Customer:=Trim($customer)
$job.Bike:=Trim($bike)
$job.Service:=Trim($service)
$job.DurationMin:=$duration
$job.Status:="Queued"
$job.Priority:=$priority
$job.Notes:=$notes
$job.SlotOrder:=0
$job.CreatedAt:=Timestamp
$save:=$job.save()
If ($save.success#True)
	$result.message:="Could not save the job: "+String($save.errorMessage)
	return $result
End if
$result.status:="created"
$result.id:=$job.ID
$result.message:=$job.Reference+" added to the queue."
