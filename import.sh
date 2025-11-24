#!/bin/bash

RG_NAME="<resource-group>"
ZONE_NAME="<private.dns.zone>"

echo "Importing Private DNS Zone..."
terraform import azurerm_private_dns_zone.zone "/subscriptions/$(az account show --query id -o tsv)/resourceGroups/$RG_NAME/providers/Microsoft.Network/privateDnsZones/$ZONE_NAME"

echo "Fetching record sets..."
RECORDS=$(az network private-dns record-set list -g $RG_NAME -z $ZONE_NAME)

echo "$RECORDS" | jq -c '.[]' | while read -r rs; do
  NAME=$(echo "$rs" | jq -r '.name')
  TYPE=$(echo "$rs" | jq -r '.type' | awk -F'/' '{print $NF}')

  case $TYPE in
    A)
      ID="/subscriptions/$(az account show --query id -o tsv)/resourceGroups/$RG_NAME/providers/Microsoft.Network/privateDnsZones/$ZONE_NAME/A/$NAME"
      echo "terraform import azurerm_private_dns_a_record.a_records[\"$NAME\"] \"$ID\""
      terraform import azurerm_private_dns_a_record.a_records["$NAME"] "$ID"
      ;;
    CNAME)
      ID="/subscriptions/$(az account show --query id -o tsv)/resourceGroups/$RG_NAME/providers/Microsoft.Network/privateDnsZones/$ZONE_NAME/CNAME/$NAME"
      echo "terraform import azurerm_private_dns_cname_record.cname_records[\"$NAME\"] \"$ID\""
      terraform import azurerm_private_dns_cname_record.cname_records["$NAME"] "$ID"
      ;;
    TXT)
      ID="/subscriptions/$(az account show --query id -o tsv)/resourceGroups/$RG_NAME/providers/Microsoft.Network/privateDnsZones/$ZONE_NAME/TXT/$NAME"
      echo "terraform import azurerm_private_dns_txt_record.txt_records[\"$NAME\"] \"$ID\""
      terraform import azurerm_private_dns_txt_record.txt_records["$NAME"] "$ID"
      ;;
    *)
      echo "Skipping unsupported type: $TYPE"
      ;;
  esac
done

echo "✔ Import Completed!"
