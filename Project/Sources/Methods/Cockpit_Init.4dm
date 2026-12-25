#DECLARE($form : Object)
$form.dayOffset:=0
$form.dayKey:=String(Current date; "yyyy-MM-dd")
$form.selectedID:=0
$form.cardOpen:=True
$form.statusText:="Select a queued job and a mechanic, then Place selected job. A job that does not fit is refused before anything is saved."
$form.queue:=New collection()
$form.board:=New collection()
$form.capacity:=New collection()
$form.queueLabel:=""
$form.legendText:=""
$form.dayLabel:=""
$form.footerText:=""
Cockpit_EmptyCard($form)
Cockpit_Load($form)
