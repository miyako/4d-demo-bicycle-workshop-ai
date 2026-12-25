// Database startup: seed once (non-destructively), then open the cockpit.
var $seed : Object
var $win : Integer
ON ERR CALL("Dev_Err"; ek local)
$seed:=Seed_Ensure()
If ($seed.status="partial")
	ALERT("The database holds records but no seed marker. Nothing was changed. Check Data/ and the seedVersion AppMeta row before continuing.")
End if
$win:=Open form window("Cockpit"; Plain form window)
DIALOG("Cockpit"; New object(); *)
