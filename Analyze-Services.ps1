<#
.SYNOPSIS
    Analyzes and lists non-Microsoft services running on a Windows system.

.DESCRIPTION
    This script retrieves all services on the local machine, filters out those published by Microsoft,
    and displays detailed information about the remaining third-party services. This can help in
    identifying potentially unwanted or hidden background services.

.OUTPUTS
    PSCustomObject
    Outputs objects containing the Name, DisplayName, Status, and PathName for each non-Microsoft service.
#>
function Analyze-Services {
    Write-Host "Searching for non-Microsoft services. This may take a moment..."

    # Get all services and their properties
    $services = Get-CimInstance -ClassName Win32_Service | Select-Object Name, DisplayName, State, PathName

    $nonMicrosoftServices = @()

    foreach ($service in $services) {
        # Skip services with empty or system paths
        if ([string]::IsNullOrWhiteSpace($service.PathName) -or $service.PathName -like "C:\Windows\system32\*") {
            continue
        }

        # The PathName can be quoted and contain arguments, so we need to extract the executable path.
        $path = $service.PathName
        if ($path.StartsWith('"')) {
            $path = $path.Split('"')[1]
        } else {
            # Handle paths that are not quoted but might have arguments
            $pathParts = $path.Split(' ')
            $executable = $pathParts[0]
            if (Test-Path -Path $executable) {
                $path = $executable
            } else {
                # If the first part isn't a valid path, it might be a system command without full path
                continue
            }
        }

        # Resolve environment variables like %SystemRoot%
        $expandedPath = [System.Environment]::ExpandEnvironmentVariables($path)

        if (-not (Test-Path -Path $expandedPath)) {
            continue
        }

        # Get the signature of the executable file
        $signature = Get-AuthenticodeSignature -FilePath $expandedPath -ErrorAction SilentlyContinue

        # Check if the publisher is not Microsoft
        if ($null -eq $signature.SignerCertificate -or $signature.SignerCertificate.Subject -notlike "*Microsoft*") {
            $nonMicrosoftServices += [PSCustomObject]@{
                Name        = $service.Name
                DisplayName = $service.DisplayName
                Status      = $service.State
                Path        = $expandedPath
            }
        }
    }

    if ($nonMicrosoftServices.Count -eq 0) {
        Write-Host "No non-Microsoft services found."
    } else {
        Write-Host "Found $($nonMicrosoftServices.Count) non-Microsoft services:"
        $nonMicrosoftServices | Format-Table -AutoSize
    }
}

# Run the function
Analyze-Services
