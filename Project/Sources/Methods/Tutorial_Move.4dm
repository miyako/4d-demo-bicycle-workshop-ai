#DECLARE($delta : Integer) -> $state : Object
var $step : Integer
$step:=Num(Meta_Get("tutorialStep"; "0"))
$step:=$step+$delta
$state:=Tutorial_State($step)
Meta_Set("tutorialStep"; String($state.step))
