---
name: terraform-plan-review
description: Reviews a Terraform plan or configuration against BrezyWeather's platform rules for required tags, allowed regions, and public access. Use when asked to review, check, or approve a Terraform change before it is applied.
---

# Terraform plan review

Review the Terraform plan or configuration the engineer names against BrezyWeather's platform rules. If the engineer names no file, review `infra/plan.txt`.

## Rules

1. **Required tags.** Every resource that supports tags carries `environment`, `owner`, and `cost-center`.
2. **Allowed regions.** Every resource is in `eastus2` or `centralus`.
3. **No public blob access.** A storage account sets `allow_nested_items_to_be_public` to `false`.

## Steps

1. Read the file. Don't run `terraform plan` or `terraform apply`.
2. Check each resource the file creates or changes against every rule.
3. Report the findings in the format below. Don't edit any file.

## Output

A table with one row for each resource and rule:

| Resource | Rule | Result | Detail |
| --- | --- | --- | --- |

`Result` is `PASS` or `FAIL`. Under the table, write one line: `Verdict: ready to apply` when every row passes, or `Verdict: fix before apply` with the number of failures.
