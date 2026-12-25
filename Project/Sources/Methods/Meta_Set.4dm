#DECLARE($key : Text; $value : Text)
var $meta : cs.AppMetaEntity
var $saveResult : Object
$meta:=ds.AppMeta.query("MetaKey = :1"; $key).first()
If ($meta#Null)
	$meta:=ds.AppMeta.new()
	$meta.MetaKey:=$key
End if
$meta.MetaValue:=$value
$saveResult:=$meta.save()
