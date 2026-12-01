# Release Notes: SDAF 3.25.0.0

## Functional Differences

### 1. Microsoft Entra login for virtual machines
- Added optional Microsoft Entra login through `use_entra_login` for deployer,
  workload-zone, and SAP-system VMs.
- Added Linux SSH and Windows login extensions for the applicable VM roles,
  with system-assigned managed identity configuration alongside existing
  user-assigned identities.
- Added workload-zone and SAP-system web application fields and generated
  configuration support for the new login option.

### 2. Web application authentication and configuration
- Added App Service Easy Auth integration and role-based access enforcement
  requiring `SDAF.Administrator` when application authentication is enabled.
- Added application-role manifests and service-principal creation to
  app-registration setup, including assignment-required configuration in
  Azure DevOps project setup.
- Improved authentication logging, role diagnostics, and unauthorized-access
  handling, and added authentication configuration links to setup scripts.
- Corrected uploaded-file listings to use application-file table records
  rather than enumerating all blobs, and tightened repository-backed
  configuration discovery to the expected TFVars path.

### 3. Terraform and networking
- Added `default_outbound_access_enabled` for workload zones and SAP systems,
  including web application fields and generated configuration support.
- Applied the outbound-access setting to managed workload-zone and SAP-system
  subnets.
- Enhanced App Service deployment validation to require an app registration
  and at least one nonempty operator group or identity in
  `app_service_allowed_groups` or `app_service_allowed_identities`.
- Documented the deployer `infrastructure` input and improved logical virtual
  network identifier validation messages.
- Updated Terraform minimum-version declarations to `1.9`.

### 4. SAP system copy and refresh tooling
- Added work-in-progress Ansible roles and demonstration playbooks for SAP
  system discovery, HANA backup creation and upload, and manifest-driven
  backup retrieval and staging.
- Added SAP and database kernel inventory, comparison, and synchronization
  tooling, together with SAP control utilities and Key Vault credential
  retrieval.
- Added checkpointed execution, resume-state tracking, and summary, detail,
  and object logging to Azure Blob Storage.

### 5. Deployment reliability and dependencies
- Corrected the Azure CLI blob-name argument for state-lease operations and
  propagated the control-plane state key during advanced state management.
- Improved platform-specific diagnostics when the deployer Key Vault is
  missing.
- Improved Azure DevOps project-generation output and guarded temporary
  app-registration manifest cleanup.
- Updated Azure SDK, authentication, packaging, and other web application
  dependencies, along with CI security-scanning actions.
- Updated Azure OIDC test mocks for app-registration setup changes.
- Removed the requirement for the Build Service user to be a project administrator, now using the project contributor role instead.
- Removed the SAPDeploymentUtilities module and associated files.

## Notes

- SDAF release version is `3.25.0.0` on `final/beforerelease`.
- Microsoft Entra VM login is opt-in: `use_entra_login` defaults to `false`.
  The new `default_outbound_access_enabled` setting defaults to `true`.
- When application authentication is enabled, operators require the
  `SDAF.Administrator` application role in addition to the App Service
  deployment allowlist configuration.
- SAP system copy and refresh tooling is work in progress, not a completed
  end-to-end copy and refresh workflow.

