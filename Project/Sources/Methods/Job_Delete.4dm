#DECLARE($jobID : Integer) -> $result : Object
var $job : cs.ServiceJobEntity
$result:=New object("status"; "error"; "message"; "That job no longer exists.")
$job:=ds.ServiceJob.get($jobID)
If ($job#Null)
	$result.message:=$job.Reference+" deleted."
	$result.deleted:=$job.drop()
	$result.status:="deleted"
End if
