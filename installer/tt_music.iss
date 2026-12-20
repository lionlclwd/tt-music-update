#define MyAppName "TT MUSIC"
#define MyAppVersion "2.0.4"
#define MyAppBuildNumber "43"
#define MyAppPublisher "TT MUSIC"
#define MyAppExeName "tt_music.exe"
#ifndef MyBuildDir
  #define MyBuildDir "..\build\windows\x64\runner\Release"
#endif

#if GetVersionNumbersString(MyBuildDir + "\tt_music.exe") != MyAppVersion + "." + MyAppBuildNumber
  #error "The Release executable version does not match the installer version. Rebuild Windows Release first."
#endif
#if !FileExists(MyBuildDir + "\folia\bundle_manifest.json") || !FileExists(MyBuildDir + "\folia\beat_this-wgsl.bin") || !FileExists(MyBuildDir + "\folia\htdemucs-wgsl.bin") || !FileExists(MyBuildDir + "\folia\folia_mnn.dll") || !FileExists(MyBuildDir + "\folia\node.exe") || !FileExists(MyBuildDir + "\folia\worker.cjs") || !FileExists(MyBuildDir + "\folia\ffmpeg.exe")
  #error "Missing bundled Folia analysis runtime or models. Rebuild Windows Release first."
#endif
#if !FileExists(MyBuildDir + "\vcruntime140.dll") || !FileExists(MyBuildDir + "\vcruntime140_1.dll") || !FileExists(MyBuildDir + "\msvcp140.dll")
  #error "Missing app-local x64 C++ runtime. Use build_windows_release.bat to prepare the complete bundle."
#endif
#if !FileExists(MyBuildDir + "\quickjs_c_bridge.dll")
  #error "Missing QuickJS runtime. Rebuild Windows Release first."
#endif
#if !FileExists(MyBuildDir + "\kugou\node.exe") || !FileExists(MyBuildDir + "\tt-music.cmd") || !FileExists(MyBuildDir + "\ai-runtime\tt-music.mjs")
  #error "Missing TT MUSIC command line runtime. Rebuild Windows Release first."
#endif
#if !FileExists(MyBuildDir + "\ai-runtime\node_modules\@deepseek-ai\dsh-sandbox-windows-acl\package.json") || !FileExists(MyBuildDir + "\ai-runtime\node_modules\@deepseek-ai\dsh-plugin-market-index\package.json")
  #error "Missing AI work mode runtime. Rebuild the Windows bundle before packaging."
#endif
#if !FileExists(MyBuildDir + "\harness-plugins\node_modules\node-win-x64\bin\node.exe") || !FileExists(MyBuildDir + "\harness-plugins\node_modules\pnpm\bin\pnpm.mjs") || !FileExists(MyBuildDir + "\harness-plugins\node_modules\@deepseek-ai\dsh\lib\profile-boot.js")
  #error "Missing AI plugin runtime. Rebuild the Windows bundle before packaging."
#endif

