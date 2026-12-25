#DECLARE($form : Object) -> $result : Object
var $id : Integer
$result:=New object("status"; "error"; "message"; "")
$id:=Num($form.edit.id)
If ($id=0)
	$result.message:="There is no saved job in the card to delete."
	$form.statusText:=$result.message
	return $result
End if
CONFIRM("Delete "+$form.edit.reference+" ("+$form.edit.customer+") permanently?"; "Delete"; "Keep")
If (OK#1)
	$result.status:="cancelled"
	$result.message:="Delete cancelled."
	$form.statusText:=$result.message
	return $result
End if
$result:=Job_Delete($id)
$form.selectedID:=0
$form.statusText:=$result.message
Cockpit_Load($form)
return $result
