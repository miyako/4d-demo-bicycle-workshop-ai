#DECLARE() -> $result : Object
// Idempotent, non-destructive startup seed.
// Invariant: all seed rows and the seedVersion marker are written in ONE
// transaction. If rows already exist without the marker (partial seed or
// user-created data), nothing is overwritten or duplicated.
var $meta : cs.AppMetaEntity
var $mechanic : cs.MechanicEntity
var $job : cs.ServiceJobEntity
var $dayKey : Text
var $tomorrow : Text
var $ms : Object

$result:=New object("status"; "unknown"; "created"; False; "seedVersion"; ""; "mechanics"; 0; "jobs"; 0)

$meta:=ds.AppMeta.query("MetaKey = :1"; "seedVersion").first()
If ($meta#Null)
	$result.status:="existing"
	$result.seedVersion:=$meta.MetaValue
	$result.mechanics:=ds.Mechanic.all().length
	$result.jobs:=ds.ServiceJob.all().length
	return $result
End if

If ((ds.Mechanic.all().length>0) | (ds.ServiceJob.all().length>0))
	// Never write into a database that already holds records but no marker.
	$result.status:="partial"
	return $result
End if

$dayKey:=String(Current date; "yyyy-MM-dd")
$tomorrow:=String(Current date+1; "yyyy-MM-dd")
$ms:=New object()

START TRANSACTION

$mechanic:=ds.Mechanic.new()
$mechanic.Name:="Mara Okafor"
$mechanic.Specialty:="Drivetrain & e-bikes"
$mechanic.CapacityMin:=240
$mechanic.Active:=1
$result.saved:=$mechanic.save()
$ms.mara:=$mechanic

$mechanic:=ds.Mechanic.new()
$mechanic.Name:="Jonas Weber"
$mechanic.Specialty:="Brakes & suspension"
$mechanic.CapacityMin:=240
$mechanic.Active:=1
$result.saved:=$mechanic.save()
$ms.jonas:=$mechanic

$mechanic:=ds.Mechanic.new()
$mechanic.Name:="Priya Nair"
$mechanic.Specialty:="Wheels & fitting"
$mechanic.CapacityMin:=180
$mechanic.Active:=1
$result.saved:=$mechanic.save()
$ms.priya:=$mechanic

// Queued work: the first three jobs are the acceptance scenario (90 + 120
// fill Mara's sample day to 210 of 240 minutes; 60 no longer fits).
$job:=ds.ServiceJob.new()
$job.Reference:="BW-1001"
$job.Customer:="Elena Rossi"
$job.Bike:="Trek FX 3"
$job.Service:="Full drivetrain tune"
$job.DurationMin:=90
$job.Status:="Queued"
$job.Priority:="High"
$job.Notes:="Chain, cassette and derailleur alignment. Customer waits."
$job.SlotOrder:=0
$job.CreatedAt:=Timestamp
$result.saved:=$job.save()

$job:=ds.ServiceJob.new()
$job.Reference:="BW-1002"
$job.Customer:="Marcus Lee"
$job.Bike:="Canyon Grail CF"
$job.Service:="Brake bleed and pad fit"
$job.DurationMin:=120
$job.Status:="Queued"
$job.Priority:="Normal"
$job.Notes:="Rear brake feels spongy after a wet ride."
$job.SlotOrder:=0
$job.CreatedAt:=Timestamp
$result.saved:=$job.save()

$job:=ds.ServiceJob.new()
$job.Reference:="BW-1003"
$job.Customer:="Sofia Novak"
$job.Bike:="Gazelle Ultimate C8"
$job.Service:="Rear hub service"
$job.DurationMin:=60
$job.Status:="Queued"
$job.Priority:="Normal"
$job.Notes:="Hub bearings regreased and adjusted."
$job.SlotOrder:=0
$job.CreatedAt:=Timestamp
$result.saved:=$job.save()

$job:=ds.ServiceJob.new()
$job.Reference:="BW-1004"
$job.Customer:="Theo Martin"
$job.Bike:="Brompton C Line"
$job.Service:="Folding hinge inspection"
$job.DurationMin:=45
$job.Status:="Queued"
$job.Priority:="Low"
$job.Notes:="Annual check before a commute season."
$job.SlotOrder:=0
$job.CreatedAt:=Timestamp
$result.saved:=$job.save()

// Already planned on today's board for the two other mechanics.
$job:=ds.ServiceJob.new()
$job.Reference:="BW-0998"
$job.Customer:="Aiko Tanaka"
$job.Bike:="VanMoof S5"
$job.Service:="Annual safety check"
$job.DurationMin:=60
$job.Status:="Scheduled"
$job.Priority:="Normal"
$job.Notes:="Firmware and torque check."
$job.DayKey:=$dayKey
$job.SlotOrder:=1
$job.CreatedAt:=Timestamp
$job.mechanic:=$ms.jonas
$result.saved:=$job.save()

$job:=ds.ServiceJob.new()
$job.Reference:="BW-0997"
$job.Customer:="Liam O'Brien"
$job.Bike:="Specialized Rockhopper"
$job.Service:="Suspension lower-leg service"
$job.DurationMin:=90
$job.Status:="Scheduled"
$job.Priority:="Normal"
$job.Notes:="Seals and bath oil."
$job.DayKey:=$dayKey
$job.SlotOrder:=2
$job.CreatedAt:=Timestamp
$job.mechanic:=$ms.jonas
$result.saved:=$job.save()

// One completed job shows status diversity without consuming today's plan.
$job:=ds.ServiceJob.new()
$job.Reference:="BW-0990"
$job.Customer:="Nina Petrova"
$job.Bike:="Cube Kathmandu"
$job.Service:="Brake adjustment"
$job.DurationMin:=30
$job.Status:="Done"
$job.Priority:="Normal"
$job.Notes:="Collected at opening."
$job.DayKey:=$dayKey
$job.SlotOrder:=1
$job.CompletedAt:=Timestamp
$job.CreatedAt:=Timestamp
$job.mechanic:=$ms.priya
$result.saved:=$job.save()

$meta:=ds.AppMeta.new()
$meta.MetaKey:="seedVersion"
$meta.MetaValue:="1"
$result.saved:=$meta.save()

$meta:=ds.AppMeta.new()
$meta.MetaKey:="nextJobRef"
$meta.MetaValue:="1005"
$result.saved:=$meta.save()

$meta:=ds.AppMeta.new()
$meta.MetaKey:="tutorialStep"
$meta.MetaValue:="0"
$result.saved:=$meta.save()

VALIDATE TRANSACTION

$result.status:="seeded"
$result.created:=True
$result.seedVersion:="1"
$result.mechanics:=ds.Mechanic.all().length
$result.jobs:=ds.ServiceJob.all().length