[Setup]
; 以后所有版本必须保持相同 AppId，才能覆盖升级而不是重复安装
AppId=com.ttmusic.app
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
VersionInfoVersion={#MyAppVersion}.{#MyAppBuildNumber}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\TT MUSIC
DefaultGroupName=TT MUSIC
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\{#MyAppExeName}
OutputDir=..\build\installer
OutputBaseFilename=TT-MUSIC-Setup-{#MyAppVersion}
Compression=lzma2/max
LZMADictionarySize=16384
LZMANumBlockThreads=1
SolidCompression=yes
WizardStyle=modern
SetupIconFile=..\assets\logo.ico
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
CloseApplications=force
RestartApplications=no
SetupLogging=no

[Languages]
Name: "chinesesimp"; MessagesFile: "compiler:Default.isl,Languages\ChineseSimplified.isl"

[Tasks]
Name: "desktopicon"; Description: "创建桌面快捷方式"; GroupDescription: "附加任务："; Flags: unchecked

[Files]
Source: "..\assets\logo.png"; Flags: dontcopy
; 相同的运行时只压缩一次，保留两个组件各自的安装路径。
#define KugouNode MyBuildDir + "\kugou\node.exe"
#define FoliaNode MyBuildDir + "\folia\node.exe"
Source: "{#KugouNode}"; DestDir: "{app}\kugou"; Flags: ignoreversion
#if GetSHA256OfFile(KugouNode) == GetSHA256OfFile(FoliaNode)
Source: "{#KugouNode}"; DestDir: "{app}\folia"; Flags: ignoreversion
#else
Source: "{#FoliaNode}"; DestDir: "{app}\folia"; Flags: ignoreversion
#endif
; Windows AOT 使用 data\app.so。避免混入旧构建的调试快照、旧版酷狗目录和 npm 开发文件。
#define SkipBuild "kernel_blob.bin,*.pdb,*.dill,*.pyc,__pycache__,*.partial,\local-ai\*,\sherpa-onnx*.dll,\onnxruntime*.dll,\data\flutter_assets\.last_build_id,\data\flutter_assets\isolate_snapshot_data,\data\flutter_assets\vm_snapshot_data,\data\kugou,\kugou\node.exe,\folia\node.exe"
#define SkipDev "*.js.map,*.mjs.map,*.cjs.map,*.ts.map,*.mts.map,*.cts.map,*.css.map,*.d.ts,*.d.mts,*.d.cts,*.tsbuildinfo,\harness-plugins\node_modules\node-pty\prebuilds\win32-arm64"
Source: "{#MyBuildDir}\*"; DestDir: "{app}"; Excludes: "{#SkipBuild},{#SkipDev}"; Flags: ignoreversion recursesubdirs sortfilesbyextension

[Icons]
Name: "{autoprograms}\TT MUSIC"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\TT MUSIC"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "启动 TT MUSIC"; Flags: nowait postinstall skipifsilent

[Code]
var
  InstallSurface, InstallFooter, ProgressTrack, ProgressFill: TPanel;
  BrandImage: TBitmapImage;
  BrandText: TNewStaticText;
  ProgressText: TNewStaticText;
  InstallMessage: String;
  CompactInstalling: Boolean;
  WizardLeft, WizardTop, WizardWidth, WizardHeight: Integer;
  WizardBorderStyle: TFormBorderStyle;

procedure InitializeWizard;
begin
  InstallSurface := TPanel.Create(WizardForm);
  InstallSurface.Parent := WizardForm;
  InstallSurface.Visible := False;
  InstallSurface.Align := alClient;
  InstallSurface.BevelOuter := bvNone;
  InstallSurface.ParentBackground := False;
  InstallSurface.StyleElements := [];
  InstallSurface.Color := clBlack;

  ExtractTemporaryFile('logo.png');
  BrandImage := TBitmapImage.Create(WizardForm);
  BrandImage.Parent := InstallSurface;
  BrandImage.BackColor := clBlack;
  BrandImage.Stretch := True;
  BrandImage.PngImage.LoadFromFile(ExpandConstant('{tmp}\logo.png'));

  BrandText := TNewStaticText.Create(WizardForm);
  BrandText.Parent := InstallSurface;
  BrandText.AutoSize := False;
  BrandText.Alignment := taCenter;
  BrandText.StyleElements := [];
  BrandText.Color := clBlack;
  BrandText.Font.Name := 'Microsoft YaHei UI';
  BrandText.Font.Size := 14;
  BrandText.Font.Style := [fsBold];
  BrandText.Font.Color := clWhite;
  BrandText.Caption := '{#MyAppName}';

  InstallFooter := TPanel.Create(WizardForm);
  InstallFooter.Parent := InstallSurface;
  InstallFooter.Align := alBottom;
  InstallFooter.Height := ScaleY(78);
  InstallFooter.BevelOuter := bvNone;
  InstallFooter.ParentBackground := False;
  InstallFooter.StyleElements := [];
  InstallFooter.Color := $00121212;

  ProgressTrack := TPanel.Create(WizardForm);
  ProgressTrack.Parent := InstallFooter;
  ProgressTrack.Align := alTop;
  ProgressTrack.Height := ScaleY(3);
  ProgressTrack.BevelOuter := bvNone;
  ProgressTrack.ParentBackground := False;
  ProgressTrack.StyleElements := [];
  ProgressTrack.Color := $00363636;

  ProgressFill := TPanel.Create(WizardForm);
  ProgressFill.Parent := ProgressTrack;
  ProgressFill.Align := alLeft;
  ProgressFill.Width := 0;
  ProgressFill.BevelOuter := bvNone;
  ProgressFill.ParentBackground := False;
  ProgressFill.StyleElements := [];
  ProgressFill.Color := $0054B91D;

  ProgressText := TNewStaticText.Create(WizardForm);
  ProgressText.Parent := InstallFooter;
  ProgressText.AutoSize := False;
  ProgressText.Alignment := taCenter;
  ProgressText.StyleElements := [];
  ProgressText.Color := InstallFooter.Color;
  ProgressText.Font.Name := 'Microsoft YaHei UI';
  ProgressText.Font.Size := 9;
  ProgressText.Font.Color := $00B3B3B3;
end;

procedure CurPageChanged(CurPageID: Integer);
begin
  if CurPageID = wpInstalling then
  begin
    WizardLeft := WizardForm.Left;
    WizardTop := WizardForm.Top;
    WizardWidth := WizardForm.Width;
    WizardHeight := WizardForm.Height;
    WizardBorderStyle := WizardForm.BorderStyle;
    CompactInstalling := True;

    WizardForm.BorderStyle := bsNone;
    WizardForm.ClientWidth := ScaleX(480);
    WizardForm.ClientHeight := ScaleY(300);
    WizardForm.Left := WizardLeft + (WizardWidth - WizardForm.Width) div 2;
    WizardForm.Top := WizardTop + (WizardHeight - WizardForm.Height) div 2;

    BrandImage.SetBounds((InstallSurface.ClientWidth - ScaleX(128)) div 2,
      ScaleY(30), ScaleX(128), ScaleY(128));
    BrandText.SetBounds(0, ScaleY(160), InstallSurface.ClientWidth, ScaleY(28));
    ProgressText.SetBounds(ScaleX(16), ScaleY(30),
      InstallSurface.ClientWidth - ScaleX(32), ScaleY(24));

    if FileExists(ExpandConstant('{app}\{#MyAppExeName}')) then
      InstallMessage := '正在安装更新'
    else
      InstallMessage := '正在安装 {#MyAppName}';
    ProgressText.Caption := InstallMessage + '…  0%';
    ProgressFill.Width := 0;
    InstallSurface.Visible := True;
    InstallSurface.BringToFront;
  end
  else if CompactInstalling then
  begin
    InstallSurface.Visible := False;
    WizardForm.BorderStyle := WizardBorderStyle;
    WizardForm.Width := WizardWidth;
    WizardForm.Height := WizardHeight;
    WizardForm.Left := WizardLeft;
    WizardForm.Top := WizardTop;
    CompactInstalling := False;
  end;
end;

procedure CurInstallProgressChanged(CurProgress, MaxProgress: Integer);
var
  Caption: String;
  FillWidth, Percent: Integer;
begin
  if MaxProgress <= 0 then Exit;
  if CurProgress < 0 then CurProgress := 0;
  if CurProgress > MaxProgress then CurProgress := MaxProgress;
  { Integer division in Pascal Script drops the fraction before assignment.
    MulDiv scales first with a 64-bit intermediate, even for large bundles. }
  FillWidth := MulDiv(CurProgress, ProgressTrack.ClientWidth, MaxProgress);
  if ProgressFill.Width <> FillWidth then
  begin
    ProgressFill.Width := FillWidth;
    ProgressFill.Update;
  end;
  if CurProgress = MaxProgress then
    Caption := '正在完成安装…  100%'
  else
  begin
    Percent := MulDiv(CurProgress, 100, MaxProgress);
    if Percent >= 100 then Percent := 99;
    Caption := InstallMessage + '…  ' + IntToStr(Percent) + '%';
  end;
  if ProgressText.Caption <> Caption then
  begin
    ProgressText.Caption := Caption;
    ProgressText.Update;
  end;
end;
