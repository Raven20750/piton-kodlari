<#
.SYNOPSIS
    Analyzes and lists non-Microsoft services running on a Windows system with advanced filtering and export options.

.DESCRIPTION
    This script retrieves services on the local machine, filters out those published by Microsoft,
    and displays detailed information about the remaining third-party services.
    It can filter services by their status and export the results to CSV or JSON formats.

.PARAMETER Status
    Filters the services by their current status.
    Valid values are 'Running', 'Stopped', or 'All'. The default is 'All'.

.PARAMETER ExportCSV
    Specifies a file path to export the results as a CSV file.

.PARAMETER ExportJSON
    Specifies a file path to export the results as a JSON file.

.EXAMPLE
    .\Analyze-Services.ps1
    Description: Analyzes all non-Microsoft services and displays the results in the console.

.EXAMPLE
    .\Analyze-Services.ps1 -Status Running
    Description: Displays only the non-Microsoft services that are currently running.

.EXAMPLE
    .\Analyze-Services.ps1 -ExportCSV "C:\Temp\non_microsoft_services.csv"
    Description: Exports the full list of non-Microsoft services to a CSV file.

.EXAMPLE
    .\Analyze-Services.ps1 -Status Stopped -ExportJSON "C:\Temp\stopped_services.json"
    Description: Exports a list of non-Microsoft services that are stopped to a JSON file.

.OUTPUTS
    PSCustomObject
    Outputs objects containing detailed information for each non-Microsoft service.
#>
[CmdletBinding()]
param (
    [Parameter(Mandatory = $false, HelpMessage = "Filter services by status (Running, Stopped, All).")]
    [ValidateSet('Running', 'Stopped', 'All')]
    [string]$Status = 'All',

    [Parameter(Mandatory = $false, HelpMessage = "Path to export the results as a CSV file.")]
    [string]$ExportCSV,

    [Parameter(Mandatory = $false, HelpMessage = "Path to export the results as a JSON file.")]
    [string]$ExportJSON
)

Write-Host "Searching for non-Microsoft services. This may take a moment..."

# Build WMI query based on status filter for efficiency
$query = "SELECT Name, DisplayName, State, PathName, ProcessId, StartMode, StartName FROM Win32_Service"
if ($Status -ne 'All') {
    $query += " WHERE State = '$Status'"
}

try {
    $services = Get-CimInstance -Query $query -ErrorAction Stop
}
catch {
    Write-Error "Failed to query services: $_"
    # Exit if we can't get the service list
    return
}

$serviceReports = @()

foreach ($service in $services) {
    # Skip services with empty paths
    if ([string]::IsNullOrWhiteSpace($service.PathName)) {
        continue
    }

    # Extract the executable path from the PathName, which might be quoted or have arguments
    $path = $service.PathName.Trim()
    if ($path.StartsWith('"')) {
        $path = $path.Split('"')[1]
    }
    else {
        # Handle unquoted paths with arguments
        $path = $path.Split(' ')[0]
    }

    # Resolve any environment variables in the path
    try {
        $expandedPath = [System.Environment]::ExpandEnvironmentVariables($path)
    }
    catch {
        # Skip if path is malformed
        continue
    }

    # Check if the file exists before trying to get its signature
    if (-not (Test-Path -Path $expandedPath -PathType Leaf)) {
        continue
    }

    # Get the signature of the executable file
    $signature = Get-AuthenticodeSignature -FilePath $expandedPath -ErrorAction SilentlyContinue

    # Filter out Microsoft services
    if ($null -ne $signature.SignerCertificate -and $signature.SignerCertificate.Subject -like "*Microsoft*") {
        continue
    }

    # Determine signature status
    $signatureStatus = "Not Signed"
    if ($null -ne $signature) {
        # Use the Status property from the signature object
        $signatureStatus = $signature.Status.ToString()
    }

    # Collate the report for this service
    $serviceReports += [PSCustomObject]@{
        Name            = $service.Name
        DisplayName     = $service.DisplayName
        Status          = $service.State
        PID             = $service.ProcessId
        StartMode       = $service.StartMode
        StartName       = $service.StartName
        Path            = $expandedPath
        SignatureStatus = $signatureStatus
    }
}

if ($serviceReports.Count -eq 0) {
    Write-Host "No matching non-Microsoft services found."
}
else {
    Write-Host "Found $($serviceReports.Count) matching non-Microsoft services."

    # Handle output based on user parameters
    if (-not [string]::IsNullOrWhiteSpace($ExportCSV)) {
        try {
            $serviceReports | Export-Csv -Path $ExportCSV -NoTypeInformation -Encoding UTF8 -ErrorAction Stop
            Write-Host "Results successfully exported to $ExportCSV"
        }
        catch {
            Write-Error "Failed to export to CSV: $_"
        }
    }

    if (-not [string]::IsNullOrWhiteSpace($ExportJSON)) {
         try {
            $serviceReports | ConvertTo-Json -Depth 3 | Out-File -FilePath $ExportJSON -Encoding UTF8 -ErrorAction Stop
            Write-Host "Results successfully exported to $ExportJSON"
        }
        catch {
            Write-Error "Failed to export to JSON: $_"
        }
    }

    # If no export parameter is provided, display the results in the console
    if ([string]::IsNullOrWhiteSpace($ExportCSV) -and [string]::IsNullOrWhiteSpace($ExportJSON)) {
        $serviceReports | Format-Table -AutoSize
    }
}
