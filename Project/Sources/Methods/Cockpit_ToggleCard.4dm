#DECLARE($form : Object)
var $names : Collection
var $name : Text
$form.cardOpen:=Not($form.cardOpen)
$names:=Cockpit_CardBody()
For each ($name; $names)
	OBJECT SET VISIBLE(*; $name; $form.cardOpen)
End for each
If ($form.cardOpen)
	OBJECT SET TITLE(*; "btnToggleCard"; "Collapse")
Else
	OBJECT SET TITLE(*; "btnToggleCard"; "Expand")
End if
