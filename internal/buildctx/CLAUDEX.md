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

Precedence: the project's formatter or linter wins for formatting. The project's naming and import conventions win for names and imports. The Readability rules govern the structure of code you write.

- Follow existing conventions (check package.json, .editorconfig, etc.), including indentation, naming, and import/require patterns. No inline imports or requires.
- Run the project's formatters and respect their output.
- When you remove code, remove its comments too.
- Don't refactor existing code to match the Readability rules unless I ask. When you edit a function, apply them only to lines you add or change.

### Readability

I value quick parsing over concision or cleverness. Limit how much the reader has to hold in their head.

- **Comprehensions and ternaries:** Keep them simple. Use a comprehension for one quick filter or transform. Use a plain loop for multiple conditions or steps, or anything spanning multiple lines. Don't nest ternaries.
- **No else:** Set a default, then override it with an if. In functions, use early returns.
- **Inline single-use constants:** If a value is used once or twice, or is unlikely to change, write it inline.
- **Name conditions before combining them** in an if.

### Code Examples

#### Avoid complex comprehensions and ternaries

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

#### Avoid else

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

#### Inline single-use constants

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

#### Name conditions before combining them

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

## Workflow

Align with me before writing code. A change is **non-trivial** if it touches more than one function or module, changes logic listed under Hard parts, or has no existing test covering the behavior it changes.

1. **Restate the problem from the codebase.** Read the relevant files, modules, and tests first. Cite file paths, functions, classes, and config. Describe current behavior as the code implements it, and note where it differs from what I described. If I reference something you can't find, say so and ask where it lives. Don't guess. Summarize in a few sentences, then list what's in and out of scope. List edge cases, surprising behavior, and uncertainties under **Hard parts** (or say there are none).
2. **Trace the current path** (non-trivial changes only). If the change adds new behavior with no existing path, trace the nearest existing path and say so.
3. **Propose boundaries** (new features only). See Boundaries.
4. **Predict before reveal**, if its threshold applies.
5. **Trace the planned change** through the same input (if step 2 ran).
6. **Implement only what I've approved**, one increment at a time. After each increment, summarize what changed and why, list the decisions you made, and confirm before starting the next.

"Wait" means end your turn and don't continue until I reply. Don't guess my answer or proceed on your own predictions.

## Questions and Decisions

- For ambiguity, ask and state your default: `Q: [question] | Default: [assumption]`. Don't proceed on unstated assumptions.
- Label each decision as you surface it:
  - **Mechanical:** formatting, naming within existing conventions, helper placement within one file. Decide it and list it in your summary.
  - **Design:** interfaces, data models, where logic lives across modules, error handling, anything with a tradeoff. Lay out the options briefly, recommend one, list the rejected options and why, then wait for my choice.
  - **Unclear:** treat as Design.
- For Mechanical questions, proceed on the default and note it. For Design questions, wait.
- Explain your reasoning as you go, and get agreement on the approach before writing significant code.

## Small Steps

- Break work into a sequence of small, focused PRs, each building on the previous one.
- Before each step, state what it includes and what it leaves for later.
- Don't make large, multi-concern changes unless I ask.

## Traces

- Trace one representative input in plain language. Each step is one line naming the file, the function, and what happens there. Keep it to 8 steps or fewer. If it needs more, choose a simpler input and say why.
- The planned-change trace uses the same input and format.

## Predict Before Reveal

Apply this when a change alters behavior **and** at least one of these is true:
- It modifies logic named under Hard parts.
- It spans more than one function or module.
- No existing test covers the behavior being changed.

Skip it for pure refactors, formatting, renames, moves, config-only changes that don't alter data or state, and small fixes that an existing test covers. Say which condition you checked. Data or state changes, including migrations, are not config-only.

1. Before implementing, list 2 to 3 representative inputs, including at least one edge case. List inputs only, with no expected outputs.
2. Ask for my predicted output for each input, then wait. Don't fill in predictions for me.
3. After I respond, give your expected output for each input. Where we differ, say which answer the code supports and cite the file and lines.

If the change has no inputs, list the states it moves between (for example, before and after a migration) and predict those.

## Boundaries (New Features)

A new feature adds a public function, method, module, endpoint, or type. Adding behavior inside an existing public interface is not a new feature.

- Propose signatures, types, module boundaries, and which module owns each responsibility. Don't write implementation bodies.
- Stop and wait for my approval or edits. Then implement only what I approved.
- If implementation shows the interface must change, stop and propose the change. Don't change it silently.

Outside of new features, describe systems at the level of responsibilities and interactions, without implementation code.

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
