targetScope = 'managementGroup'

param principal_id string
param role_id string
param scope string

var scope_information = split(scope, '/')
var sub_id = scope_information[2]
var rg_name = scope_information[4]
var provider = '${scope_information[6]}/${scope_information[7]}'
var resource_name = scope_information[8]

resource test 'Microsoft.Resources/deployments@2025-04-01' = {
  name: 'nestedDeployment'
  subscriptionId: sub_id
  resourceGroup: rg_name
  properties: {
    mode: 'Incremental'
    template: {
      '$schema': 'https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#'
      contentVersion: '1.0.0.0'
      resources: [
        {
          type: '${provider}/providers/roleAssignments'
          apiVersion: '2020-04-01-preview'
          name: guid(principal_id, role_id, sub_id, rg_name, provider, resource_name, tenant().tenantId)
          properties: {
            roleDefinitionId: '/subscriptions/${sub_id}/providers/Microsoft.Authorization/roleDefinitions/${role_id}'
            principalId: principal_id
            scope: '/subscriptions/${sub_id}/resourceGroups/${rg_name}/providers/Microsoft.Network/virtualNetworks/${resource_name}'
          }
        }
      ]
    }
  }
}
