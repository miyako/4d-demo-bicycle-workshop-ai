#DECLARE($form : Object) -> $result : Object
var $id : Integer
var $duration : Integer
$result:=New object("status"; "error"; "message"; "")
$id:=Num($form.edit.id)
$duration:=Num($form.edit.duration)
If ($id=0)
	$result:=Job_Create($form.edit.customer; $form.edit.bike; $form.edit.service; $duration; $form.edit.priority; $form.edit.notes)
	If ($result.status="created")
		$form.selectedID:=$result.id
	End if
Else
	$result:=Job_Update($id; $form.edit.customer; $form.edit.bike; $form.edit.service; $duration; $form.edit.priority; $form.edit.notes)
	$form.selectedID:=$id
End if
$form.statusText:=$result.message
Cockpit_Load($form)
return $result
