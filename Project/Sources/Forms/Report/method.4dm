// Read-only report window. It recomputes from stored rows on every open.
var $btn : Text
Case of
	: (FORM Event.code=On Load)
		Form.reportText:=Report_Text(Form.dayKey)
	: (FORM Event.code=On Clicked)
		$btn:=FORM Event.objectName
		Case of
			: ($btn="rcopy")
				SET TEXT TO PASTEBOARD(Form.reportText)
			: ($btn="rclose")
				CANCEL
		End case
End case
