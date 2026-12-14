# ChatGPT Windows x64 離線安裝

這組分割 ZIP 包含 OpenAI 官方的 ChatGPT Windows x64 安裝套件 `ChatGPT.msix` 和離線授權檔 `ChatGPT-License.xml`，適用於使用 Intel 或 AMD 處理器的 64 位元 Windows。安裝時無須開啟 Microsoft Store。這組分檔的 MSIX 版本為 `26.1209.5187.0`。

本版於 2026-12-14 從 [OpenAI 的 Windows 部署文件](https://learn.chatgpt.com/docs/enterprise/windows-deployment?deployment=user&user-source=offline#install-without-microsoft-distribution-services) 取得 [x64 MSIX](https://persistent.oaistatic.com/codex-app-prod/ChatGPT-x64.msix) 與 [離線授權檔](https://persistent.oaistatic.com/codex-app-prod/ChatGPT-License.xml)。官方連結會隨新版發布而更新。

## 逐一下載分檔

每版下載腳本都指定該版分檔的 Git 提交版本和 SHA-256 雜湊值。**重新執行舊腳本仍會下載舊版**。更新時請先[檢視新版 PowerShell 腳本](./Download-ChatGPT-Windows-x64.ps1)，再開啟 Windows PowerShell，切換到新的空資料夾，執行下列兩行指令。

```powershell
Invoke-WebRequest -UseBasicParsing -Uri 'https://raw.githubusercontent.com/kevintsengtw/something/refs/heads/main/ChatGPT-Windows-x64/Download-ChatGPT-Windows-x64.ps1' -OutFile '.\Download-ChatGPT-Windows-x64.ps1'
.\Download-ChatGPT-Windows-x64.ps1
```

腳本預設將分檔存到腳本所在的資料夾，每次只下載一個，驗證 SHA-256 後隨機等候 5 到 20 秒才開始下一個。也可以在執行腳本的指令後加上 `-Destination 'C:\Downloads\ChatGPT'` 指定下載資料夾。同一版下載中斷時，只要用相同的下載路徑重跑第二行，腳本就會略過已通過驗證的分檔。

### 出現「未數位簽章」

在同一個 PowerShell 視窗查看目前的執行原則，以及檔案是否帶有網路來源標記 `Zone.Identifier`。在 `RemoteSigned` 下，兩個同樣未簽章的腳本，可能因取得方式不同而有不同的執行結果。 [Microsoft PowerShell 執行原則](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-5.1#manage-signed-and-unsigned-scripts)

```powershell
Get-ExecutionPolicy
Get-Item -LiteralPath '.\Download-ChatGPT-Windows-x64.ps1' -Stream Zone.Identifier -ErrorAction SilentlyContinue
```

如果目前原則是 `RemoteSigned`，而且檔案列出了 `Zone.Identifier`，確認來源後，可解除這個檔案的封鎖並重新執行。 [Microsoft `Unblock-File` 說明](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/unblock-file?view=powershell-5.1)

```powershell
Unblock-File -LiteralPath '.\Download-ChatGPT-Windows-x64.ps1' -ErrorAction Stop
.\Download-ChatGPT-Windows-x64.ps1
```

## 解壓縮

1. 將 `ChatGPT-Windows-x64.zip.001` 到 `ChatGPT-Windows-x64.zip.026` 共 26 個分檔存到同一個資料夾，保留原始檔名。
2. 在 7-Zip 檔案管理員中開啟 `ChatGPT-Windows-x64.zip.001`，選擇「解壓縮」。7-Zip 會依序讀取同一個資料夾裡的其餘分檔。
3. 確認解壓後的資料夾內有 `ChatGPT.msix` 和 `ChatGPT-License.xml`。

解壓縮後，可在該資料夾執行下列指令，比對本版兩個檔案的 SHA-256 雜湊值。若有任何一項不符，請先停止安裝，確認分檔版本並重新解壓縮。

```powershell
Get-FileHash -LiteralPath '.\ChatGPT.msix', '.\ChatGPT-License.xml' -Algorithm SHA256 | Format-List Path, Hash
```

| 檔案 | SHA-256 |
| --- | --- |
| `ChatGPT.msix` | `71ED42793810EFFECEE37660219E158C6AE9B8FBF1233EC30185015CC4D28D8F` |
| `ChatGPT-License.xml` | `C26569DBC30C1F630D49A9BD305B6496B1A467319F495B21D1FC7919D3C0481A` |

## 安裝

套件的最低 Windows 組建版本是 **19041**。可執行 `winver` 查看目前版本。

1. 以系統管理員身分開啟 **64 位元 Windows PowerShell**，切換到解壓後放有 `ChatGPT.msix` 和 `ChatGPT-License.xml` 的資料夾。
2. 執行下列 Windows 內建的 `dism.exe` 指令。`/Online` 指目前正在執行的 Windows，這個步驟可離線完成。 [Microsoft DISM 部署說明](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/dism-app-package--appx-or-appxbundle--servicing-command-line-options?view=windows-11#add-provisionedappxpackage)

   ```powershell
   & "$env:WINDIR\System32\dism.exe" /Online /Add-ProvisionedAppxPackage `
     "/PackagePath:$($PWD.Path)\ChatGPT.msix" `
     "/LicensePath:$($PWD.Path)\ChatGPT-License.xml" `
     /Region:all
   ```

   若此指令回報錯誤，請查看下方的排查步驟。 [安裝指令出錯](#安裝指令出錯)

3. 看到「操作順利完成」後，從「開始」選單開啟 ChatGPT。若選單中還沒有 ChatGPT，登出 Windows 再登入，讓 Windows 為目前帳戶註冊套件。登入及使用 ChatGPT 時需要網路連線。 [Microsoft 帳戶註冊說明](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/dism-app-package--appx-or-appxbundle--servicing-command-line-options?view=windows-11#add-provisionedappxpackage)

若要確認套件是否已註冊，請在使用 ChatGPT 的帳戶執行下列指令。有列出套件名稱和版本即表示該帳戶已註冊。

```powershell
Get-AppxPackage -Name 'OpenAI.Codex' | Select-Object Name, Version
```

[OpenAI 官方離線安裝說明](https://learn.chatgpt.com/docs/enterprise/windows-deployment?deployment=user&user-source=offline#install-without-microsoft-distribution-services)

### 安裝指令出錯

若 Windows 執行安裝時回報「未登錄」，請保留完整錯誤訊息和錯誤碼，並查看同一次安裝的 DISM 記錄。 [Microsoft DISM 指令文件](https://learn.microsoft.com/en-us/powershell/module/dism/add-appxprovisionedpackage?view=windowsserver2025-ps#-logpath)

```powershell
Get-Content -LiteralPath "$env:WINDIR\Logs\DISM\dism.log" -Tail 30
```

#### DISM 回報「類別未登錄」`0x80040154`

若 DISM 記錄在 `CreateImageSession` 顯示 `0x80040154`，表示 Windows 在建立映像工作階段時遇到未登錄的元件類別。此時尚未進入 ChatGPT 套件部署。從這段記錄可以定位失敗階段，但還無法識別是哪個元件類別。 [Microsoft 錯誤碼說明](https://learn.microsoft.com/en-us/windows/win32/com/com-error-codes-1)

以系統管理員身分開啟 64 位元 Windows PowerShell，先執行唯讀檢查。`/Online` 指正在執行的 Windows。 [Microsoft DISM 命令](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/dism-app-package--appx-or-appxbundle--servicing-command-line-options?view=windows-11)

```powershell
& "$env:WINDIR\System32\dism.exe" /Online /Get-ProvisionedAppxPackages
```

**如果能列出套件**，且原本使用的是 OpenAI 文件中的 `Add-AppxProvisionedPackage`，可改用上方的 `dism.exe` 安裝指令。先前以套件 `26.1123.13983.0` 在 Windows 組建 `26200.9457` 測試時，PowerShell 指令回報 `0x80040154`，同一台電腦改用 `dism.exe` 後顯示「操作順利完成」。 [離線安裝步驟](#安裝)

**如果唯讀檢查也回報 `0x80040154`**，代表 DISM 在未載入 ChatGPT 安裝檔的情況下也會失敗。先以管理員身分執行 `sfc.exe /scannow`，等掃描完成後重新啟動 Windows，再執行一次唯讀檢查。 [Microsoft 系統檔案檢查工具](https://support.microsoft.com/en-us/windows/experience/backup-recovery/use-the-system-file-checker-tool-to-repair-missing-or-corrupted-system-files)

若重啟後仍出現同一錯誤，可用相容的 Windows 安裝媒體進行就地修復。從正在執行的 Windows 開啟媒體上的 `setup.exe`，確認能選擇「保留個人檔案和應用程式」再繼續。修復後先確認 DISM 能成功列出套件，再用現有的 MSIX 和授權檔完成離線安裝。 [Microsoft 使用安裝媒體就地修復](https://support.microsoft.com/en-gb/windows/deployment/install-upgrade/reinstall-windows-with-the-installation-media)
