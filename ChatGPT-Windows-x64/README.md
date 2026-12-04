# ChatGPT Windows x64 離線安裝

這組分割 ZIP 包含 OpenAI 官方的 ChatGPT Windows x64 安裝套件 `ChatGPT.msix` 和離線授權檔 `ChatGPT-License.xml`，適用於使用 Intel 或 AMD 處理器的 64 位元 Windows。安裝時無須開啟 Microsoft Store。

## 逐一下載分檔

下載腳本未加上數位簽章。請在 GitHub 檢查腳本內容，將它存到本機資料夾，再開啟 Windows PowerShell 並切換到該資料夾。 [檢視及下載 PowerShell 腳本](./Download-ChatGPT-Windows-x64.ps1)

執行這兩行，先解除這個檔案的下載封鎖，再透過新的 PowerShell 程序啟動腳本。`RemoteSigned` 只套用於這次啟動的程序。 [Microsoft PowerShell 執行原則](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-5.1)

```powershell
Unblock-File -LiteralPath '.\Download-ChatGPT-Windows-x64.ps1' -ErrorAction Stop
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File '.\Download-ChatGPT-Windows-x64.ps1'
```

腳本會把分檔存到同一個資料夾，每次只下載一個，驗證 SHA-256 後隨機等候 5 到 20 秒才開始下一個。也可以在第二行結尾加上 `-Destination 'C:\Downloads\ChatGPT'` 指定下載資料夾。下載中斷時重新執行，腳本會略過已驗證的分檔。

### 仍出現數位簽章錯誤

執行以下指令，查看 `MachinePolicy` 和 `UserPolicy`。

```powershell
Get-ExecutionPolicy -List
```

若生效的群組原則是 `AllSigned`，可請系統管理員以受信任的憑證簽署腳本，或在這個 GitHub 資料夾手動下載 `.001` 至 `.025` 分檔。 [Microsoft PowerShell 數位簽章說明](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_signing?view=powershell-5.1)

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
