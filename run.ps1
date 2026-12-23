param([ValidateSet('setup','dump','check','plans')] [string]$Task='check',
 [int]$Port=5432, [string]$Role='postgres')
$ErrorActionPreference='Stop'
$env:Path="C:\Program Files\PostgreSQL\18\bin;$env:Path"
$env:PGCLIENTENCODING='UTF8'
$db='dredikk'
$conn=@('-h','127.0.0.1','-p',"$Port",'-U',$Role)
function Invoke-DatabaseTool($tool,[string[]]$parameters){
 & $tool @conn @parameters
 if($LASTEXITCODE -ne 0){throw "$tool failed ($LASTEXITCODE)"}
}
Push-Location $PSScriptRoot
try {
 switch($Task){
 'setup' {
  Invoke-DatabaseTool createdb @('-T','template0','-E','UTF8','--locale=C',$db)
  Invoke-DatabaseTool psql @('-X','-v','ON_ERROR_STOP=1','-d',$db,'-1','-f','db/schema.sql','-f','db/seed.sql','-f','db/indexes.sql','-c','ANALYZE')
 }
 'dump' {
  $out='dredikk-'+(Get-Date -Format yyyyMMdd-HHmmss)+'-'+[guid]::NewGuid().ToString('N').Substring(0,6)+'.sql'
  Invoke-DatabaseTool pg_dump @('--clean','--if-exists','--create','--no-owner','--no-privileges','-E','UTF8','-d',$db,'-f',$out)
  Get-Item $out
 }
 'check' {
  $opts=@('-X','-v','ON_ERROR_STOP=1','-P','pager=off','-d',$db)
  foreach($f in (Get-ChildItem queries/*.sql | Sort-Object Name)){$opts+=@('-f',$f.FullName)}
  Invoke-DatabaseTool psql ($opts+@('-f','db/check.sql'))
 }
 'plans' {Invoke-DatabaseTool psql @('-X','-v','ON_ERROR_STOP=1','-d',$db,'-f','db/plans.sql')}
 }
} finally {Pop-Location}
