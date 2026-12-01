$workspaceId = "39ba570f-fadb-4b13-85b3-6938686a4a07"

# Foundry project identity calls the Fabric data agent MCP endpoint and needs read access to the workspace
$principalId = (az resource show -g "rg-fx-agent" --namespace "Microsoft.CognitiveServices" --parent "accounts/fxag-foundry" --resource-type "projects" -n "fxag-foundry-project" --query identity.principalId -o tsv)
$token = (az account get-access-token --resource https://api.fabric.microsoft.com --query accessToken -o tsv)
$body = @{ principal = @{ id = $principalId; type = "ServicePrincipal" }; role = "Viewer" } | ConvertTo-Json

try {
    Invoke-RestMethod -Method Post -Uri "https://api.fabric.microsoft.com/v1/workspaces/$workspaceId/roleAssignments" -Headers @{ Authorization = "Bearer $token" } -ContentType "application/json" -Body $body | Out-Null
    Write-Host "Granted Viewer on workspace to $principalId"
}
catch {
    Write-Host "Role assignment skipped: $($_.ErrorDetails.Message)"
}
