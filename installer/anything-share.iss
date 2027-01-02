; anything-share setup (Inno Setup 6). Built by scripts\build-installer.ps1 from build\stage.
; One exe installs everything: the client and service (self-contained, no .NET
; needed), the user-mode radios, awdld + Wintun, the native Rust AirDrop engine
; (anything-share-airdrop.exe), native Rust protocol workers, the register-proxy
; driver, TAP-Windows, firewall rules and the service.
#define AppVersion "1.0.0"

[Setup]
AppId={{4E65DEB3-2B46-4B39-A758-8ED7B3CC9946}
AppName=Anything Share
AppVersion={#AppVersion}
AppPublisher=Anything Share
DefaultDirName={autopf}\Anything Share
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.19041
OutputBaseFilename=AnythingShare-{#AppVersion}-setup
OutputDir=..\build
SolidCompression=yes
WizardStyle=modern
SetupIconFile=../app/assets/anything-share.ico
UninstallDisplayIcon={app}\anything-share.exe
CloseApplications=yes
; [Run] starts the new version in the chosen mode; do not let Setup restart
; the old copy separately (it would not know the chosen mode).
RestartApplications=no

[Languages]
Name: "zh"; MessagesFile: "ChineseSimplified.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "zht"; MessagesFile: "ChineseTraditional.isl"
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "ko"; MessagesFile: "compiler:Languages\Korean.isl"
Name: "ja"; MessagesFile: "compiler:Languages\Japanese.isl"
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"
Name: "uk"; MessagesFile: "compiler:Languages\Ukrainian.isl"
Name: "tr"; MessagesFile: "compiler:Languages\Turkish.isl"

[CustomMessages]
Mcp=AI assistant (MCP)
zh.Mcp=AI 助手 (MCP)
zht.Mcp=AI 助手 (MCP)
ServiceDisabled=anything-share was updated. AirDrop is paused because its Windows service is disabled.%n%nTo use it again, set anything-share AirDrop to Automatic and start it in Windows Services.
zh.ServiceDisabled=anything-share 已更新。Windows 服务仍处于禁用状态，AirDrop 暂停使用。%n%n如需恢复，请在 Windows「服务」中把 anything-share AirDrop 的启动类型改为「自动」并启动。
zht.ServiceDisabled=anything-share 已更新。Windows 服務仍處於停用狀態，AirDrop 暫停使用。%n%n如需恢復，請在 Windows「服務」中把 anything-share AirDrop 的啟動類型改為「自動」並啟動。
zh.Installing=正在安装驱动、TAP 网卡、防火墙规则和 anything-share 服务（约需 1 分钟）…
en.Installing=Installing the Wi-Fi driver, TAP adapter, firewall rules and the Anything Share service (about a minute)…
zh.Failed=Anything Share 的系统组件没有装好：%n%n%1%n%n完整日志：%2
en.Failed=Anything Share's system parts did not install:%n%n%1%n%nFull log: %2
zh.StartNow=启动 Anything Share
en.StartNow=Start Anything Share
zh.Desktop=创建桌面快捷方式
en.Desktop=Create a desktop shortcut
zh.ClashEgress=TUN 模式下自动选择 Clash 出站网卡（需要时启用）
en.ClashEgress=Follow anything-share Wi-Fi in Clash clients (optional for TUN)
zht.Installing=正在安裝驅動程式、TAP 網路介面、防火牆規則及 anything-share 服務（約需 1 分鐘）…
zht.Failed=無法安裝 anything-share 的系統元件：%n%n%1%n%n完整記錄：%2
zht.StartNow=啟動 anything-share
zht.Desktop=建立桌面捷徑
zht.ClashEgress=TUN 模式下自動選擇 Clash 出站網路介面（需要時啟用）
fr.Installing=Installation du pilote, de l’adaptateur TAP, des règles du pare-feu et du service anything-share (environ une minute)…
fr.Failed=Impossible d’installer les composants système de anything-share :%n%n%1%n%nJournal complet : %2
fr.StartNow=Lancer anything-share
fr.Desktop=Créer un raccourci sur le bureau
fr.ClashEgress=Suivre le Wi-Fi de anything-share dans Clash (option pour TUN)
es.Installing=Instalando el controlador, el adaptador TAP, las reglas del firewall y el servicio de Anything Share (aprox. un minuto)…
es.Failed=No se pudieron instalar los componentes del sistema de Anything Share:%n%n%1%n%nRegistro completo: %2
es.StartNow=Iniciar Anything Share
es.Desktop=Crear un acceso directo en el escritorio
es.ClashEgress=Seguir el Wi-Fi de anything-share en Clash (opcional para TUN)
ko.Installing=드라이버, TAP 어댑터, 방화벽 규칙 및 anything-share 서비스를 설치하는 중입니다(약 1분 소요)…
ko.Failed=anything-share 시스템 구성 요소를 설치하지 못했습니다.%n%n%1%n%n전체 로그: %2
ko.StartNow=anything-share 실행
ko.Desktop=바탕 화면 바로 가기 만들기
ko.ClashEgress=Clash에서 anything-share Wi-Fi 자동 선택 (TUN 사용 시 선택 사항)
ja.Installing=ドライバー、TAP アダプター、ファイアウォール規則、anything-share サービスをインストールしています（約 1 分）…
ja.Failed=anything-share のシステムコンポーネントをインストールできませんでした。%n%n%1%n%n完全なログ：%2
ja.StartNow=anything-share を起動
ja.Desktop=デスクトップにショートカットを作成
ja.ClashEgress=Clash で anything-share の Wi-Fi に追従（TUN 利用時のオプション）
ru.Installing=Установка драйвера, адаптера TAP, правил брандмауэра и службы anything-share (около минуты)…
ru.Failed=Не удалось установить системные компоненты anything-share:%n%n%1%n%nПолный журнал: %2
ru.StartNow=Запустить anything-share
ru.Desktop=Создать ярлык на рабочем столе
ru.ClashEgress=Следовать за Wi-Fi anything-share в клиентах Clash (для режима TUN)
ru.ServiceDisabled=anything-share обновлён. AirDrop приостановлен, потому что его служба Windows отключена.%n%nЧтобы снова пользоваться им, выберите для службы anything-share AirDrop тип запуска «Автоматически» и запустите её в «Службах» Windows.
uk.Installing=Встановлення драйвера, адаптера TAP, правил брандмауера та служби anything-share (близько хвилини)…
uk.Failed=Не вдалося встановити системні компоненти anything-share:%n%n%1%n%nПовний журнал: %2
uk.StartNow=Запустити anything-share
uk.Desktop=Створити ярлик на робочому столі
uk.ClashEgress=Стежити за Wi-Fi anything-share у клієнтах Clash (для режиму TUN)
uk.ServiceDisabled=anything-share оновлено. AirDrop призупинено, бо його службу Windows вимкнено.%n%nЩоб знову користуватися ним, установіть для служби anything-share AirDrop тип запуску «Автоматично» і запустіть її в «Службах» Windows.

tr.Mcp=Yapay zekâ asistanı (MCP)
tr.ServiceDisabled=anything-share güncellendi. Windows hizmeti devre dışı olduğundan AirDrop duraklatıldı.%n%nTekrar kullanmak için Windows Hizmetleri’nde anything-share AirDrop hizmetinin başlangıç türünü Otomatik olarak ayarlayın ve hizmeti başlatın.
tr.Installing=Sürücü, TAP bağdaştırıcısı, güvenlik duvarı kuralları ve anything-share hizmeti yükleniyor (yaklaşık bir dakika)…
tr.Failed=anything-share sistem bileşenleri yüklenemedi:%n%n%1%n%nTam günlük: %2
tr.StartNow=anything-share’u başlat
tr.Desktop=Masaüstü kısayolu oluştur
tr.ClashEgress=Clash istemcilerinde anything-share Wi-Fi bağlantısını izle (TUN için isteğe bağlı)

[Tasks]
Name: "desktop"; Description: "{cm:Desktop}"

[Files]
Source: "..\build\stage\*"; DestDir: "{tmp}\anything-share-stage"; Flags: recursesubdirs ignoreversion deleteafterinstall

[Icons]
; The AppUserModelID lets Windows show Anything Share's notifications under its own name.
Name: "{autoprograms}\Anything Share\Anything Share"; Filename: "{app}\anything-share.exe"; AppUserModelID: "anything-share.app"
Name: "{autodesktop}\Anything Share"; Filename: "{app}\anything-share.exe"; AppUserModelID: "anything-share.app"; Tasks: desktop
; One-click rollback: gives the Wi-Fi card back to Windows' driver (restore.ps1).
Name: "{autoprograms}\Anything Share\Anything Share - Restore Windows Wi-Fi"; Filename: "{app}\restore.cmd"; IconFilename: "{sys}\netshell.dll"; IconIndex: 0
; Diagnostic report for local troubleshooting (report.ps1).
Name: "{autoprograms}\Anything Share\Anything Share - Diagnostic Report"; Filename: "{app}\report.cmd"; IconFilename: "{sys}\imageres.dll"; IconIndex: 76

[InstallDelete]
; Versions before 2.7.7 put the shortcuts straight into Programs.
Type: files; Name: "{autoprograms}\anything-share.lnk"
Type: files; Name: "{autoprograms}\anything-share - restore Windows Wi-Fi.lnk"
Type: files; Name: "{autoprograms}\anything-share - diagnostic report.lnk"
; 2.5 and 2.6 also put these two there (#481); the plugin store replaced them.
Type: files; Name: "{autoprograms}\anything-share - enable Clash TUN switching.lnk"
Type: files; Name: "{autoprograms}\anything-share - disable Clash TUN switching.lnk"

[Run]
; Started as the signed-in user: the first start registers the Explorer
; "用 anything-share 发送" menu, Send To and the notification protocol for that user.
Filename: "{app}\anything-share.exe"; Parameters: "{code:GetClientParameters}"; Description: "{cm:StartNow}"; Flags: postinstall nowait skipifsilent runasoriginaluser; Check: ShouldLaunchClient

[UninstallRun]
Filename: "{app}\anything-share-flclash-link.exe"; Parameters: "--disable"; Flags: waituntilterminated skipifdoesntexist runhidden; RunOnceId: "anything-share-clashegress"
Filename: "{app}\anything-share.exe"; Parameters: "--unregister"; Flags: waituntilterminated skipifdoesntexist runhidden; RunOnceId: "anything-share-unregister"
; -Inno keeps the running uninstaller alive and lets Setup remove the shortcuts,
; the Add/Remove Programs entry and its own files after uninstall.ps1 returns.
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -File ""{app}\uninstall.ps1"" -Target ""{app}"" -Inno"; \
  Flags: runhidden waituntilterminated; RunOnceId: "anything-share-uninstall"

[Code]
var
  InstallFailed: Boolean;
  ServiceDisabled: Boolean;

function CommandLineHas(const Switch: String): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 1 to ParamCount do
    if CompareText(ParamStr(I), Switch) = 0 then
      Result := True;
end;

// Windows networking installs do not depend on the AirDrop service.
function LanShareOnlyInstall: Boolean;
begin
  Result := FileExists(ExpandConstant('{app}\lan-share-only'));
end;

function GetClientParameters(Param: String): String;
begin
  if LanShareOnlyInstall then
    Result := '--settings'
  else
    Result := '';
end;

function ClashModuleOn: Boolean;
var
  Json: AnsiString;
begin
  Result := LoadStringFromFile(ExpandConstant('{app}\modules.json'), Json) and (Pos('"clash"', String(Json)) > 0);
end;

function ShouldLaunchClient: Boolean;
begin
  Result := not InstallFailed and (not ServiceDisabled or LanShareOnlyInstall);
end;

// install.ps1 runs in ssPostInstall, after Inno has copied the staging files.
// On failure the error dialog is the final result, not a success page (#845).
function ShouldSkipPage(PageID: Integer): Boolean;
begin
  Result := (PageID = wpFinished) and InstallFailed;
end;

function GetCustomSetupExitCode: Integer;
begin
  if InstallFailed then
    Result := 1
  else
    Result := 0;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Code: Integer;
  Lines: TArrayOfString;
  Err: String;
  LogPath: String;
  LaunchArgs: String;
  StartType: Cardinal;
  Watcher: String;
  WatcherCode: Integer;
  PowerShell: String;
  I: Integer;
begin
  if CurStep <> ssPostInstall then Exit;
  Watcher := ExpandConstant('{app}\anything-share-flclash-link.exe');
  if FileExists(Watcher) then
    if (not ExecAsOriginalUser(Watcher, '--stop', ExpandConstant('{app}'), SW_HIDE, ewWaitUntilTerminated, WatcherCode)) or
        (WatcherCode <> 0) then
      Log('Could not signal the previous Clash TUN watcher.');
  WizardForm.StatusLabel.Caption := CustomMessage('Installing');
  LogPath := ExpandConstant('{commonappdata}\anything-share\install.log');
  // The files are copied by now, so the bar stood full and still for the half
  // minute or more the driver, TAP and service take, and looked stuck (#45):
  // let it run while install.ps1 works.
  WizardForm.ProgressGauge.Style := npbstMarquee;
  PowerShell := ExpandConstant('{win}\sysnative\WindowsPowerShell\v1.0\powershell.exe');
  if not FileExists(PowerShell) then
    PowerShell := ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe');
  try
    if not Exec(PowerShell,
        '-NoProfile -File "' + ExpandConstant('{tmp}\anything-share-stage\install.ps1') +
        '" -Target "' + ExpandConstant('{app}') + '" -Modules auto',
        '', SW_HIDE, ewWaitUntilTerminated, Code) then
      Code := -1;
  finally
    WizardForm.ProgressGauge.Style := npbstNormal;
  end;
  if Code <> 0 then
  begin
    InstallFailed := True;
    // install.ps1 writes UTF-8 (with a BOM); LoadStringFromFile read it as ANSI,
    // which garbled Windows' own Chinese error text and showed the BOM as a stray character.
    Err := '';
    // Before ACL setup succeeds, any old error file or transcript is stale.
    if Code = 935 then
    begin
      Err := 'icacls.exe: ' + ExpandConstant('{commonappdata}\anything-share') + ' (935)';
      LogPath := '-';
    end
    else if LoadStringsFromFile(ExpandConstant('{commonappdata}\anything-share\install-error.txt'), Lines) then
      for I := 0 to GetArrayLength(Lines) - 1 do
        Err := Err + Lines[I] + #13#10;
    Err := Trim(Err);
    if Err = '' then
      Err := 'install.ps1 exit code ' + IntToStr(Code);
    SuppressibleMsgBox(FmtMessage(CustomMessage('Failed'), [Err, LogPath]), mbError, MB_OK, IDOK);
  end
  else
  begin
    // Clash TUN switching stays on after an update when the plugin store had it on.
    if ClashModuleOn and FileExists(Watcher) then
      if not ExecAsOriginalUser(Watcher, '--enable', ExpandConstant('{app}'), SW_HIDE, ewNoWait, Code) then
        Log(Format('Could not enable the Clash TUN watcher (error %d).', [Code]));
    // The Wi-Fi recovery script disables the service; keep it that way (#199).
    if RegQueryDWordValue(HKLM, 'SYSTEM\CurrentControlSet\Services\AnythingShareService', 'Start', StartType) and
        (StartType = 4) and not LanShareOnlyInstall then
    begin
      ServiceDisabled := True;
      Log('AnythingShareService is disabled. Skipping client launch.');
      if not WizardSilent then
        SuppressibleMsgBox(CustomMessage('ServiceDisabled'), mbInformation, MB_OK, IDOK);
    end
    else if WizardSilent then
    begin
      // Non-postinstall [Run] entries execute before this hook copies the new client.
      LaunchArgs := '--background';
      if CommandLineHas('/SHOWAPP') then
        if LanShareOnlyInstall then LaunchArgs := '--settings' else LaunchArgs := '';
      if not ExecAsOriginalUser(ExpandConstant('{app}\anything-share.exe'), LaunchArgs,
          ExpandConstant('{app}'), SW_SHOWNORMAL, ewNoWait, Code) then
        Log(Format('Could not start the installed client (error %d).', [Code]));
    end;
  end;
end;
