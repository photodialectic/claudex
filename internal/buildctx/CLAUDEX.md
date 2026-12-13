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

### Readability

I care more about quickly parsing the code than about it being concise or clever. Readable code limits how much the reader has to hold in their head at once.

- **Keep comprehensions and ternaries simple.** Use a list comprehension only for a quick filter or transform. When it has multiple conditions or steps, or spans multiple lines, write a plain for loop. Don't nest ternaries.
- **Avoid else.** If/else makes the reader hold both branches in mind at once. Set a default first, then override it with an if. In functions, use early returns.
- **Inline single-use constants.** A named constant at the top of a file is hard to read when it's used once or twice, because the reader has to look it up. If a value is used only once or twice, or is unlikely to change, put it inline.
- **Name conditions before combining them.** When an if has multiple conditions, assign each one to a clearly named variable, then combine the variables in the if.

#### Code Examples

##### Avoid complex comprehensions and ternaries

**JavaScript: nested ternary (bad)**

```js
const label = user.isAdmin ? 'admin' : user.isModerator ? 'moderator' : user.isBanned ? 'banned' : 'member';
```

**JavaScript: early returns (good)**

```js
function getRoleLabel(user) {
  if (user.isAdmin) {
    return 'admin';
  }
  if (user.isModerator) {
    return 'moderator';
  }
  if (user.isBanned) {
    return 'banned';
  }
  return 'member';
}
```

**JavaScript: chained array methods doing multiple steps (bad)**

```js
const emails = users.filter(u => u.active).map(u => u.email).filter(e => e && !e.endsWith('@test.com')).map(e => e.toLowerCase());
```

**JavaScript: plain loop once the pipeline gets longer (good)**

```js
const emails = [];
for (const user of users) {
  if (!user.active) {
    continue;
  }
  const email = user.email?.toLowerCase();
  const isTestEmail = email?.endsWith('@test.com');
  if (!email || isTestEmail) {
    continue;
  }
  emails.push(email);
}
```

A single quick filter or map is still fine: `const names = users.filter(u => u.active).map(u => u.name);`

**Python: comprehension with multiple conditions and transforms (bad)**

```python
emails = [user.email.lower() for user in users if user.active and user.email and not user.email.endswith('@test.com')]
```

**Python: plain for loop once the logic has more than one step (good)**

```python
emails = []
for user in users:
    if not user.active or not user.email:
        continue
    email = user.email.lower()
    is_test_email = email.endswith('@test.com')
    if is_test_email:
        continue
    emails.append(email)
```

**Python: chained ternary (bad)**

```python
label = 'admin' if user.is_admin else 'moderator' if user.is_moderator else 'banned' if user.is_banned else 'member'
```

**Python: early returns (good)**

```python
def get_role_label(user):
    if user.is_admin:
        return 'admin'
    if user.is_moderator:
        return 'moderator'
    if user.is_banned:
        return 'banned'
    return 'member'
```

A single quick filter is still fine: `names = [user.name for user in users if user.active]`

##### Avoid else

**JavaScript: if/else (bad)**

```js
function getDiscount(user) {
  let discount;
  if (user.isMember) {
    discount = 0.1;
  } else {
    discount = 0;
  }
  return discount;
}
```

**JavaScript: default, then override (good)**

```js
function getDiscount(user) {
  let discount = 0;
  if (user.isMember) {
    discount = 0.1;
  }
  return discount;
}
```

##### Inline single-use constants

**JavaScript: named constant used once (bad)**

```js
const SLUG_PATTERN = /^[a-z0-9-]+$/;

function isValidSlug(slug) {
  return SLUG_PATTERN.test(slug);
}
```

**JavaScript: value inline (good)**

```js
function isValidSlug(slug) {
  return /^[a-z0-9-]+$/.test(slug);
}
```

##### Name conditions before combining them

**JavaScript: multiple conditions in one if (bad)**

```js
if (user.name === 'nick' && user.mood === 'happy' && !user.isMuted) {
  greet(user);
}
```

**JavaScript: named conditions (good)**

```js
const isNick = user.name === 'nick';
const isHappy = user.mood === 'happy';
const canBeGreeted = !user.isMuted;
if (isNick && isHappy && canBeGreeted) {
  greet(user);
}
```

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
