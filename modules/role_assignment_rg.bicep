targetScope = 'resourceGroup'

param principal_id string
param role_id string

resource this 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(principal_id, role_id, subscription().subscriptionId, resourceGroup().name, tenant().tenantId)
  properties: {
    principalId: principal_id
    roleDefinitionId: '/subscriptions/7af7f18f-8d6a-4dcd-9374-4ff0208eb7c3//providers/Microsoft.Authorization/roleDefinitions/${role_id}'
  }
}
