var $out : 4D.Folder
var $all : cs.ServiceJobSelection
var $j : cs.ServiceJobEntity
var $rows : Collection
var $r : Object
$out:=Folder("/PACKAGE/output")
$all:=ds.ServiceJob.all().orderBy("ID")
$rows:=New collection()
For each ($j; $all)
	$rows.push(New object("id"; $j.ID; "ref"; $j.Reference; "status"; $j.Status; "mech"; $j.MechanicID; "day"; $j.DayKey; "order"; $j.SlotOrder; "dur"; $j.DurationMin))
End for each
$out.file("jobs.json").setText(JSON Stringify($rows; *))
QUIT 4D
