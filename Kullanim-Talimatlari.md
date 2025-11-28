# Arka Plan Hizmet Analiz Betiği Nasıl Kullanılır?

Bu döküman, `Analyze-Services.ps1` PowerShell betiğini bir Windows bilgisayarında nasıl çalıştıracağınızı adım adım açıklamaktadır.

## Adımlar

1.  **Betiği Kaydedin:**
    *   `Analyze-Services.ps1` dosyasını bilgisayarınızda kolayca erişebileceğiniz bir yere, örneğin Masaüstü'ne kaydedin.

2.  **PowerShell'i Yönetici Olarak Başlatın:**
    *   Başlat menüsüne tıklayın.
    *   `PowerShell` yazın.
    *   Arama sonuçlarında çıkan "Windows PowerShell" uygulamasına sağ tıklayın ve **"Yönetici olarak çalıştır"** seçeneğini seçin.

3.  **PowerShell Çalıştırma Politikasını (Execution Policy) Kontrol Edin:**
    *   PowerShell, güvenlik amacıyla betiklerin çalıştırılmasını kısıtlayabilir. Mevcut ayarınızı kontrol etmek için açılan PowerShell penceresine aşağıdaki komutu yazıp `Enter`'a basın:
        ```powershell
        Get-ExecutionPolicy
        ```
    *   Eğer komutun çıktısı `Restricted` ise, betiği çalıştırmak için bu politikayı geçici olarak değiştirmeniz gerekmektedir.

4.  **Çalıştırma Politikasını Değiştirin (Gerekirse):**
    *   Betiğin çalışmasına izin vermek için aşağıdaki komutu yazın ve `Enter`'a basın. Bu komut, sadece mevcut PowerShell oturumu için çalıştırma politikasını değiştirir, kalıcı bir değişiklik yapmaz.
        ```powershell
        Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
        ```

5.  **Betiğin Bulunduğu Dizine Gidin:**
    *   `cd` komutunu kullanarak betiği kaydettiğiniz klasöre gidin. Örneğin, betiği Masaüstü'ne kaydettiyseniz, aşağıdaki komutu kullanın:
        ```powershell
        cd $HOME\Desktop
        ```

6.  **Betiği Çalıştırın:**
    *   Betiği çalıştırmak için aşağıdaki komutu yazın ve `Enter`'a basın:
        ```powershell
        .\Analyze-Services.ps1
        ```

7.  **Sonuçları İnceleyin:**
    *   Betik çalışmaya başlayacak ve bilgisayarınızdaki Microsoft'a ait olmayan tüm hizmetleri listeleyecektir. Çıktıda her hizmetin adını, görünen adını, durumunu ve çalıştırılabilir dosyasının yolunu görebilirsiniz.

Pencereyi kapattığınızda, Çalıştırma Politikası (Execution Policy) ayarları otomatik olarak eski haline dönecektir.
