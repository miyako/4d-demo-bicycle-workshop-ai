var $out : 4D.Folder
var $d : Text
var $lines : Collection
$out:=Folder("/PACKAGE/output")
$d:=String(Current date; "yyyy-MM-dd")
$lines:=New collection()
$lines.push("day="+$d)
$lines.push("dayquery="+String(ds.ServiceJob.query("DayKey = :1"; $d).length))
$lines.push("mechquery="+String(ds.ServiceJob.query("MechanicID = :1"; 2).length))
$lines.push("statusquery="+String(ds.ServiceJob.query("Status = :1"; "Scheduled").length))
$lines.push("statusnot="+String(ds.ServiceJob.query("Status # :1"; "Queued").length))
$lines.push("combined="+String(ds.ServiceJob.query("MechanicID = :1 AND DayKey = :2"; 2; $d).length))
$lines.push("combined3="+String(ds.ServiceJob.query("MechanicID = :1 AND DayKey = :2 AND Status # :3"; 2; $d; "Queued").length))
$out.file("q.txt").setText($lines.join("" + Char(13) + ""))
QUIT 4D
