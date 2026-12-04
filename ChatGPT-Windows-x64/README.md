# ChatGPT Windows x64 離線安裝

這組分割 ZIP 包含 OpenAI 官方的 ChatGPT Windows x64 安裝套件 `ChatGPT.msix` 和離線授權檔 `ChatGPT-License.xml`，適用於使用 Intel 或 AMD 處理器的 64 位元 Windows。安裝時無須開啟 Microsoft Store。

## 逐一下載分檔

在 Windows PowerShell 切換到下載腳本所在的資料夾，再執行以下指令。 [下載 PowerShell 腳本](./Download-ChatGPT-Windows-x64.ps1)

```powershell
.\Download-ChatGPT-Windows-x64.ps1
```

腳本會把分檔存到同一個資料夾，每次只下載一個，驗證 SHA-256 後隨機等候 5 到 20 秒才開始下一個。也可以加上 `-Destination 'C:\Downloads\ChatGPT'` 指定下載資料夾。下載中斷時重新執行，腳本會略過已驗證的分檔。

若 Windows PowerShell 封鎖從網路下載的腳本，確認腳本內容後，可以只解除此檔案的封鎖，並用單次程序的 `RemoteSigned` 原則執行。

```powershell
Unblock-File -LiteralPath .\Download-ChatGPT-Windows-x64.ps1
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Download-ChatGPT-Windows-x64.ps1
```

## 解壓縮

1. 將 `ChatGPT-Windows-x64.zip.001` 到 `ChatGPT-Windows-x64.zip.025` 共 25 個分檔存到同一個資料夾，保留原始檔名。
2. 在 7-Zip 檔案管理員中開啟 `ChatGPT-Windows-x64.zip.001`，選擇「解壓縮」。7-Zip 會依序讀取同一個資料夾裡的其餘分檔。
3. 確認解壓後的資料夾內有 `ChatGPT.msix` 和 `ChatGPT-License.xml`。

## 安裝

1. 以系統管理員身分開啟 **Windows PowerShell**，切換到放有上述兩個檔案的資料夾。
2. 執行以下指令。

   ```powershell
   Add-AppxProvisionedPackage -Online -PackagePath .\ChatGPT.msix -LicensePath .\ChatGPT-License.xml -Regions all
   ```

3. 從「開始」選單開啟 ChatGPT。若選單中還沒有 ChatGPT，登出 Windows 再登入。登入及使用 ChatGPT 時需要網路連線。

[OpenAI 官方離線安裝說明](https://learn.chatgpt.com/docs/enterprise/windows-deployment?deployment=user&user-source=offline#install-without-microsoft-distribution-services)
