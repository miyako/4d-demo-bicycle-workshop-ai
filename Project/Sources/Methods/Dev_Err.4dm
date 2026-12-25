var $e : Object
$e:=Last errors[0]
LOG EVENT(Into system standard outputs; "ERROR in "+Error method+":"+String(Error line)+" code="+String($e.errCode)+" msg="+$e.message)
