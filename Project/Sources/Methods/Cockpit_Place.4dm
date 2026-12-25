#DECLARE($form : Object; $moveMode : Boolean) -> $result : Object
// UI wrapper around the capacity guard. The guard itself is Plan_AttemptPlace.
var $row : Object
var $jobID : Integer
var $reason : Text
$result:=New object("status"; "error"; "message"; "")
$jobID:=0
If ($moveMode)
	If ($form.selBoard#Null)
		$jobID:=$form.selBoard.id
	End if
Else
	If ($form.selQueue#Null)
		$jobID:=$form.selQueue.id
	End if
End if
If ($jobID=0)
	$result.message:="Select a "+Choose($moveMode; "board"; "queue")+" job first."
	$form.statusText:=$result.message
	return $result
End if
If ($form.selMechanic=Null)
	$result.message:="Select a mechanic in the capacity panel first."
	$form.statusText:=$result.message
	return $result
End if
$result:=Plan_AttemptPlace($jobID; $form.selMechanic.id; $form.dayKey; False; "")
If ($result.status="warning")
	CONFIRM($result.message+" Overbook anyway and record a reason?"; "Overbook"; "Choose another slot")
	If (OK=1)
		$reason:=Request("Why is this overbook approved?"; "")
		If (Length(Trim($reason))>0)
			$result:=Plan_AttemptPlace($jobID; $form.selMechanic.id; $form.dayKey; True; $reason)
		Else
			$result.message:="Overbooking cancelled - a reason is required."
			$result.status:="cancelled"
		End if
	Else
		$result.status:="cancelled"
		$result.message:="Not placed. The job stayed in the queue; choose another day or mechanic."
	End if
End if
$form.statusText:=$result.message
$form.selectedID:=$jobID
Cockpit_Load($form)
return $result
