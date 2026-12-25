// Exercises the form-facing wrappers without a window (tool4d forbids dialogs).
ON ERR CALL("Dev_Err"; ek local)
Seed_Ensure()
var $form : Object
var $res : Object
var $row : Object
var $ok : Boolean
var $log : Text
$form:=New object()
$ok:=True
$log:=""

Cockpit_Init($form)
$log:=$log+"init queue="+String($form.queue.length)+Char(13)
If ($form.queue.length#4)
	$ok:=False
	$log:=$log+"FAIL init queue count"+Char(13)
End if

// Selection routing as the list-box event would call it.
$form.selQueue:=$form.queue[0]
Cockpit_OnSelect($form; "queue")
$log:=$log+"onselect id="+String($form.selectedID)+" card="+$form.cardMode+Char(13)
If (($form.selectedID=0) | ($form.cardMode#("EDITING "+$form.queue[0].reference)))
	$ok:=False
	$log:=$log+"FAIL onselect"+Char(13)
End if

// Place the first queued job onto the first mechanic through the UI wrapper.
$form.selMechanic:=$form.capacity[0]
$form.selQueue:=$form.queue[0]
$res:=Cockpit_Place($form; False)
$log:=$log+"place status="+$res.status+" queue="+String($form.queue.length)+" statusText="+$form.statusText+Char(13)
If (($res.status#"placed") | ($form.queue.length#3))
	$ok:=False
	$log:=$log+"FAIL ui place"+Char(13)
End if

// The board row copied into the card can be completed.
$form.selBoard:=$form.board[0]
$res:=Cockpit_Complete($form)
$log:=$log+"complete status="+$res.status+Char(13)
If ($res.status#"done")
	$ok:=False
	$log:=$log+"FAIL ui complete"+Char(13)
End if

// Save-card creates a queued job when the id is 0, then updates it when not.
$form.edit:=New object("id"; 0; "customer"; "UI Test Customer"; "bike"; "Test Bike"; "service"; "UI wrapper save"; "duration"; 35; "priority"; "Normal"; "notes"; "created by Test_UI")
$form.editInfo:=New object("stateLine"; ""; "slotLine"; ""; "exceptionLine"; "")
$res:=Cockpit_SaveCard($form)
$log:=$log+"create status="+$res.status+" id="+String($form.selectedID)+Char(13)
If ($res.status#"created")
	$ok:=False
	$log:=$log+"FAIL ui create"+Char(13)
End if
$form.edit.customer:="UI Test Customer Edited"
$res:=Cockpit_SaveCard($form)
$log:=$log+"update status="+$res.status+" queue="+String($form.queue.length)+Char(13)
If ($res.status#"updated")
	$ok:=False
	$log:=$log+"FAIL ui update"+Char(13)
End if

Cockpit_ToggleCard($form)
$log:=$log+"toggle cardOpen="+String($form.cardOpen)+Char(13)
If ($form.cardOpen)
	$ok:=False
	$log:=$log+"FAIL toggle"+Char(13)
End if

File("/PACKAGE/output/ui-test.txt").setText($log)
If ($ok)
	LOG EVENT(Into system standard outputs; "UI PASS")
Else
	LOG EVENT(Into system standard outputs; "UI FAIL")
End if
QUIT 4D
