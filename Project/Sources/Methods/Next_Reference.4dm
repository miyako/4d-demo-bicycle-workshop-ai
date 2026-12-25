#DECLARE() -> $reference : Text
var $next : Integer
$next:=Num(Meta_Get("nextJobRef"; "1001"))
$reference:="BW-"+String($next)
Meta_Set("nextJobRef"; String($next+1))
