ON ERR CALL("Dev_Err"; ek local)
var $today : Text
var $tomorrow : Text
var $state : Object
var $row : Object
var $job : cs.ServiceJobEntity
var $mara : Integer
var $j90 : Integer
var $j120 : Integer
var $j60 : Integer
var $r : Object
var $r2 : Object
var $r3 : Object
var $r4 : Object
var $r5 : Object
var $checks : Collection
var $ok : Boolean
var $report : Text
var $out : 4D.Folder
var $made : Boolean
var $seed : Object
var $jobCount : Integer
var $line : Text

$today:=String(Current date; "yyyy-MM-dd")
$tomorrow:=String(Current date+1; "yyyy-MM-dd")
$checks:=New collection()
$ok:=True
$seed:=Seed_Ensure()
$checks.push("seed="+$seed.status+" version="+$seed.seedVersion)
$jobCount:=ds.ServiceJob.all().length

$state:=Cockpit_State($today)
$mara:=0
For each ($row; $state.capacity)
	If ($row.name="Mara Okafor")
		$mara:=$row.id
	End if
End for each
$j90:=0
$j120:=0
$j60:=0
For each ($row; $state.queue)
	If ($row.duration=90)
		$j90:=$row.id
	End if
	If ($row.duration=120)
		$j120:=$row.id
	End if
	If ($row.duration=60)
		$j60:=$row.id
	End if
End for each

$r:=Plan_AttemptPlace($j90; $mara; $today; False; "")
$checks.push("place90="+$r.status+" remaining="+String($r.remaining))
$ok:=$ok & ($r.status="placed") & ($r.remaining=150)

$r:=Plan_AttemptPlace($j120; $mara; $today; False; "")
$checks.push("place120="+$r.status+" remaining="+String($r.remaining))
$ok:=$ok & ($r.status="placed") & ($r.remaining=30)

$r:=Plan_AttemptPlace($j60; $mara; $today; False; "")
$checks.push("warn60="+$r.status+" overBy="+String($r.overBy)+" remaining="+String($r.remaining))
$ok:=$ok & ($r.status="warning") & ($r.overBy=30) & ($r.remaining=30)
$job:=ds.ServiceJob.get($j60)
$ok:=$ok & ($job.Status="Queued")

$r:=Plan_AttemptPlace($j60; 0; $tomorrow; False; "")
$checks.push("noMechanic="+$r.status)
$ok:=$ok & ($r.status="error")

$r:=Plan_AttemptPlace($j60; $mara; $tomorrow; False; "")
$checks.push("reschedule60="+$r.status+" remainingTomorrow="+String($r.remaining))
$ok:=$ok & ($r.status="placed") & ($r.remaining=180)

$r:=Plan_AttemptPlace($j120; $mara; $today; False; "")
$checks.push("requeued120="+$r.status)
$ok:=$ok & ($r.status="placed")

$r:=Plan_Complete($j120)
$checks.push("complete120="+$r.status)
$ok:=$ok & ($r.status="done")
$job:=ds.ServiceJob.get($j120)
$ok:=$ok & ($job.Status="Done") & (Length(String($job.CompletedAt))>0)

$r:=Plan_Complete($j90)
$checks.push("completeQueuedScheduledGuard="+$r.status)
$ok:=$ok & ($r.status="done")

$state:=Cockpit_State($today)
For each ($row; $state.capacity)
	If ($row.id=$mara)
		$checks.push("mara used="+String($row.used)+" remaining="+String($row.remaining)+" state="+$row.stateText)
		$ok:=$ok & ($row.used=210) & ($row.remaining=30) & ($row.stateText="TIGHT")
	End if
End for each

$report:=Report_Text($today)
$ok:=$ok & ($report#Null) & (Position("Mara Okafor | 240 min | 210 min | 30 min"; $report)>0)
$ok:=$ok & (Position("equals total used: True"; $report)>0)
$checks.push("report totals line present="+String(Position("equals total used: True"; $report)>0))

$r:=Job_Create(""; "Bike"; "Service"; 30; "Normal"; "")
$checks.push("invalidEmptyCustomer="+$r.status)
$ok:=$ok & ($r.status="error")
$r:=Job_Create("Test Rider"; "Test Bike"; "Test service"; 0; "Normal"; "")
$checks.push("invalidDuration="+$r.status)
$ok:=$ok & ($r.status="error")
$r:=Job_Create("Test Rider"; "Test Bike"; "Test service"; 30; "Normal"; "")
$checks.push("validCreate="+$r.status)
$ok:=$ok & ($r.status="created")
$r2:=Plan_Complete($r.id)
$checks.push("completeQueued="+$r2.status)
$ok:=$ok & ($r2.status="error")
$r3:=Job_Delete($r.id)
$checks.push("delete="+$r3.status)
$ok:=$ok & ($r3.status="deleted")

$checks.push("jobCountBefore="+String($jobCount)+" after="+String(ds.ServiceJob.all().length))
$ok:=$ok & (ds.ServiceJob.all().length=$jobCount)

$out:=Folder("/PACKAGE/output")
$made:=$out.create()
$out.file("test-output.json").setText(JSON Stringify(New object("ok"; $ok; "checks"; $checks); *))
For each ($line; $checks)
	LOG EVENT(Into system standard outputs; "CHECK "+$line)
End for each
If ($ok)
	LOG EVENT(Into system standard outputs; "TEST PASS")
Else
	LOG EVENT(Into system standard outputs; "TEST FAIL")
End if
QUIT 4D
