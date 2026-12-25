// Form method for the capacity cockpit. All business rules live in project
// methods; this method only routes UI events.
var $btn : Text
var $name : Text
var $win : Integer
Case of
	: (FORM Event.code=On Load)
		Cockpit_Init(Form)
	: (FORM Event.code=On Clicked)
		$btn:=FORM Event.objectName
		Case of
			: ($btn="btnPrevDay")
				Form.dayOffset:=Form.dayOffset-1
				Form.dayKey:=String(Current date+Form.dayOffset; "yyyy-MM-dd")
				Form.selectedID:=0
				Cockpit_Load(Form)
			: ($btn="btnNextDay")
				Form.dayOffset:=Form.dayOffset+1
				Form.dayKey:=String(Current date+Form.dayOffset; "yyyy-MM-dd")
				Form.selectedID:=0
				Cockpit_Load(Form)
			: ($btn="btnPlace")
				Cockpit_Place(Form; False)
			: ($btn="btnMove")
				Cockpit_Place(Form; True)
			: ($btn="btnComplete")
				Cockpit_Complete(Form)
			: ($btn="btnSaveCard")
				Cockpit_SaveCard(Form)
			: ($btn="btnNewJob")
				Form.selectedID:=0
				Cockpit_EmptyCard(Form)
				Form.statusText:="New service card ready. Fill the fields and Save to add it to the queue."
			: ($btn="btnDeleteJob")
				Cockpit_Delete(Form)
			: ($btn="btnToggleCard")
				Cockpit_ToggleCard(Form)
			: ($btn="btnTutorial")
				$win:=Open form window("Tutorial"; Plain form window)
				DIALOG("Tutorial"; New object(); *)
			: ($btn="btnReport")
				$win:=Open form window("Report"; Plain form window)
				DIALOG("Report"; New object("dayKey"; Form.dayKey); *)
		End case
	: (FORM Event.code=On Selection Change)
		$name:=FORM Event.objectName
		If ($name="lbQueue")
			Cockpit_OnSelect(Form; "queue")
		Else
			If ($name="lbBoard")
				Cockpit_OnSelect(Form; "board")
			End if
		End if
End case
