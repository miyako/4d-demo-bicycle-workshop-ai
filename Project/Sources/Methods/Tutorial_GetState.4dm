#DECLARE() -> $state : Object
var $step : Integer
$step:=Num(Meta_Get("tutorialStep"; "0"))
$state:=Tutorial_State($step)
