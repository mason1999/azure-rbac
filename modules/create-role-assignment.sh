#! /usr/bin/env bash
az role definition list \
    --query '[].{roleId: name, roleName: roleName}' | jq '. | map(.key = .roleName | .value = .roleId | del(.roleId) | del(.roleName)) | from_entries' \
    > ./role_definitions.json
