#DECLARE($form : Object; $row : Object; $kind : Text)
$form.edit:=New object("id"; $row.id; "reference"; $row.reference; "customer"; $row.customer; "bike"; $row.bike; "service"; $row.service; "duration"; $row.duration; "priority"; $row.priority; "notes"; $row.notes)
If ($kind="queue")
	$form.editInfo:=New object("stateLine"; "Queued - waiting for a mechanic"; "slotLine"; "Unscheduled"; "exceptionLine"; "")
	$form.cardHelp:="This job does not use any mechanic capacity yet. Pick it in the queue, choose a mechanic row, then Place selected job."
Else
	$form.editInfo:=New object("stateLine"; $row.status+" - "+$row.mechanicName; "slotLine"; $row.dayKey+"  "+$row.startText+"-"+$row.endText; "exceptionLine"; "")
	If ($row.status="Scheduled")
		$form.cardHelp:="This job is on the board. Its minutes are already deducted from "+$row.mechanicName+"'s remaining capacity for "+$row.dayKey+". Shortening is safe; growing past the remaining capacity is refused."
	Else
		$form.cardHelp:="Completed work stays in the day's used minutes. The card is read-only after completion."
	End if
End if
$form.cardMode:="EDITING "+$row.reference
