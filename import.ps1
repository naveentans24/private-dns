param(
    [string]$ResourceGroup,
    [string]$ZoneName
)

# Get subscription ID
$subscriptionId = az account show --query id -o tsv

Write-Host "`n=== Importing Private DNS Zone ===`n"

$zoneId = "/subscriptions/$subscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.Network/privateDnsZones/$ZoneName"

terraform import azurerm_private_dns_zone.zone $zoneId

Write-Host "`n=== Fetching Record Sets from Azure... ===`n"

$recordsJson = az network private-dns record-set list `
    -g $ResourceGroup `
    -z $ZoneName `
    -o json

$records = $recordsJson | jq -c '.[]'

foreach ($record in $records) {
    $name = ($record | jq -r '.name')
    $type = ($record | jq -r '.type' | awk -F'/' '{print $NF}')

    switch ($type) {

        "A" {
            $id = "/subscriptions/$subscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.Network/privateDnsZones/$ZoneName/A/$name"
            Write-Host "Importing A Record: $name"
            terraform import "azurerm_private_dns_a_record.a_records[\"$name\"]" $id
        }

        "AAAA" {
            $id = "/subscriptions/$subscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.Network/privateDnsZones/$ZoneName/AAAA/$name"
            Write-Host "Importing AAAA Record: $name"
            terraform import "azurerm_private_dns_aaaa_record.aaaa_records[\"$name\"]" $id
        }

        "CNAME" {
            $id = "/subscriptions/$subscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.Network/privateDnsZones/$ZoneName/CNAME/$name"
            Write-Host "Importing CNAME Record: $name"
            terraform import "azurerm_private_dns_cname_record.cname_records[\"$name\"]" $id
        }

        "MX" {
            $id = "/subscriptions/$subscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.Network/privateDnsZones/$ZoneName/MX/$name"
            Write-Host "Importing MX Record: $name"
            terraform import "azurerm_private_dns_mx_record.mx_records[\"$name\"]" $id
        }

        "TXT" {
            $id = "/subscriptions/$subscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.Network/privateDnsZones/$ZoneName/TXT/$name"
            Write-Host "Importing TXT Record: $name"
            terraform import "azurerm_private_dns_txt_record.txt_records[\"$name\"]" $id
        }

        "PTR" {
            $id = "/subscriptions/$subscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.Network/privateDnsZones/$ZoneName/PTR/$name"
            Write-Host "Importing PTR Record: $name"
            terraform import "azurerm_private_dns_ptr_record.ptr_records[\"$name\"]" $id
        }

        "SRV" {
            $id = "/subscriptions/$subscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.Network/privateDnsZones/$ZoneName/SRV/$name"
            Write-Host "Importing SRV Record: $name"
            terraform import "azurerm_private_dns_srv_record.srv_records[\"$name\"]" $id
        }

        "NS" {
            # Skip root NS (Azure default)
            if ($name -eq "@") { continue }

            $id = "/subscriptions/$subscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.Network/privateDnsZones/$ZoneName/NS/$name"
            Write-Host "Importing NS Record: $name"
            terraform import "azurerm_private_dns_ns_record.ns_records[\"$name\"]" $id
        }

        "SOA" {
            Write-Host "Skipping SOA — Azure-managed"
        }

        default {
            Write-Host "Skipping unsupported record type: $type ($name)"
        }
    }
}

Write-Host "`n✔ All possible records imported successfully!"

#.\import-private-dns.ps1 -ResourceGroup "<rg-name>" -ZoneName "<private.dns.zone>"
