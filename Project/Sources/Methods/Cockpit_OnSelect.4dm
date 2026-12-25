#DECLARE($form : Object; $which : Text)
// Called on list-box selection change. Copies the selected row into the card.
If ($which="queue")
	If ($form.selQueue#Null)
		$form.selectedID:=$form.selQueue.id
		Cockpit_CardFromRow($form; $form.selQueue; "queue")
	End if
Else
	If ($form.selBoard#Null)
		$form.selectedID:=$form.selBoard.id
		Cockpit_CardFromRow($form; $form.selBoard; "board")
	End if
End if
