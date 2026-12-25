ON ERR CALL("Dev_Err"; ek local)
var $log : Text
var $names : Collection
var $name : Text
var $ok : Boolean
$names:=New collection("Cockpit"; "Tutorial"; "Report")
$ok:=True
For each ($name; $names)
	Try
		FORM LOAD($name)
		CANCEL
		$log:=$log+$name+"=loaded"+Char(13)
	Catch
		$ok:=False
		$log:=$log+$name+"=FAILED "+String(Last errors[0].message)+Char(13)
	End try
End for each
File("/PACKAGE/output/forms.txt").setText($log)
If ($ok)
	LOG EVENT(Into system standard outputs; "FORMS PASS")
Else
	LOG EVENT(Into system standard outputs; "FORMS FAIL")
End if
QUIT 4D
