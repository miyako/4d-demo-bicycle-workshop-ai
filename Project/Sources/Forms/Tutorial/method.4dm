// Tutorial window: shows one persisted step at a time.
var $state : Object
var $btn : Text
Case of
	: (FORM Event.code=On Load)
		$state:=Tutorial_GetState()
		Form.step:=$state.step
		Form.title:=$state.title
		Form.body:=$state.body
		Form.stepLabel:=$state.stepLabel
		Form.isLast:=$state.isLast
		Form.isFirst:=$state.isFirst
	: (FORM Event.code=On Clicked)
		$btn:=FORM Event.objectName
		Case of
			: ($btn="tnext")
				If (Form.isLast)
					CANCEL
				Else
					$state:=Tutorial_Move(1)
					Form.step:=$state.step
					Form.title:=$state.title
					Form.body:=$state.body
					Form.stepLabel:=$state.stepLabel
					Form.isLast:=$state.isLast
					Form.isFirst:=$state.isFirst
				End if
			: ($btn="tback")
				If (Form.isFirst)
					CANCEL
				Else
					$state:=Tutorial_Move(-1)
					Form.step:=$state.step
					Form.title:=$state.title
					Form.body:=$state.body
					Form.stepLabel:=$state.stepLabel
					Form.isLast:=$state.isLast
					Form.isFirst:=$state.isFirst
				End if
			: ($btn="tfinish")
				CANCEL
			: ($btn="treset")
				$state:=Tutorial_State(0)
				Meta_Set("tutorialStep"; "0")
				Form.step:=0
				Form.title:=$state.title
				Form.body:=$state.body
				Form.stepLabel:=$state.stepLabel
				Form.isLast:=$state.isLast
				Form.isFirst:=$state.isFirst
		End case
End case
