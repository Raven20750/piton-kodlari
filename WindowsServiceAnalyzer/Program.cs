using System.ServiceProcess;

Console.WriteLine("Running Windows Services:");

try
{
    var scServices = ServiceController.GetServices();

    var runningServices = scServices.Where(sc => sc.Status == ServiceControllerStatus.Running);

    foreach (var service in runningServices)
    {
        Console.WriteLine($"  {service.ServiceName}");
    }
}
catch (Exception ex)
{
    Console.WriteLine("An error occurred: " + ex.ToString());
}
