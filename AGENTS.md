# Repository instructions

- Write documentation in English. Use lowercase English names with hyphens for files and directories.
- Use `architecture.md` for shared decisions, links between nodes and services, and the deployment plan.
- Put each service's configuration and instructions in `services/`. If a service needs more than one file, give it a directory with a `README.md` and its configuration files.
- Keep detailed settings in one document and link to it from the others. Update the links when you move a file.
- Do not add passwords, private keys, tokens, or other secrets to the repository. Use placeholders in examples.
- Mark plans and unverified settings as such. Only describe a setting as deployed or tested when that has happened.
- For deployment requests, read [the service deployment instructions](services/AGENTS.md) before taking deployment actions.
- For backup or recovery work, read the [backup agent rules](backup/AGENTS.md).
- For troubleshooting, upgrades or changes to maintenance tools, read the [maintenance agent rules](maintenance/AGENTS.md).
