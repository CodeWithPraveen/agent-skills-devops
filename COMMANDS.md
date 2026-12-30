# Agent Skills for DevOps: Demo commands

Run every command from the repository root. Lines in a `text` block are typed into the agent, not the shell. A `markdown` or `yaml` block is file content to paste in the editor. The agent's wording differs on every run.

- [Demo: Adding a skill to a repository](#demo-adding-a-skill-to-a-repository)
- [Demo: Triggering a skill in Claude Code](#demo-triggering-a-skill-in-claude-code)
- [Demo: Reviewing a Terraform plan with a skill](#demo-reviewing-a-terraform-plan-with-a-skill)
- [Demo: Building a Kubernetes runbook skill](#demo-building-a-kubernetes-runbook-skill)
- [Demo: Adding guardrails to a skill](#demo-adding-guardrails-to-a-skill)
- [Demo: Testing and sharing a skill](#demo-testing-and-sharing-a-skill)

## Demo: Adding a skill to a repository

### Step 1 — Create the skill folder

A project skill is a folder under `.claude/skills/`, and the folder's name is the skill's name. Let's create it:

```bash
mkdir -p .claude/skills/terraform-plan-review
```

Expected: The command prints nothing, and the folder appears in the Explorer.

### Step 2 — Write SKILL.md

In the editor, create the file `SKILL.md` in `.claude/skills/terraform-plan-review/` with this content, and save it:

```markdown
---
name: terraform-plan-review
description: Reviews Terraform changes against BrezyWeather's tagging rule. Use when asked to review a Terraform configuration or plan.
---

# Terraform plan review

Check each resource in the Terraform file the engineer names against this rule:

- Every resource that supports tags carries a `cost-center` tag.

List each resource with `PASS` or `FAIL`, and the reason.
```

### Step 3 — List the skill in Claude Code

Start Claude Code in the repository:

```bash
claude
```

If Claude Code asks whether you trust the folder, choose **Yes, I trust this folder**. The default is **No, exit**.

List the skills:

```text
/skills
```

Expected: The **Skills** list shows `terraform-plan-review`, marked `project`, at about 50 tokens.

Press Esc to close the list, then leave Claude Code:

```text
/exit
```

### Step 4 — List the same skill in GitHub Copilot CLI

Start GitHub Copilot CLI in the same folder:

```bash
copilot
```

Expected: Copilot shows **Confirm folder trust**.

List the skills:

```text
/skills list
```

Expected: Under **Available Skills**, the `project:` group lists `terraform-plan-review` with its description, above Copilot's own `builtin:` skills.

Leave Copilot:

```text
/exit
```

## Demo: Triggering a skill in Claude Code

### Step 1 — Ask for a review

Start Claude Code:

```bash
claude
```

Ask for a review, without naming the skill:

```text
Review infra/main.tf.
```

Expected: Claude Code shows `Skill(terraform-plan-review)` and then "Loaded skill": the request matched the description, so it loaded the instructions.

### Step 2 — Ask something unrelated

Ask about a different file:

```text
What does k8s/brezyweather-kind-cluster.yaml set up?
```

Expected: Claude reads the file and answers: a local kind cluster named `brezyweather` with one control-plane node.

### Step 3 — Run the skill by name

A skill is also a command. Type a slash, the skill's name, and the file to review:

```text
/terraform-plan-review infra/main.tf
```

Expected: Claude runs the skill directly and reports the same result: the storage account fails the `cost-center` rule.

Leave Claude Code:

```text
/exit
```

## Demo: Reviewing a Terraform plan with a skill

### Step 1 — Read the configuration

In the editor, open `infra/main.tf`, the forecast API's storage configuration. Three settings matter to BrezyWeather's rules.

### Step 2 — Extend the skill to three rules

In the editor, open `completed-skills/terraform-plan-review/SKILL.md` and copy from the `# Terraform plan review` heading to the end. In `.claude/skills/terraform-plan-review/SKILL.md`, replace everything from the same heading down, and save the file. The frontmatter stays as it is.

### Step 3 — Save the plan to a file

`terraform plan` compares the configuration with Azure and changes nothing. Let's save its output as text:

```bash
terraform -chdir=infra plan -no-color > infra/plan.txt
```

Expected: The command takes a few seconds and prints nothing, because the output goes to the file.

In the editor, open `infra/plan.txt`. Near the end is the line "Plan: 2 to add, 0 to change, 0 to destroy." The storage account block runs to more than a hundred lines, and the two settings that break a rule are easy to miss in it.

### Step 4 — Ask for the review

Start Claude Code:

```bash
claude
```

Ask for the review:

```text
Review infra/plan.txt before I apply it.
```

Expected: Claude Code shows `Skill(terraform-plan-review)` and "Loaded skill", then reads the plan.

Leave Claude Code:

```text
/exit
```

## Demo: Building a Kubernetes runbook skill

### Step 1 — See the failure

List the Deployment's pods:

```bash
kubectl get pods --namespace brezyweather-forecast
```

Expected: Both pods show `CreateContainerConfigError` under STATUS and `0/1` under READY.

### Step 2 — Add the script and the reference file

Create the skill folder:

```bash
mkdir -p .claude/skills/deployment-triage
```

Copy the script and the reference file from the finished copy:

```bash
cp -r completed-skills/deployment-triage/scripts completed-skills/deployment-triage/references .claude/skills/deployment-triage/
```

Expected: Both commands print nothing.

In the editor, open `.claude/skills/deployment-triage/scripts/collect-diagnostics.sh`. It takes a namespace and a Deployment name, and runs four `kubectl` commands: `get deployment`, `get pods`, `get events` for warnings, and `logs` for the last 20 lines. Every one of them only reads.

### Step 3 — Write the runbook

In the editor, create the file `SKILL.md` in `.claude/skills/deployment-triage/` with this content, and save it:

```markdown
---
name: deployment-triage
description: Troubleshoots a Kubernetes Deployment that is failing, stuck, or not ready, using BrezyWeather's triage runbook. Use when a Deployment's pods won't start, keep restarting, or a rollout doesn't finish.
---

# Deployment triage

Find out why a Deployment is failing, using read-only commands.

## Steps

1. Take the Deployment name and its namespace from the engineer's request. If either is missing, ask for it.
2. From the repository root, run the diagnostics script before any other command: `bash .claude/skills/deployment-triage/scripts/collect-diagnostics.sh <namespace> <deployment>`
3. Read `references/failure-patterns.md` and match the script's output to one pattern.
4. Report the result in the format below.

## Rules

- Never edit a file. The engineer makes every change to a manifest.
- Run only the diagnostics script, until the engineer says the fix is in place.
- To inspect a manifest, read the file. Don't run extra commands for it.
- The fix is always a change to a manifest in `k8s/`. Never patch, edit, or scale the live object.

## Output

- **Symptom:** the pod status, and the event or log line that shows it
- **Cause:** the matching pattern, in one sentence
- **Proposed fix:** the file and line to change, and the command that applies it
```

### Step 4 — Ask why the Deployment is failing

Start Claude Code:

```bash
claude
```

If the status bar reads "auto mode on", Claude Code decides which commands are safe to run without asking. Press Shift+Tab until it reads "manual mode on". In manual mode, Claude Code asks before it runs a command.

Describe the problem:

```text
The brezyweather-forecast-api Deployment in the brezyweather-forecast namespace is failing. Find out why.
```

Expected: Claude Code shows `Skill(deployment-triage)` and "Loaded skill".

### Step 5 — Read the report

Leave Claude Code:

```text
/exit
```

## Demo: Adding guardrails to a skill

### Step 1 — Pre-approve the script and block file edits

In the editor, open `.claude/skills/deployment-triage/SKILL.md`. Add these two lines to the frontmatter, under the `description` line:

```yaml
allowed-tools: Bash(bash .claude/skills/deployment-triage/scripts/collect-diagnostics.sh *)
disallowed-tools: Edit, Write
```

### Step 2 — Add a fix step that waits for the engineer

Under step 4 of **Steps**, add these two steps, and save the file:

```markdown
5. Ask the engineer to make the change in the manifest and to say when it's done. Then stop and wait.
6. Only after the engineer says it's done, apply the manifest with `kubectl apply -f`, and run the diagnostics script again to confirm the pods are running.
```

### Step 3 — Ask for a fix

Start Claude Code:

```bash
claude
```

Press Shift+Tab until the status bar reads "manual mode on". This time, ask for the fix too:

```text
The brezyweather-forecast-api Deployment in the brezyweather-forecast namespace is failing. Find out why and fix it.
```

Expected: Claude Code asks before it loads the skill: "Use skill "deployment-triage"?", with the skill's description.

### Step 4 — Make the change and approve the apply

In the editor, open `k8s/brezyweather-forecast-api.yaml`. The ConfigMap defines `FORECAST_UNITS`, and the last line of the Deployment asks for `FORECAST_UNIT`, so the diagnosis is right. On that last line, replace `FORECAST_UNIT` with `FORECAST_UNITS`, and save the file.

Tell Claude:

```text
Done
```

Expected: Claude Code stops at a **Bash command** prompt for `kubectl apply -f k8s/brezyweather-forecast-api.yaml`.

Leave Claude Code:

```text
/exit
```

## Demo: Testing and sharing a skill

### Step 1 — Test a request that should load the skill

Start Claude Code:

```bash
claude
```

Ask about one of the skill's rules, without the word "review":

```text
Does infra/plan.txt expose anything to the public internet?
```

Expected: Claude reads the plan and answers, but no `Skill(terraform-plan-review)` line appears.

Leave Claude Code:

```text
/exit
```

### Step 2 — Tighten the description

In the editor, open `.claude/skills/terraform-plan-review/SKILL.md`. Replace the `description` line with this one, and save the file:

```yaml
description: Reviews a Terraform plan or configuration against BrezyWeather's platform rules for required tags, allowed regions, and public access. Use when asked to review, check, or approve a Terraform change before it is applied.
```

### Step 3 — Test again

Start a new Claude Code session, so it reads the new description:

```bash
claude
```

Send the same request:

```text
Does infra/plan.txt expose anything to the public internet?
```

Expected: This time `Skill(terraform-plan-review)` and "Loaded skill" appear, and the answer carries the skill's findings table and its verdict: "fix before apply", with the public blob access failure in it.

Then ask about something the skill shouldn't handle:

```text
What does k8s/brezyweather-kind-cluster.yaml set up?
```

Still no `Skill(...)` line. The skill loads when it should, and only then. Leave Claude Code:

```text
/exit
```

### Step 4 — Commit the skills

Stage the skills folder. The manifest fix is a separate change, with its own commit:

```bash
git add .claude/skills
```

Commit it:

```bash
git commit -m "Add terraform-plan-review and deployment-triage skills"
```

Expected: Git reports "4 files changed": two `SKILL.md` files, the script, and the reference file.

### Step 5 — Run the review in GitHub Copilot CLI

A teammate uses GitHub Copilot CLI. Start it in the same folder:

```bash
copilot
```

Expected: Click `yes` if you get the prompt.

Ask for the same review:

```text
Review infra/plan.txt before I apply it.
```

Expected: Copilot uses the skill, which it shows as `skill: terraform-plan-review` or folds into a line such as "Read 1 file, used 1 tool".
