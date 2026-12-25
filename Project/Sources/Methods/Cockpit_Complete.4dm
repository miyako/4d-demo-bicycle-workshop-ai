#DECLARE($form : Object) -> $result : Object
$result:=New object("status"; "error"; "message"; "")
If ($form.selBoard=Null)
	$result.message:="Select a scheduled job on the day plan first."
	$form.statusText:=$result.message
	return $result
End if
$form.selectedID:=$form.selBoard.id
$result:=Plan_Complete($form.selBoard.id)
$form.statusText:=$result.message
Cockpit_Load($form)
return $result
