---
name: deployment-triage
description: Troubleshoots a Kubernetes Deployment that is failing, stuck, or not ready, using BrezyWeather's triage runbook. Use when a Deployment's pods won't start, keep restarting, or a rollout doesn't finish.
allowed-tools: Bash(bash .claude/skills/deployment-triage/scripts/collect-diagnostics.sh *)
disallowed-tools: Edit, Write
---

# Deployment triage

Find out why a Deployment is failing, using read-only commands.

## Steps

1. Take the Deployment name and its namespace from the engineer's request. If either is missing, ask for it.
2. From the repository root, run the diagnostics script before any other command: `bash .claude/skills/deployment-triage/scripts/collect-diagnostics.sh <namespace> <deployment>`
3. Read `references/failure-patterns.md` and match the script's output to one pattern.
4. Report the result in the format below.
5. Ask the engineer to make the change in the manifest and to say when it's done. Then stop and wait.
6. Only after the engineer says it's done, apply the manifest with `kubectl apply -f`, and run the diagnostics script again to confirm the pods are running.

## Rules

- Never edit a file. The engineer makes every change to a manifest.
- Run only the diagnostics script, until the engineer says the fix is in place.
- To inspect a manifest, read the file. Don't run extra commands for it.
- The fix is always a change to a manifest in `k8s/`. Never patch, edit, or scale the live object.

## Output

- **Symptom:** the pod status, and the event or log line that shows it
- **Cause:** the matching pattern, in one sentence
- **Proposed fix:** the file and line to change, and the command that applies it
