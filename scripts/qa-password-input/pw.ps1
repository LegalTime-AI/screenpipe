# insession
param([string]$Eng='0.5.25',[string]$Run='1',[string]$Browser='chrome')
$O="C:\qa\pw\r\$Eng-$Run"; Remove-Item $O -Recurse -Force -ea 0; New-Item -ItemType Directory -Force $O | Out-Null
$LG="$O\progress.log"
function PG($m){ Add-Content $LG ("{0}`t{1}" -f [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds(), $m) }
trap { PG "ERR $_"; continue }
Add-Type -AssemblyName System.Windows.Forms
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Text;
public class V3 { [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow(); [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
 [DllImport("user32.dll")] public static extern bool SetCursorPos(int x,int y); [DllImport("user32.dll")] public static extern void mouse_event(uint f,uint a,uint b,uint c,UIntPtr e);
 public static void Click(int x,int y){ SetCursorPos(x,y); System.Threading.Thread.Sleep(80); mouse_event(2,0,0,0,UIntPtr.Zero); System.Threading.Thread.Sleep(40); mouse_event(4,0,0,0,UIntPtr.Zero);} 
 public static string T(){ var sb=new StringBuilder(256); GetWindowText(GetForegroundWindow(),sb,256); return sb.ToString(); } }
'@
function wt($p){ $d=(Get-Date).AddSeconds(30); while((Get-Date) -lt $d){ if([V3]::T() -match $p){ Start-Sleep -Milliseconds 900; return } ; Start-Sleep -Milliseconds 250 }; PG "TITLE TIMEOUT $p have=$([V3]::T())" }
function typ($s,$ms=140){ foreach($c in $s.ToCharArray()){ [System.Windows.Forms.SendKeys]::SendWait("$c"); Start-Sleep -Milliseconds $ms } }
function go($page,$t){ [System.Windows.Forms.SendKeys]::SendWait('^l'); Start-Sleep -Milliseconds 400; [System.Windows.Forms.SendKeys]::SendWait("file:///C:/qa/pw/$page{ENTER}"); Start-Sleep 1; wt $t }
Get-Process chrome,msedge,KeePass,legaltime-capture,'LegalTime AI' -ea 0 | Stop-Process -Force; Start-Sleep 2
$exe="C:\qa\pw\eng\$Eng\package\bin\legaltime-capture.exe"; if(-not(Test-Path $exe)){ $exe=(Get-ChildItem "C:\qa\pw\eng\$Eng" -Recurse -Filter *.exe | ? { $_.Name -match 'capture|screenpipe' } | select -First 1).FullName }
PG "exe $exe"
$a=@('record','--port','3041','--data-dir',"$O\data",'--use-all-monitors=true','--disable-pipes','--disable-audio','--disable-telemetry','--disable-snapshot-compaction','--retention-days','0','--retention-mode','all','--ignored-windows=legaltime-no-ignored-window','--uia-passive-apps','outlook','--prioritize-input-latency','--extraction-thread-priority','idle','--pause-extraction-on-input-ms','1000','--idle-capture-interval-ms','10000','--detect-meetings-without-audio')
$p = Start-Process $exe -ArgumentList $a -PassThru -WindowStyle Hidden -RedirectStandardError "$O\eng.err" -RedirectStandardOutput "$O\eng.out"
$d=(Get-Date).AddSeconds(90); while((Get-Date) -lt $d -and -not (Get-NetTCPConnection -LocalPort 3041 -State Listen -ea 0)){ Start-Sleep 2 }; Start-Sleep 8; PG 'engine ready'
$br='C:\Program Files\Google\Chrome\Application\chrome.exe'; if(-not(Test-Path $br)){ $br='C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' }; if($Browser -eq 'edge'){ $br='C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' }; PG "browser $br"
Start-Process $br -ArgumentList "--user-data-dir=$O\cp --disable-session-crashed-bubble --no-first-run --no-default-browser-check --start-maximized file:///C:/qa/pw/login.html"
wt 'Portal Login'
$sc=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $cx=[int]($sc.Width/2); $cy=[int]($sc.Height*0.72)
foreach($n in 1..2){
 go 'notes.html' 'Matter Notes'; PG "note N$n"; typ "Draft lease memo N$n ok"; PG "note-end N$n"; Set-Clipboard "Ordinary clause H$n text"; [System.Windows.Forms.SendKeys]::SendWait('^v'); PG "npaste H$n"; Start-Sleep 3
 go 'login.html' 'Portal Login'; typ 'user'; [System.Windows.Forms.SendKeys]::SendWait('{TAB}'); PG "pw A$n"; typ "Zq7KxA$($n)9Wm"; PG "pw-end A$n"; Start-Sleep 3
 go 'login.html' 'Portal Login'; typ 'user'; [System.Windows.Forms.SendKeys]::SendWait('{TAB}'); Start-Sleep -Milliseconds 1500; PG "pw C$n"; typ "Zq7KxC$($n)9Wm"; PG "pw-end C$n"; Start-Sleep 3
 go 'login.html' 'Portal Login'; typ 'user'; Start-Sleep 1; [V3]::Click($cx,$cy); Start-Sleep -Milliseconds 700; PG "pw D$n"; typ "Zq7KxD$($n)9Wm"; PG "pw-end D$n"; Start-Sleep 3
 go 'step2.html' 'Portal Step Two'; PG "pw E$n"; typ "Zq7KxE$($n)9Wm"; PG "pw-end E$n"; [System.Windows.Forms.SendKeys]::SendWait('{ENTER}'); Start-Sleep 3
 go 'login.html' 'Portal Login'; typ 'user'; [System.Windows.Forms.SendKeys]::SendWait('{TAB}'); Start-Sleep -Milliseconds 1500; Set-Clipboard "Zq7KxG$($n)9Wm"; PG "pw G$n"; [System.Windows.Forms.SendKeys]::SendWait('^v'); Start-Sleep 1; PG "pw-end G$n"; Start-Sleep 3
 go 'login.html' 'Portal Login'; typ 'user' 30; [System.Windows.Forms.SendKeys]::SendWait('{TAB}'); PG "pw F$n"; typ "Zq7KxF$($n)9Wm" 40; PG "pw-end F$n"; [System.Windows.Forms.SendKeys]::SendWait('{ENTER}'); Start-Sleep 1; go 'notes.html' 'Matter Notes'
}
$k=Start-Process C:\qa\pw\KeePass.exe -PassThru; wt 'KeePass'; PG 'vault'; Start-Sleep 5; typ 'vaultnote88'; Start-Sleep 12; PG 'vault-end'
Stop-Process -Id $k.Id -Force; Get-Process chrome,msedge -ea 0 | Stop-Process -Force; Start-Sleep 3
Stop-Process -Id $p.Id -Force; Start-Sleep 3; PG 'done'
