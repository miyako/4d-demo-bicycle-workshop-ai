#DECLARE($jobID : Integer) -> $result : Object
var $job : cs.ServiceJobEntity
var $save : Object
$result:=New object("status"; "error"; "message"; "Job not found."; "completeCount"; 0)
$job:=ds.ServiceJob.get($jobID)
If ($job=Null)
	return $result
End if
If ($job.Status # "Scheduled")
	$result.message:="Only a scheduled job can be completed."
	return $result
End if
$job.Status:="Done"
$job.CompletedAt:=Timestamp
$save:=$job.save()
If ($save.success#True)
	$result.status:="saveError"
	$result.message:="Could not save the completion: "+String($save.errorMessage)
	return $result
End if
$result.status:="done"
$result.completeCount:=(Length(String($job.CompletedAt))>0)
$result.message:=$job.Reference+" completed. Its minutes stay in the day's used capacity."
