ON ERR CALL("Dev_Err"; ek local)
var $out : 4D.Folder
var $made : Boolean
var $seed : Object
var $state : Object
var $text : Text
$out:=Folder("/PACKAGE/output")
$made:=$out.create()
LOG EVENT(Into system standard outputs; "step seed")
$seed:=Seed_Ensure()
LOG EVENT(Into system standard outputs; "step state "+$seed.status)
$state:=Cockpit_State(String(Current date; "yyyy-MM-dd"))
$text:=JSON Stringify(New object("seed"; $seed; "state"; $state); *)
$out.file("probe.json").setText($text)
LOG EVENT(Into system standard outputs; "PROBE "+$seed.status+" queue="+String($state.queue.length)+" board="+String($state.board.length)+" cap="+String($state.capacity.length))
QUIT 4D
