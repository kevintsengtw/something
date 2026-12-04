# ChatGPT Windows x64 離線安裝

這組分割 ZIP 包含 OpenAI 官方的 ChatGPT Windows x64 安裝套件 `ChatGPT.msix` 和離線授權檔 `ChatGPT-License.xml`，適用於使用 Intel 或 AMD 處理器的 64 位元 Windows。安裝時無須開啟 Microsoft Store。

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
