#DECLARE($form : Object)
$form.edit:=New object("id"; 0; "reference"; "(new)"; "customer"; ""; "bike"; ""; "service"; ""; "duration"; 30; "priority"; "Normal"; "notes"; "")
$form.editInfo:=New object("stateLine"; "New job - enters the queue on save"; "slotLine"; "Unscheduled"; "exceptionLine"; "")
$form.cardMode:="NEW SERVICE JOB"
$form.cardHelp:="Fill in the bike service card, then Save. New jobs always join the queue first; place them into a day from the queue."
