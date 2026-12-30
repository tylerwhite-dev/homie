# Service deployment instructions

When the user asks to deploy or bring up Homelab, Infra, or the whole system, start with the [agent deployment guide](agent-deployment/README.md). Use the [architecture](../architecture.md) to identify dependencies.

- If the request does not name the services to deploy, ask the user which services and nodes they want. You may inspect existing state while waiting. Begin deployment only after the scope is clear.
- When the user has named the services, check access, the current host state, and the inventory. Use the existing service guides and Compose files. Clarify any required shared infrastructure changes outside the agreed scope.
- Follow the order in the deployment guide and preserve existing data on retries. Ask the user for missing information, physical access, or approval when the guide requires it. Continue independent work where possible.
- Run the acceptance checks for each requested service. Report what is running and verified, which checks are pending, and any blocker that needs the user's action.
