param (
    [switch]$create,
    [switch]$delete
)

if ($create) {
    $input_bicep_param_path = './main.bicepparam'
    $output_json_param_path = './main.json'
    $configuration_file = './input.json'

    az bicep build-params -f "${input_bicep_param_path}" --outfile "${output_json_param_path}"
    $params = Get-Content $output_json_param_path | ConvertFrom-Json -AsHashTable -Depth 100
    $role_assignments = Get-Content $configuration_file | ConvertFrom-Json -AsHashTable -Depth 100 
    $params.parameters.role_assignments.value = $role_assignments

    $params | ConvertTo-Json -Depth 100 > $output_json_param_path
    az stack mg create -m "1e265494-869d-4d1e-8f63-ca8704d33218" --name "test" --location "australiaeast" --template-file "./main.bicep" --parameters $output_json_param_path --action-on-unmanage "deleteAll" --deny-settings-mode "none" --yes
    Remove-Item -Path $output_json_param_path
    exit 0
}

if ($delete) {
    az stack mg delete -m "1e265494-869d-4d1e-8f63-ca8704d33218" --name "test" --action-on-unmanage "deleteAll" --yes
}
