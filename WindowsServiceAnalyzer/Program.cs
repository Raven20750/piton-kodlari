using System;
using System.Collections.Generic;
using System.Linq;
using System.ServiceProcess;
using System.Management;

Console.WriteLine("--- Gelişmiş Windows Servis Analizörü ---");

try
{
    // Standart servisleri ve aygıt sürücüsü servislerini birleştir
    var allServices = ServiceController.GetServices()
        .Concat(ServiceController.GetDevices())
        .OrderBy(s => s.DisplayName);

    Console.WriteLine($"Toplam {allServices.Count()} servis ve sürücü bulundu. Analiz ediliyor...");
    Console.WriteLine(new string('=', 70));

    foreach (var service in allServices)
    {
        string pathName = "N/A";
        string startMode = "N/A";
        string category = "Bilinmiyor";
        var suspiciousFlags = new List<string>();

        try
        {
            // WMI kullanarak servis detaylarını al
            string query = $"SELECT PathName, StartMode FROM Win32_Service WHERE Name = '{service.ServiceName}'";
            using (var searcher = new ManagementObjectSearcher(query))
            using (var collection = searcher.Get())
            {
                var wmiObject = collection.Cast<ManagementObject>().FirstOrDefault();
                if (wmiObject != null)
                {
                    pathName = wmiObject["PathName"]?.ToString()?.Trim() ?? "N/A";
                    startMode = wmiObject["StartMode"]?.ToString() ?? "N/A";
                }
            }

            // Kategori belirle
            if (!string.IsNullOrEmpty(pathName) && pathName != "N/A")
            {
                if (pathName.StartsWith("C:\\Windows", StringComparison.OrdinalIgnoreCase) ||
                    pathName.StartsWith("\\SystemRoot\\", StringComparison.OrdinalIgnoreCase) ||
                    pathName.ToLower().Contains("system32"))
                {
                    category = "Microsoft";
                }
                else
                {
                    category = "Üçüncü Parti";
                }
            }
            else if (service.ServiceType.HasFlag(ServiceType.KernelDriver) || service.ServiceType.HasFlag(ServiceType.FileSystemDriver))
            {
                category = "Microsoft (Sürücü)";
            }
        }
        catch (ManagementException)
        {
            category = "WMI Sorgusu Başarısız";
        }

        // --- Şüpheli Servis Kontrolleri ---
        if (string.IsNullOrWhiteSpace(service.DisplayName) || service.DisplayName == service.ServiceName)
        {
            suspiciousFlags.Add("Boş veya jenerik görünen ad");
        }

        if (pathName != "N/A")
        {
            if (pathName.Contains("\\Temp\\", StringComparison.OrdinalIgnoreCase))
            {
                suspiciousFlags.Add("Geçici klasörden çalışıyor");
            }
            if (pathName.Contains("\\Users\\", StringComparison.OrdinalIgnoreCase) || pathName.Contains("Documents and Settings", StringComparison.OrdinalIgnoreCase))
            {
                suspiciousFlags.Add("Kullanıcı profilinden çalışıyor");
            }
        }

        // Servis bilgilerini yazdır
        Console.WriteLine($"Görünen Ad: {service.DisplayName}");
        Console.WriteLine($"  Servis Adı:   {service.ServiceName}");
        Console.WriteLine($"  Durum:        {service.Status}");
        Console.WriteLine($"  Başlangıç:    {startMode}");
        Console.WriteLine($"  Yol:          {pathName}");
        Console.WriteLine($"  Kategori:     {category}");

        // Eğer şüpheli bir durum varsa uyar
        if (suspiciousFlags.Any())
        {
            Console.ForegroundColor = ConsoleColor.Yellow;
            Console.WriteLine($"  UYARI:        Potansiyel olarak şüpheli bulundu ({string.Join(", ", suspiciousFlags)})");
            Console.ResetColor();
        }

        Console.WriteLine(new string('-', 70));
    }
}
catch (PlatformNotSupportedException)
{
    Console.WriteLine("Hata: Bu uygulama yalnızca Windows üzerinde çalışmak üzere tasarlanmıştır.");
}
catch (Exception ex)
{
    Console.WriteLine($"Beklenmedik bir hata oluştu: {ex}");
}
