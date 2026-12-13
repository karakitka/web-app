$ErrorActionPreference = 'Stop'
$script:credential="admin:AdminDemo2026"
$base = 'http://localhost:5071/api'
function Req($method,$path,$body=$null,$expected=200) {
  $params = @{Method=$method;Uri="$base/$path";UseBasicParsing=$true}
  if($script:credential){$params.Headers=@{Authorization=('Basic '+[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($script:credential)))}}
  if($null -ne $body){$params.ContentType='application/json; charset=utf-8';$params.Body=[Text.Encoding]::UTF8.GetBytes(($body|ConvertTo-Json -Compress))}
  try {$res=Invoke-WebRequest @params; $status=[int]$res.StatusCode} catch {if(!$_.Exception.Response){throw};$status=[int]$_.Exception.Response.StatusCode;$res=$null}
  if($status -ne $expected){throw "$method $path expected $expected got $status"}
  Write-Host "PASS $method $path $status"
  if($res -and $res.Content){return ($res.Content|ConvertFrom-Json)}
}
$tag=[guid]::NewGuid().ToString('N').Substring(0,8)
$room=@{number=$tag;building='Test';capacity=25}
$a=$null;$b=$null
try {
 $script:credential=""; $null=Req GET rooms $null 401
 $script:credential="viewer:ViewerDemo2026"; $null=Req GET rooms; $null=Req POST rooms $room 403
 $script:credential="operator:OperatorDemo2026"; $null=Req DELETE "rooms/$([guid]::NewGuid())" $null 403
 $script:credential="admin:AdminDemo2026"
 $null=Req GET rooms
 $a=Req POST rooms $room 201
 $null=Req GET "rooms/$($a.id)"
 $room.capacity=30; $null=Req PUT "rooms/$($a.id)" $room 204
 if((Req GET "rooms/$($a.id)").capacity -ne 30){throw 'Room update failed'}
 $null=Req POST rooms $room 409
 $asset=@{name='Test PC';category='Оборудование';inventoryNumber=$tag;quantity=2;status='Исправно';roomId=$a.id}
 $b=Req POST assets $asset 201
 $null=Req GET assets
 $null=Req GET "assets/$($b.id)"
 $asset.quantity=3; $null=Req PUT "assets/$($b.id)" $asset 204
 if((Req GET "assets/$($b.id)").quantity -ne 3){throw 'Asset update failed'}
 $null=Req DELETE "rooms/$($a.id)" $null 409
 $asset.quantity=0; $null=Req PUT "assets/$($b.id)" $asset 400
 $asset.quantity=3;$asset.roomId=[guid]::NewGuid().ToString();$null=Req PUT "assets/$($b.id)" $asset 409
 $null=Req DELETE "assets/$($b.id)" $null 204
 $null=Req GET "assets/$($b.id)" $null 404
 $b=$null
 $null=Req DELETE "rooms/$($a.id)" $null 204
 $null=Req GET "rooms/$($a.id)" $null 404
 $a=$null
 Write-Host 'ALL API CHECKS PASSED'
} finally {if($b){try{$null=Req DELETE "assets/$($b.id)" $null 204}catch{}};if($a){try{$null=Req DELETE "rooms/$($a.id)" $null 204}catch{}}}
