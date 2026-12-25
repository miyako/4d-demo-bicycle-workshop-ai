#DECLARE($form : Object)
// Rebuild every collection from stored rows, preserving the selected job.
var $state : Object
var $row : Object
var $found : Boolean
var $mechID : Integer
$mechID:=0
If ($form.selMechanic#Null)
	$mechID:=Num($form.selMechanic.id)
End if
$state:=Cockpit_State($form.dayKey)
$form.dayLabel:=$state.dayLabel
$form.queue:=$state.queue
$form.board:=$state.board
$form.capacity:=$state.capacity
$form.queueLabel:=String($state.queue.length)+" waiting"
$form.legendText:="■ minutes used   □ free"
$form.selQueue:=Null
$form.selBoard:=Null
$form.selMechanic:=Null
$form.footerText:="Remaining = capacity − (scheduled + completed minutes). Queued jobs never consume capacity. A job that does not fit is refused until you choose another slot or record an overbook reason."
// statusText is display state the column asks for.
For each ($row; $form.capacity)
	$row.statusText:=$row.stateText
	If ($row.id=$mechID)
		$form.selMechanic:=$row
	End if
End for each
$found:=False
If ($form.selectedID>0)
	For each ($row; $form.queue)
		If (($row.id=$form.selectedID) & (Not($found)))
			Cockpit_CardFromRow($form; $row; "queue")
			$found:=True
		End if
	End for each
	For each ($row; $form.board)
		If (($row.id=$form.selectedID) & (Not($found)))
			Cockpit_CardFromRow($form; $row; "board")
			$found:=True
		End if
	End for each
End if
If (Not($found))
	Cockpit_EmptyCard($form)
End if
