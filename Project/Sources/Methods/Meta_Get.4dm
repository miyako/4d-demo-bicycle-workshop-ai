#DECLARE($key : Text; $default : Text) -> $value : Text
// Small key/value store for seed marker and tutorial progress.
var $meta : cs.AppMetaEntity
$value:=$default
$meta:=ds.AppMeta.query("MetaKey = :1"; $key).first()
If ($meta#Null)
	$value:=$meta.MetaValue
End if
