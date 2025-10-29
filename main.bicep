targetScope = 'managementGroup'

param role_assignments array

var role_definitions = loadJsonContent('./modules/role_definitions.json')

var v_role_assignment_mg_scope = filter(
  role_assignments,
  assignment => startsWith(assignment.scope, '/providers/Microsoft.Management/managementGroups')
)

var v_role_assignment_sub_scope = filter(
  role_assignments,
  assignment =>
    !startsWith(assignment.scope, '/providers/Microsoft.Management/managementGroups') && length(split(
      assignment.scope,
      '/'
    )) == 3
)

var v_role_assignment_rg_scope = filter(
  role_assignments,
  assignment =>
    !startsWith(assignment.scope, '/providers/Microsoft.Management/managementGroups') && length(split(
      assignment.scope,
      '/'
    )) == 5
)

var v_role_assignment_resource_scope = filter(
  role_assignments,
  assignment =>
    !startsWith(assignment.scope, '/providers/Microsoft.Management/managementGroups') && length(split(
      assignment.scope,
      '/'
    )) == 8
)

module m_role_assignments_mg './modules/role_assignment_mg.bicep' = [
  for assignment in v_role_assignment_mg_scope: {
    scope: managementGroup(split(assignment.scope, '/')[4])
    params: {
      principal_id: assignment.principal_id
      role_id: role_definitions[assignment.role_name]
    }
  }
]

module m_role_assignments_sub './modules/role_assignment_sub.bicep' = [
  for assignment in v_role_assignment_sub_scope: {
    scope: subscription(split(assignment.scope, '/')[2])
    params: {
      principal_id: assignment.principal_id
      role_id: role_definitions[assignment.role_name]
    }
  }
]

module m_role_assignments_rg './modules/role_assignment_rg.bicep' = [
  for assignment in v_role_assignment_rg_scope: {
    scope: resourceGroup(split(assignment.scope, '/')[2], split(assignment.scope, '/')[4])
    params: {
      principal_id: assignment.principal_id
      role_id: role_definitions[assignment.role_name]
    }
  }
]

module m_role_assignments_resource './modules/role_assignment_resource.bicep' = [
  for assignment in v_role_assignment_resource_scope: {
    scope: managementGroup()
    params: {
      principal_id: assignment.principal_id
      role_id: role_definitions[assignment.role_name]
      scope: assignment.scope
    }
  }
]
