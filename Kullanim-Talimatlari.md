# Gelişmiş Arka Plan Hizmet Analiz Betiği Nasıl Kullanılır?

Bu döküman, `Analyze-Services.ps1` PowerShell betiğinin gelişmiş özelliklerini bir Windows bilgisayarında nasıl kullanacağınızı adım adım açıklamaktadır.

## Temel Kurulum ve Çalıştırma

1.  **Betiği Kaydedin:**
    *   `Analyze-Services.ps1` dosyasını bilgisayarınızda kolayca erişebileceğiniz bir yere (örneğin, `C:\Scripts` veya Masaüstü) kaydedin.

2.  **PowerShell'i Yönetici Olarak Başlatın:**
    *   **Başlat** menüsüne tıklayın, `PowerShell` yazın, çıkan "Windows PowerShell" uygulamasına sağ tıklayın ve **"Yönetici olarak çalıştır"** seçeneğini seçin.

3.  **Çalıştırma Politikasını Ayarlayın (Execution Policy):**
    *   PowerShell, güvenlik amacıyla betiklerin çalıştırılmasını kısıtlayabilir. Betiği sorunsuzca çalıştırmak için, açılan PowerShell penceresine aşağıdaki komutu yazıp `Enter`'a basın. Bu komut, yalnızca mevcut oturum için güvenlik politikasını değiştirir.
        ```powershell
        Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
        ```

4.  **Betiğin Bulunduğu Dizine Gidin:**
    *   `cd` komutunu kullanarak betiği kaydettiğiniz klasöre gidin. Örneğin:
        ```powershell
        cd $HOME\Desktop
        ```

## Gelişmiş Özellikler ve Kullanım Örnekleri

Betiğimiz artık hizmetleri filtreleme, sonuçları dışa aktarma ve daha detaylı bilgi sunma yeteneklerine sahiptir.

### Yeni Bilgi Sütunları
Varsayılan çıktı artık aşağıdaki ek bilgileri içerir:
*   `PID`: Hizmetin işlem kimliği.
*   `StartMode`: Hizmetin başlangıç türü (Otomatik, Manuel, vb.).
*   `StartName`: Hizmetin altında çalıştığı kullanıcı hesabı.
*   `SignatureStatus`: Çalıştırılabilir dosyanın dijital imzasının durumu (Geçerli, Geçersiz, İmzasız).

### Kullanım Örnekleri

**1. Varsayılan Analiz**
Tüm Microsoft dışı hizmetleri konsolda listelemek için betiği parametresiz çalıştırın:
```powershell
.\Analyze-Services.ps1
```

**2. Duruma Göre Filtreleme (`-Status`)**
Sadece çalışan (`Running`) Microsoft dışı hizmetleri görmek için:
```powershell
.\Analyze-Services.ps1 -Status Running
```
Sadece durdurulmuş (`Stopped`) olanları görmek için:
```powershell
.\Analyze-Services.ps1 -Status Stopped
```

**3. Sonuçları CSV Olarak Dışa Aktarma (`-ExportCSV`)**
Tüm Microsoft dışı hizmetlerin listesini bir CSV dosyasına kaydetmek için:
```powershell
.\Analyze-Services.ps1 -ExportCSV "C:\Raporlar\hizmet_listesi.csv"
```
*Bu komut, belirtilen yolda `hizmet_listesi.csv` adında bir dosya oluşturacaktır.*

**4. Sonuçları JSON Olarak Dışa Aktarma (`-ExportJSON`)**
Tüm Microsoft dışı hizmetlerin listesini bir JSON dosyasına kaydetmek için:
```powershell
.\Analyze-Services.ps1 -ExportJSON "C:\Raporlar\hizmet_listesi.json"
```

**5. Filtreleme ve Dışa Aktarmayı Birleştirme**
Sadece çalışan hizmetleri bulup sonuçları bir CSV dosyasına aktarmak için:
```powershell
.\Analyze-Services.ps1 -Status Running -ExportCSV "C:\Raporlar\calisan_hizmetler.csv"
```

---
PowerShell penceresini kapattığınızda, Çalıştırma Politikası (Execution Policy) ayarları otomatik olarak eski haline dönecektir.
