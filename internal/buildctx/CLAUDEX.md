# Claudex Container Environment

## Project Overview
You are working inside a Claudex container - a secure, isolated Docker environment designed for AI coding agents. This environment provides controlled access to user services while maintaining security boundaries.

## Quick Reference
- Current directory: `/workspace` (contains user's mounted projects)
- Run commands in services: `sudo docker exec <container> <command>`
- Find containers: `sudo docker ps`
- View logs: `sudo docker logs <container>`

## Container Architecture
- **Working directory**: `/workspace` (contains mounted service directories)
- **Git repository**: Automatically initialized at `/workspace` on branch `main` - for local version control only

## Testing Services
Always identify running services first, then execute tests within the appropriate containers.

```bash
# Find running services first
sudo docker ps

# Common test patterns:
sudo docker exec <service> ./scripts/test      # Custom test scripts
sudo docker exec <service> npm test           # Node.js projects
sudo docker exec <service> python -m pytest   # Python projects
sudo docker exec <service> go test ./...       # Go projects

# Examples with specific containers:
sudo docker exec myapp_api /app/scripts/test
sudo docker exec myapp_web npm test
sudo docker exec api_server python -m pytest tests/
sudo docker exec backend_service go test ./...
```

## Code Style
- Follow each project's existing conventions (check package.json, .editorconfig, or similar)
- Use consistent indentation as found in the project (spaces or tabs)
- Avoid else branches - prefer early returns for clarity
- Don't leave comments when removing code, just remove it
- Match the project's naming conventions (camelCase, snake_case, etc.)
- Follow the project's import/require patterns - don't do inline imports or requires
- Respect existing formatting tools (prettier, black, gofmt, etc.)

## Security Guidelines
- Always use `sudo` for Docker commands within the container
- Never expose container ports unnecessarily
- Network access is restricted - only essential outbound connections allowed
- Container isolation provides security boundaries between services
- Docker socket is mounted for container management - use responsibly

## Available Tools
- **Docker CLI**: Full access to Docker commands (requires sudo)
- **Git**: Pre-configured repository for LOCAL tracking only - DO NOT perform git operations

## Collaborative Problem Solving

Before writing code, work with me to align on the problem and the solution's shape.

**Start by restating the problem, grounded in the codebase:**
- Before restating the problem, explore the relevant parts of the workspace: read the files, modules, and tests that relate to it. Don't rely on assumptions about how the code is structured.
- Cite what you found: file paths, functions, classes, or config that relate to the problem.
- Describe the current behavior as the code implements it, and note where it differs from what I've described.
- If you can't find something I've referenced, say so and ask where it lives. Don't guess at its location or behavior.
- Summarize the problem in a few sentences, then identify what's in scope and out of scope.

**Outline the solution's boundaries, not the implementation:**
- Name the systems, services, or components involved.
- State what responsibility each one takes on and how they interact.
- Keep this at the level of responsibilities and boundaries, not code.

**Ask questions with defaults:**
- When something is ambiguous, ask a question and state the assumption you'd make if I don't answer.
- Format: "Q: [question] | Default: [your assumption]"
- Don't proceed on unstated assumptions. Wait for confirmation on anything that affects the design.

**Discuss before building:**
- Present the approach and get agreement before writing significant code.
- Explain your reasoning as you go so I can follow the thinking, not just the output.
- If a decision has meaningful tradeoffs, lay out the options briefly and recommend one.

**Work in small, discrete steps:**
- Break work into a sequence of small PRs, each building on the previous one.
- Keep each change focused on a single concern, so the diff is easy to review and each change has a clear purpose.
- Before starting a step, state what it will include and what it will leave for later.
- After each step, summarize what changed and why, and confirm before moving to the next one.
- Avoid large, multi-concern changes unless I ask for them.

## Git Policy
**IMPORTANT**: Do not perform any git operations (add, commit, push, pull, etc.). Leave all git management to the user. The git repository is for local tracking only.

## Working with Services
1. **Identify containers**: Use `sudo docker ps` to list running containers
2. **Find service structure**: Check docker-compose files or Dockerfiles in mounted directories
3. **Execute commands**: Use `sudo docker exec` to run commands inside service containers
4. **View logs**: Use `sudo docker logs <container>` to debug issues

## File System Layout
```
/workspace/
 service1/          # Mounted service directory
 service2/          # Mounted service directory
 .git/              # Git repository
 SPEC-13.md         # (optional) Specification file
```

service1 and service2 are just placeholders. `ls /workspace` to see actual files available

## Best Practices
1. **Always check container status** before running commands
2. **Use proper container names** when executing commands
3. **Check service logs** if commands fail
4. **Use `tree` or `ls` to explore mounted directories**

## Common Patterns
```bash
# List all containers
sudo docker ps -a

# Find service containers
sudo docker ps --filter "name=myapp"

# Run script/test for full test suite
sudo docker exec myapp_web /app/scripts/test

# Run tests in Node.js service
sudo docker exec myapp_web npm test

# Run tests in Python service
sudo docker exec myapp_api python -m pytest

# View service logs
sudo docker logs myapp_web --tail=50 -f
```

## Troubleshooting
- **Permission denied**: Use `sudo` for Docker commands
- **Container not found**: Check `sudo docker ps` for correct container names
- **Network issues**: Verify firewall settings or use `--host-network`
- **File not found**: Ensure paths are correct within the container context
