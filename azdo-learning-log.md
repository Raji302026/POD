# Azure DevOps Learning Log

Owner: Raji
Started: 2026-10-07

## 2026-10-07 - JMESPath queries (the --query syntax of the az CLI)
- What it does: filters and reshapes JSON output. [?result=='failed'] keeps matching rows, and {pipeline:name, branch:branch} picks and renames fields.
- Commands I ran: jp.py -f runs.json "[?result=='failed'].{pipeline:name, branch:branch}" returned build-web (dev) and deploy-api (main).
- What went wrong and how I fixed it: file not found because my terminal was in /workspaces/POD and the file was in ~/cli-practice. Fixed with cd ~/cli-practice, and I use pwd to check my folder.
- How it applies to Robility: filter ~400 pipeline runs for failures and show only name and branch.
- Status: tried (offline practice, not yet against real Azure DevOps)
- Summary line for Webex: Practiced JMESPath filtering and field selection used by the az devops CLI (Azure DevOps automation); mapped to Robility pipeline audit.

## 2026-10-07 - GitHub CLI (gh) workflow runs and --jq filtering
- What it does: gh lists and queries workflow runs from the terminal. --json picks fields and --jq filters them using jq syntax (not JMESPath).
- Commands I ran: gh workflow list; gh run list --limit 5; gh run list --limit 5 --json databaseId,name,conclusion --jq '.[] | select(.conclusion=="failure")' returned 1 failed run; counted failures with length.
- What went wrong and how I fixed it: gh workflow run returned HTTP 403 (Resource not accessible by integration) because the Codespaces token cannot start workflows. Fixed by signing in on github.com and using the Run workflow button on the Actions page. Also had a typo in my first command (should_fail=fals).
- What I noticed: GitHub showed a notice that ubuntu-latest will move to Ubuntu 26 on 2026-10-19. Pinning a version (for example ubuntu-24.04) avoids surprise changes.
- Difference to remember: az --query uses JMESPath; gh --jq uses jq.
- How it applies to Robility: same filter-and-pick pattern for auditing failed pipeline runs; pinning the agent image (vmImage) in Azure DevOps pipelines avoids breakage when latest changes.
- Status: tried (real runs on GitHub; Azure DevOps not yet)
- Summary line for Webex: Practiced GitHub CLI (gh) workflow runs, jq filtering and manual workflow_dispatch triggers (CI/CD automation); mapped to Robility pipeline failure audit.

## 2026-10-07 - Branch protection with a required status check (GitHub ruleset)
- What it does: a ruleset on main requires changes to come through a pull request and requires the build-check status check to pass before merge. This is the GitHub equivalent of an Azure DevOps branch policy with build validation.
- Commands I ran: created pr-check.yml (runs on pull_request, pinned to ubuntu-24.04); opened PR 1 (check passed, merged with gh pr merge 1 --merge); tried git push straight to main (rejected with GH013); opened PR 2 containing the forbidden word (check failed, mergeStateStatus BLOCKED, gh pr merge refused); read the failure with gh run view --log-failed; fixed it, check passed, merged.
- What went wrong and how I fixed it: I left a quote open in a commit message and the terminal showed a > prompt; Ctrl+C cancelled it and I retyped the command. I also noticed gh offers an --admin flag to override a policy, which only works if the bypass list allows it.
- Key learning: the merge commit keeps the branch history (seen with git log --graph). A required check should have run at least once before it can be selected in the ruleset.
- How it applies to Robility: put build validation branch policies on main of shared repos such as pipeline-templates so a broken template cannot merge, and keep the bypass list small.
- Status: proven in a sandbox repo on GitHub; the Azure DevOps equivalent is not yet tried
- Summary line for Webex: Practiced branch protection rulesets with a required status check and PR-based merging on GitHub (branch policies and build validation); mapped to Robility shared pipeline-templates repo.

## 2026-10-07 - Scanning for secrets before pushing to a public repo, and organizing practice files
- What it does: before pushing files to a public repo, search them for passwords, tokens and keys so nothing sensitive is published.
- Commands I ran: gitleaks dir k8s-practice (the tool was not installed in this Codespace); used grep -rniE "password|passwd|token|api[_-]?key|secret|BEGIN .*PRIVATE KEY|AKIA[0-9A-Z]{16}" k8s-practice/ instead; moved 19 manifests into k8s-practice with mkdir and mv; committed them through PR 4 (check passed, merged).
- What went wrong and how I fixed it: gitleaks was missing, so I used grep as a backup. I also mistyped git checkout main. with a dot, stayed on the wrong branch, and fixed it with git checkout main followed by git checkout -B to restart the branch from main.
- Key learning: matches such as secretKeyRef are only names and are fine; a real value is the problem. A secret pushed to a public repo should be treated as leaked even if deleted later, so scan before the first push.
- How it applies to Robility: add a secret-scanning step to PR validation pipelines so credentials are caught before code reaches main.
- Status: tried (sandbox repo)
- Summary line for Webex: Scanned Kubernetes manifests for secrets before publishing and organized them into a repo folder via a protected-branch PR (secret scanning, DevSecOps hygiene); mapped to Robility PR validation pipelines.

## 2026-10-07 - Secret scanning as a required PR check (gitleaks)
- What it does: a second job, secret-scan, runs gitleaks on every pull request and fails the check if it finds a credential. I made it a required check in the ruleset so a leak cannot be merged.
- Commands I ran: added the secret-scan job to pr-check.yml (gitleaks pinned to v8.30.1, runner pinned to ubuntu-24.04); opened PR 6 (both checks passed, merged); added both checks as required in the ruleset in the browser; opened PR 7 with a fake credential in fake-config.txt (secret-scan failed, merge state BLOCKED, gh pr merge refused); closed it with gh pr close 7 --delete-branch instead of merging; added --verbose to the scan so the log names the file that matched.
- What went wrong and how I fixed it: I typed job names as commands by mistake (command not found, harmless); a gh command with a cut-off quote was cancelled with Ctrl+C and retyped; a stale remote branch bookmark was removed with git fetch --prune.
- Key learning: deleting the file in a later commit does not remove a secret from Git history, so the right response is to close the PR, delete the branch and rotate a real credential. Scanning only protects the repo when it is a required check.
- How it applies to Robility: add a secret-scan stage to PR validation pipelines for shared repos and make it a required build policy on main.
- Status: proven in a sandbox repo on GitHub; the Azure DevOps equivalent is not yet tried
- Summary line for Webex: Added a gitleaks secret-scan as a required PR check and proved it blocks a merge containing a fake credential (secret scanning, branch policies, DevSecOps); mapped to Robility PR validation pipelines.

## 2026-10-07 - Environments with required reviewers (deployment approval gate)
- What it does: a job linked to an environment with required reviewers pauses until a reviewer approves. The staging environment has no rules; production requires an approval.
- Commands I ran: created staging and production environments in repo settings (production with a required reviewer); added deploy-demo.yml with deploy-staging and deploy-production (needs: deploy-staging); merged it through PR 9; ran it from the Actions page and approved production with a comment; verified with gh run list, gh run view --json jobs --jq, and gh api .../approvals (state approved, user Raji302026, comment "approved for practice").
- What I noticed: the production job showed a Waiting status until I approved it, and the total run time of 3m50s included the time spent waiting. Approvals are recorded and can be queried through the API.
- What went wrong and how I fixed it: nothing broke in this block. gh workflow run cannot start workflows from Codespaces (403), so I started it from the Actions page.
- Key learning: I left Prevent self-review off so I could approve my own deployment while practicing; on a real team it should be on so a different person approves.
- How it applies to Robility: Azure DevOps environments with approvals and checks gate deployments to SIT and Production, and this is the same pattern.
- Status: proven in a sandbox repo on GitHub; Azure DevOps environments not yet tried
- Summary line for Webex: Configured GitHub environments with required reviewers and ran a two-stage deploy that paused for production approval (deployment gates, approvals); mapped to Robility SIT and Production deployments.

## 2026-10-08 - Reusable workflows with inputs (twin of Azure Pipelines templates)
- What it does: A reusable workflow (`on: workflow_call`) declares inputs, and a caller workflow uses it with `uses:` and `with:`. One shared definition can run many times with different values, the same idea as `template:` with `parameters:` in Azure Pipelines.
- Commands run: created `reusable-build.yml` (inputs `app-name` and `run-tests`) and `call-reusable.yml` (two calls: ticketing-portal with tests, robility-docs without). Merged through PR #11 with both required checks passing, then ran the caller. Verified with `gh run view <id> --json jobs --jq`: "Run tests" was `success` in build-portal and `skipped` in build-docs.
- What went wrong and how I fixed it: nothing failed in this lab. Earlier cleanup typo (trailing dot in the branch name) was fixed by retyping the delete command without it.
- How it applies to Robility: the shared pipeline-templates repo does the same job. Teams call one template with parameters instead of copying YAML, so a fix in one place reaches all callers. Next step is to compare with Azure Pipelines `template:` and `extends`.
- Status: [x] tried
- Summary line for Webex: "Practiced reusable workflows with inputs (twin of Azure Pipelines templates) and verified conditional steps with the GitHub CLI; mapped to Robility shared pipeline templates."

## 2026-10-08 - Variables, secrets and OIDC (twin of variable groups, secret variables and workload identity federation)
- What it does: Repo variables are plain values, secrets are write-only and masked in logs, and OIDC lets a job prove its identity with a short-lived signed token instead of a stored password. Azure trusts the token by matching its issuer and subject.
- Commands run: created variable APP_ENV and secret DEMO_SECRET (fake value), ran vars-and-secrets.yml and saw the variable in plain text and the secret as *** with length 21. Ran oidc-claims.yml with `permissions: id-token: write` and printed only the claims (iss, sub, aud, repository, ref). Merged through PRs #13 and #14.
- What went wrong and how I fixed it: pasted the placeholder `<ID>` and `12345` into `gh run view`, which gave a shell error and HTTP 404. Fixed by running `gh run list` first and using the real run ID. Also ran the log command before clicking Run workflow, which returned "no runs found".
- How it applies to Robility: service connections that use a client secret can expire and break pipelines. Workload identity federation removes the secret. Secret variables in variable groups should be mapped into env explicitly, and the token itself must never be printed.
- Status: [x] tried
- Summary line for Webex: "Practiced repo variables, masked secrets and OIDC token claims (twin of variable groups and workload identity federation); mapped to Robility service connections."

## 2026-10-08 - Azure Pipelines YAML offline: templates, parameters and extends
- What it does: A steps template declares typed parameters (string, boolean, stepList) with defaults and allowed values, and a pipeline inserts it with `- template:`. With `extends:`, the pipeline must run inside a parent template that wraps the team's steps with mandatory ones (for example a secret scan), so teams cannot skip them. `${{ if }}` is a compile-time condition, so a false condition removes the step from the pipeline entirely, unlike a GitHub Actions `if:` which skips at runtime.
- Commands run: wrote azure-pipelines-practice/ with templates/build-steps.yml, azure-pipelines.yml (two template calls with different parameters), templates/secure-pipeline.yml and azure-pipelines-extends.yml. Checked all four files parse as YAML with PyYAML.
- What went wrong and how I fixed it: a long paste was cut off and repeated, leaving the shell mid-heredoc. Fixed with Ctrl+C and `ls` to see which files existed. Limitation: this only proves the YAML syntax is valid. I could not run the pipelines in Azure DevOps, so the schema and behavior are untested.
- How it applies to Robility: the shared pipeline-templates repo can use `extends` so every pipeline gets the same mandatory steps. In Azure DevOps, pair it with a Required template check on environments or service connections so pipelines that do not extend the approved template are blocked.
- Status: [x] read only  [x] tried (syntax only)  [ ] proven in sandbox
- Summary line for Webex: "Wrote Azure Pipelines templates with typed parameters and an extends template that enforces mandatory steps (syntax checked offline); mapped to Robility shared pipeline templates."

## 2026-10-08 - Containers in CI: Dockerfile, SHA tags and Trivy image scan gate
- What it does: A Dockerfile packages an app into an image, and a container is a running copy of that image. A CI workflow builds the image on every PR, tags it with the commit SHA so each image is traceable to its code, and scans it with Trivy, failing the job on fixable HIGH and CRITICAL CVEs.
- Commands run: wrote docker-practice/ (nginx:1.27-alpine with one HTML file), built and ran it locally and tested with curl, then added .github/workflows/docker-build.yml with a build step and a Trivy scan (aquasec/trivy:0.57.1, severity CRITICAL,HIGH, --ignore-unfixed, --exit-code 1). The scan failed on libxml2, musl, nghttp2-libs and zlib in the old base layer. Added `RUN apk upgrade --no-cache` to the Dockerfile and the scan passed. Merged through PR #18.
- What went wrong and how I fixed it: the first scan failed as intended, and I read the CVE table (package, CVE, installed version, fixed version). Running Trivy locally pegged the Codespace CPU and re-downloaded the database each time because of --rm, and returned exit code 2 with no results table, which I did not diagnose. I used CI as the source of truth instead. I also used the placeholder 12345 instead of a real run ID and got HTTP 404; fixed with `gh run list` first.
- How it applies to Robility: the container inventory and VAPT work. A scan gate stops images with known fixable CVEs from reaching deployment, and SHA tags make rollbacks traceable. apk upgrade is a quick fix, but a newer pinned base image is the cleaner long-term fix because builds stay reproducible.
- Status: [x] tried
- Summary line for Webex: "Built a container image in CI with SHA tags and a Trivy vulnerability gate, fixed failing CVEs, and merged through a protected PR; mapped to Robility container inventory and VAPT remediation."

## 2026-10-08 - Dependabot and CodeQL (dependency and code scanning)
- What it does: Dependabot watches dependencies and opens PRs to update them. Version updates are controlled by .github/dependabot.yml, and security updates and alerts are turned on in repo settings. CodeQL default setup scans the repo for code problems, and for this repo it scans the workflow files themselves.
- Commands run: added .github/dependabot.yml (weekly updates for github-actions and the docker folder) and merged it through PR #20. Dependabot opened PR #21 (nginx 1.27-alpine to 1.31-alpine) and PR #22 (actions/checkout 4 to 7) within minutes. Reviewed each with `gh pr view`, `gh pr checks` and `gh pr diff`, merged both, then ran call-reusable and docker-build by hand to prove the untested workflows still passed. Enabled CodeQL default setup in the browser. Its first run completed successfully in 44 seconds.
- What went wrong and how I fixed it: tested removing `apk upgrade` after the nginx bump (PR #23). The Trivy gate failed on 2 fixable HIGH CVEs (libexpat and pcre2) even in the newer base image, so I closed the PR without merging and kept the workaround. `gh api` for code scanning alerts returned HTTP 403 because the Codespace token cannot read security data. I did not check the CodeQL alert count or the Dependabot alerts page, so those results are not recorded here.
- How it applies to Robility: Dependabot-style updates for shared actions and base images would keep ~400 pipelines current, but major version bumps like checkout 4 to 7 need a diff review and a test run first. A newer base image does not guarantee a clean scan, so keep the image scan gate.
- Status: [x] tried
- Summary line for Webex: "Set up Dependabot and CodeQL, reviewed and merged dependency update PRs, and verified with an image scan gate; mapped to Robility pipeline and container maintenance."

## 2026-10-08 - Release strategies: canary with verify, promote and rollback
- What it does: A canary release sends a small share of traffic to the new version, checks its health, and then either promotes it to everyone or rolls back. In GitHub Actions I built it with job dependencies (`needs`), a production environment approval, and a rollback job with `if: failure()`. The Azure Pipelines version is a `deployment` job with `strategy: canary`, `increments`, lifecycle hooks (preDeploy, deploy, routeTraffic, postRouteTraffic) and `on: failure` and `on: success`.
- Commands run: wrote .github/workflows/deploy-canary.yml with a simulated health input and merged it through PR #25. Ran it three times from the browser. The healthy run had canary, verify and promote succeed and rollback skipped. I rejected the approval on a second healthy run. The unhealthy run had verify fail, rollback succeed and promote skipped. Checked every result with `gh run view <id> --json jobs --jq`. Also wrote azure-pipelines-practice/azure-pipelines-canary.yml.
- What went wrong and how I fixed it: my first paste of the workflow file was cut off and the heredoc broke, so I deleted the file and pasted it in three smaller parts. My second run was healthy because the box was still ticked, so it waited for approval, and `gh run cancel` returned HTTP 403 because the Codespace token cannot change runs, so I rejected it in the browser. Inputs go through env instead of directly inside run, to avoid script injection. The Azure YAML was checked as YAML only and not run in Azure DevOps, and PyYAML shows the `on` key as True, which is a library quirk.
- How it applies to Robility: production releases on Robility could use a canary or rolling strategy with a health check and an automatic rollback, instead of an all-at-once deploy. The environment approval stays as the gate before promotion.
- Status: [x] tried (GitHub), [x] read only (Azure YAML, syntax checked offline)
- Summary line for Webex: "Built and tested a canary release with health verification, approval-gated promotion and automatic rollback in GitHub Actions, and wrote the Azure Pipelines canary strategy YAML; mapped to Robility release practices."

## 2026-10-08 - Faster pipelines: matrix builds and caching, measured
- What it does: A matrix runs the same job for several values at the same time on separate runners, so wall-clock time drops. A cache saves a slow step's output, such as installed dependencies, and restores it on the next run. The Azure Pipelines equivalents are `strategy: matrix` with `maxParallel`, and the `Cache@2` task.
- Commands run: wrote .github/workflows/speed-test.yml with three jobs (sequential, matrix, cached) using sleep to simulate work, merged through PR #27 and ran it twice from the browser. Measured each job with `gh run view <id> --json jobs --jq` using startedAt and completedAt. Sequential took 62 to 63 seconds, each matrix job took 22 to 24 seconds (about 2.7 times faster in wall-clock time for the same work), and the cached job took 34 seconds on a miss and 4 seconds on a hit.
- What went wrong and how I fixed it: the total workflow time was 1m7s in both runs because the sequential job set the overall time, so the workflow total hid the differences. I measured per-job durations instead. I also miscounted the file lines when checking the paste, but the job list check was correct. The work is simulated with sleep, so real builds will differ.
- How it applies to Robility: pipeline optimization across ~400 pipelines. Matrix builds shorten runs but use more parallel capacity, so check the agent pool size and parallel job limit first. Caching package restores saves time on every run, and the results should be measured per job, not by total time.
- Status: [x] tried
- Summary line for Webex: "Measured matrix builds and caching against a sequential baseline (about 2.7x faster wall-clock, cache saved 30s per run); mapped to Robility pipeline optimization."

## 2026-10-08 - Runner security and Actions hardening (self-hosted and ephemeral runners)
- What it does: Self-hosted runners execute workflow code on your own machine, so they are risky on public repos where fork pull requests can try to run code. Ephemeral runners take one job and are discarded, so no state or credentials carry over. Actions Runner Controller on Kubernetes creates a fresh pod per job. Repo-level settings reduce the risk: approval for outside contributors' workflows and a read-only default GITHUB_TOKEN.
- Commands run: checked repo visibility with `gh repo view --json visibility` (PUBLIC), so I did not register a runner. Set the Actions settings in the browser: approval required for external contributors' workflows, read-only default workflow permissions, and no permission for Actions to approve pull requests. Verified the token permissions a real job received by reading the "GITHUB_TOKEN Permissions" section of the job log with `gh run view <id> --log | grep`: only Contents, Metadata and Packages read.
- What went wrong and how I fixed it: the settings API returned HTTP 403 because the Codespace token cannot read admin settings, so I verified through a job log instead. I again pasted a placeholder run ID (1234) instead of the real one. The job log shows the default is read-only now, but it does not show whether it was changed today, and it cannot show the fork approval setting, so that one is checked on the settings page only.
- How it applies to Robility: this feeds the AKS ephemeral agents spike. Ephemeral agents avoid state leaking between pipelines, and the same least-privilege rules apply to agent pools and service connections in Azure DevOps. I did not run a real self-hosted runner, so this is read only for runners.
- Status: [x] read only (runners), [x] tried (settings hardening)
- Summary line for Webex: "Reviewed self-hosted and ephemeral runner security and hardened Actions settings (read-only token, outside contributor approval); mapped to the Robility AKS ephemeral agents spike."

## 2026-10-14: Infrastructure as Code with Terraform

What it does:
- Terraform describes infrastructure in files, then previews (plan) and creates (apply) it. A state file maps the code to what exists.
- Practiced with the built-in terraform_data resource, so nothing was created in any cloud.

Commands run:
- terraform init, fmt, validate, plan, plan -var="environment=prod", apply, then plan again (No changes).
- git check-ignore -v terraform.tfstate to prove state is not committed.
- Added a terraform-check PR workflow (fmt -check, init -backend=false, validate).

What went wrong:
- I typed the RUNID placeholder literally in gh run view. Fixed by using the real ID from gh run list.
- I said a plan would show the output value, but it shows (known after apply) until apply.

Proof the gate works:
- I pushed a badly formatted line on purpose. terraform-check failed (fmt exit code 3), the other checks stayed green.
- I ran terraform fmt locally, removed the test line, and the check passed again.

Robility application:
- Same pattern for Azure resources: fmt and validate on every PR, plan reviewed before approval, apply only from main after an environment approval.
- State would live in a remote backend (Azure storage account with locking), never in Git.
- Required checks must not use path filters, or PRs that skip the filter wait forever.

Honest limits:
- No real Azure resources, no remote backend, and no Bicep yet. Apply ran only on a built-in resource.

Status: done.

Webex summary: Practiced Terraform (init, validate, plan, state) and added a Terraform validation check to the PR pipeline gate.

## 2026-10-14: Infrastructure as Code with Bicep

What it does:
- Bicep is Azure's own language for infrastructure. It compiles to an ARM template (JSON) that Azure deploys. It has no state file because Azure Resource Manager tracks what is deployed.
- Wrote a storage account with param, var, resource and output, plus secure settings: HTTPS only, TLS 1.2 minimum, no public blob access.

Commands run:
- bicep --version, bicep lint, bicep build, and head on the compiled storage.json.
- Added a bicep-check PR workflow (install Bicep, lint, build).
- Changed the environment default to an invalid value (qa) and bicep build failed with BCP033, caught by the @allowed decorator before any deployment.

What went wrong:
- az was not installed in the Codespace. I used the standalone Bicep CLI instead, which is enough for lint and build.

Terraform vs Bicep:
- Terraform: multi-cloud, has a state file, preview with plan.
- Bicep: Azure only, no state file, preview with az deployment group what-if.

Robility application:
- Same PR-gate pattern for Azure resources: lint and build on every PR so invalid templates cannot merge.
- Secure defaults (TLS, no public access) can be enforced in the template, which also supports VAPT remediation.

Honest limits:
- Nothing was deployed. what-if was not run because there is no Azure subscription in this lab.

Status: done.

Webex summary: Practiced Bicep (lint, build, parameter validation) and added a Bicep validation check to the PR pipeline gate.

## 2026-10-14: Kubernetes debugging (pod failures)

What it does:
- Practiced the debug routine on a local kind cluster: kubectl get pods (status), describe (events), logs, and logs --previous for crashes.
- Reproduced three failures: ImagePullBackOff, CrashLoopBackOff, Pending.

Commands run:
- kind create cluster, kubectl apply, get, describe, logs, set image, rollout restart, delete.
- ImagePullBackOff: the event showed a DNS i/o timeout to registry-1.docker.io, not only a bad tag. A valid tag failed too, so the cause was the node network, not the manifest.
- CrashLoopBackOff: logs showed "fatal: DB_URL is not set" and describe showed Exit Code 1. Fixed by adding the env value in the manifest and re-applying.
- Pending: the event showed Insufficient cpu and memory because the pod requested 64 CPU and 256Gi.

What went wrong:
- kind load docker-image failed with "content digest not found" (multi-architecture image). Fixed by docker save --platform linux/amd64 and kind load image-archive.
- I interrupted kind create cluster with Ctrl+C by typing while it was still pulling the node image; deleting and recreating it fixed that.
- kubectl was pointing at an old cluster until the new context was set.

Debug routine to remember:
- get pods for status, describe pod for the Events section, logs for the app output, logs --previous for a crashed container.
- ImagePullBackOff: wrong tag, registry login, or network/DNS. Read the event text.
- CrashLoopBackOff: read the logs and exit code.
- Pending: read the scheduler event (Insufficient cpu or memory, taints, or an unbound volume).

Robility application:
- Same routine applies to Harmony and other containers: check status, events and logs before changing anything, then fix the cause in the manifest or pipeline and redeploy.

Honest limits:
- Local kind cluster only. No AKS, no ingress, and no production incident handled this way.

Status: done.

Webex summary: Practiced Kubernetes troubleshooting (ImagePullBackOff, CrashLoopBackOff, Pending) using describe and logs on a local cluster.

## 2026-10-14: Observability with Prometheus alert rules

What it does:
- Prometheus scrapes metrics from targets on an interval and stores them. The up metric is 1 when a target is reachable and 0 when it is not.
- Alert rules are code: an expression plus a for: duration. An alert moves from inactive to pending to firing.
- promtool (inside the Prometheus image) validates rules and config before they run.

Commands run:
- docker pull prom/prometheus, promtool check rules and check config via docker run.
- Started Prometheus in a container and queried the HTTP API with curl (up, /api/v1/rules, /api/v1/alerts).
- Added a fake target on port 9999. up went to 0 and TargetDown went pending then firing.
- Added a prometheus-check PR workflow (promtool check rules and check config).
- Broke an alert expression on purpose (up ==). promtool failed locally and in CI with a parse error naming the file, line, group and rule; the other checks stayed green. Fixed it and the check passed.

What went wrong:
- The alert did not fire right away. Rules are evaluated every evaluation_interval (default 1 minute), so pending then firing took a couple of minutes even with for: 15s.
- The alert summary text said "5 minutes" after I changed the rule to 15s. Annotations should not hard-code durations.
- curl prints no final newline, so the next prompt landed on the same line; adding echo after curl fixes it.
- The check uses prom/prometheus:latest. It should be pinned to a version or digest so a new release cannot change the check silently.

Concepts for interviews:
- Metrics, logs and traces are the three pillars; metrics for trends and alerts, logs for detail, traces for request paths.
- SLI is what you measure (for example the percentage of successful pipeline runs), SLO is the target (for example 99 percent), SLA is the promise to a customer with consequences.
- Alert on symptoms (target down, restarts, error rate), not on every CPU spike, and use a for: time to avoid noisy alerts.

Robility application:
- Alerts for container restarts (CrashLoopBackOff from the Kubernetes lab) and for agent or service targets going down, validated in the PR like any other code.

Honest limits:
- Prometheus ran locally against itself and one fake target. No Alertmanager, no Grafana, and no Azure Monitor or KQL (no subscription in this lab).

Status: done.

Webex summary: Practiced Prometheus alert rules (scrape, up metric, pending and firing alerts) and added a promtool validation check to the PR pipeline gate.

## 2026-10-15: Git for interviews (conflicts, rebase, revert, reflog)

What it does:
- Practiced on a throwaway local repo (not the real repo) so main was never at risk.
- Merge keeps the branch history and adds a merge commit; rebase replays commits on top of the latest main for a straight line, and rewrites the commit IDs.
- revert adds a new commit that undoes an earlier one and is safe on shared branches; reset --hard moves the branch back and discards changes, so it is only for local work.
- reflog records where HEAD has been, so a commit that looks lost after reset can usually be recovered.

Commands run:
- Created two branches that changed the same line, merged them, and got CONFLICT (content). Read the markers (HEAD side, =======, other side), edited the file to the final value, checked no markers remained with grep, then git add and git commit.
- git rebase main on a feature branch; the commit ID changed (5306f42 to 29307fe) and the history became a straight line.
- Committed a mistake, undid it with git revert HEAD, and saw both commits remain in history.
- Made a commit, destroyed it with git reset --hard HEAD~1, found it with git reflog, and restored it with git reset --hard HEAD@{1}.

What went wrong:
- Nothing failed this time. The conflict was created on purpose, and the first reflog attempt just needed me to read the entries before restoring.

Interview answers:
- Merge vs rebase: merge preserves history, rebase gives a linear history; never rebase commits others already have.
- Reset vs revert: revert is safe on shared branches because it adds a commit; reset rewrites history, so use it only on local work.
- If I think I lost a commit: git reflog, find the commit, then git reset --hard to that entry or create a branch at it.
- Merge conflict routine: read the markers, decide the final content (ask the authors if unsure), remove all markers, git add, git commit. git merge --abort is the safe exit.

Robility application:
- Same routine applies to pipeline YAML conflicts in the shared pipeline-templates repo; protected branches and pull requests mean mistakes are undone with revert, not force pushes.

Honest limits:
- Practiced locally in a scratch repo. No force push, no remote history rewrite, and no team conflicts.

Status: done.

Webex summary: Practiced Git for DevOps work (merge conflicts, rebase, revert, reset and reflog recovery) in a safe scratch repo.

## 2026-10-15: Reviewing Dependabot major version PRs

What it does:
- Dependabot opened two weekly PRs: hashicorp/setup-terraform 3 to 4 and actions/cache 4 to 6. Both were major version bumps, so I reviewed them instead of merging on green checks alone.

Commands run:
- gh pr list, then gh pr view, gh pr checks and gh pr diff for each PR. Read the release notes for breaking changes, checked the diff was a one-line version change, and checked which checks actually exercised the changed action.
- setup-terraform v4: the only breaking change is the Node.js 24 runtime, fine on GitHub-hosted runners. terraform-check ran the new version and passed, so merged.
- actions/cache v6: no breaking change listed for the inputs I use. The only workflow using it (speed-test) is manual, so the green PR checks did not prove it works. Merged, then ran speed-test from the browser and the cached job passed.

What went wrong:
- I once ran gh pr checks without a PR number while on main and got "no pull requests found"; the number is needed when not on the PR branch.

Robility application:
- Same review habit for Azure DevOps task versions and shared template changes: read what changed, check the runtime requirement on self-hosted agents, and verify with a real run when no check covers the change.

Honest limits:
- The v5 release notes were cut off in my output, so I could not read every intermediate release. Checks only prove what they run.

Status: done.

Webex summary: Reviewed and merged Dependabot major version updates after checking release notes, diffs and a manual verification run.

## 2026-10-15: Azure Monitor and KQL basics

What it does:
- Azure Monitor stores logs in a Log Analytics workspace, in tables such as Heartbeat and KubePodInventory. KQL reads like a pipeline: start with a table and pipe through where, summarize, project, order by and take.
- where filters rows (filter raw columns before summarize), summarize groups and aggregates, and a where after summarize filters on the computed value, like HAVING in SQL. ago(1h) means one hour back.

Commands run:
- Wrote five queries in kql-practice/queries.kql: failed pipelines per day (example table), containers restarting more than 3 times, servers with no heartbeat for 10 minutes, top 5 computers by heartbeat count, and pods with more than 5 restarts in 24 hours.

What went wrong:
- Fill-in-the-blank text pasted into the terminal went into the file literally (twice), so I removed those lines with head -n and added the finished queries.
- The project operator in my last query was redundant, because summarize already outputs only the grouped and computed columns.

Robility application:
- The same questions map to alerts: which pipelines fail most, which containers keep restarting (like the CrashLoopBackOff lab), and which servers stopped reporting.

Honest limits:
- No Azure subscription or Log Analytics workspace, so none of these queries were run. PipelineRuns is an example table, not a built-in one. Table and column names should be checked against a real workspace.

Status: done.

Webex summary: Learned Azure Monitor and KQL basics and wrote five practice queries for pipeline failures, container restarts and server heartbeats.

## 2026-10-15: Kubernetes deployments, probes and rollbacks

What it does:
- Deployment keeps the desired number of pods and replaces failed ones; Service gives the pods one stable address and sends traffic only to ready pods.
- Readiness probe decides whether a pod gets traffic; liveness probe decides whether a container is restarted. Requests are reserved by the scheduler; limits are the maximum a container may use.

Commands run:
- kubectl apply of a 2-replica nginx Deployment with probes and resource limits plus a Service; checked get pods, get svc and get endpoints.
- Rolling update with kubectl set env; rollout status and rollout history showed revisions.
- Bad update (image tag that does not exist): rollout stalled at 1 of 2 new replicas, the old pods kept serving and the endpoints still listed both IPs. kubectl rollout undo restored the working version.
- Pod with a failing readiness probe stayed Running 0/1 and was kept out of the Service endpoints. Pod with a failing liveness probe was killed and restarted repeatedly and reached CrashLoopBackOff although nginx itself was healthy.

What went wrong:
- The first paste of the Deployment manifest was cut off and the kubectl apply line ended up inside the file, so I removed the file and pasted it again in two smaller parts.
- kubectl rollout undo warned that it does not update the last-applied annotation; the manifest file and the cluster no longer matched.
- The nginx image could not be pulled by the cluster node (DNS timeout), so I loaded it with docker save --platform linux/amd64 and kind load image-archive.

Interview answers:
- Zero-downtime deployment: a rolling update with readiness probes. Old pods keep serving until new pods are ready, and a failed rollout stalls instead of causing an outage.
- Rollback: kubectl rollout undo (or revert the Git commit and redeploy, which keeps Git as the source of truth).
- Readiness vs liveness: readiness controls traffic, liveness controls restarts. A wrong liveness probe can put a healthy app into CrashLoopBackOff, so check describe events as well as logs.

Robility application:
- Same checks for containerised services: probes and resource limits in manifests, and roll back by reverting the commit and letting the pipeline redeploy.

Honest limits:
- Local kind cluster only. No AKS, no ingress, no autoscaling, and no real production rollback.

Status: done.

Webex summary: Practiced Kubernetes deployments (Service, probes, resource limits, rolling update and rollback) on a local cluster.

## 2026-10-15: Terraform modules, environments and the moved block

What it does:
- A module is a reusable folder of Terraform code with variables as inputs and outputs as results. One module (terraform-modules/app) was called twice from terraform-envs, for dev and prod, with different inputs.
- terraform plan shows what would change; the state maps module and resource addresses to real resources.

Commands run:
- terraform init, fmt, validate, plan, apply for a root that calls the module twice; terraform state list and terraform output.
- Renamed module "prod" to "production". The plan wanted to destroy module.prod and create module.production (1 to add, 1 to destroy), because the state knew the resource only by its old name.
- Added a moved block (from module.prod to module.production). The plan became 0 to add, 0 to change, 0 to destroy, the resource ID stayed the same, and terraform apply recorded the move in the state.
- Extended the terraform-check workflow: fmt -check -recursive for all folders, then init -backend=false and validate for each root folder.

What went wrong:
- After renaming the module, terraform plan failed with "Module not installed". A new module name needs terraform init again.
- The first plan after the rename looked harmless in the code but would have destroyed and recreated the resource, which is why the plan must be read in review.

Interview answers:
- Several environments: one module called per environment with different inputs (or separate state per environment), so the same code is reused and only variables differ.
- Renaming safely: use a moved block or terraform state mv; otherwise Terraform destroys the old address and creates the new one.
- State for a team: a remote backend (for example an Azure storage account with locking), never in Git. Also read the plan in the pull request and apply only from main after approval.

Robility application:
- Same shape as shared pipeline templates: one reviewed module, many environments, and checks that block bad changes before merge.

Honest limits:
- Used the built-in terraform_data resource only. No real Azure resources, no remote backend, and no import or workspace practice.

Status: done.

Webex summary: Practiced Terraform modules for dev and prod, the moved block for safe renames, and extended the PR check to validate all Terraform folders.

## Module 13: Secure pipeline template with extends (Oct 15)

**What it does:** An `extends` template locks the pipeline structure (pool, stages, mandatory steps). Teams pass only a `stepList` parameter, so they cannot remove the secret scan or the compliance step.

**Commands run:**
- Read `azure-pipelines-extends.yml` (consumer) and `templates/secure-pipeline.yml` (enforcer).
- Replaced the echo placeholder with a real gitleaks scan via docker.
- Added `condition: always()` to the compliance step so it runs even when a team step fails.
- Checked the YAML parses with Python (4 steps found).

**What went wrong:** I wrote `gh pr checks NN --watch` with a placeholder instead of the PR number 41. Fixed by using the real number.

**Robility application:** Shared templates in pipeline-templates can be made mandatory with an extends template, so security steps cannot be skipped by individual teams.

**Honest limits:**
- Not run in Azure DevOps (no access from the work network). Only YAML parsing was checked.
- None of the GitHub checks cover this folder, so green checks prove nothing about it.
- Enforcing that teams must use the template needs the "Extends template required check" on the environment or service connection, which is a portal setting, not YAML.
- The gitleaks image uses `latest`, which should be pinned in real use.

**Status:** Template updated, PR #41.

**Webex summary:** Extended the Azure Pipelines secure template: real secret scan, compliance step always runs. Reviewed how extends and required checks enforce it.

## Module 14: Terraform state commands (Oct 15)

**What it does:** State is how Terraform maps code to real objects. The state commands fix that mapping without touching the real objects.

**Commands run (in a scratch folder outside the repo):**
- `terraform state list` and `terraform state show` to inspect what is tracked.
- Renamed a resource in code only. The plan showed 1 to destroy and 1 to add.
- `terraform state mv` moved the state entry to the new name. The plan then showed no changes and the id stayed the same.
- `terraform state rm` made Terraform forget a resource without deleting it. The plan then wanted to create it again, because the code still declared it.
- `terraform import` adopted the object back into state.

**What went wrong:** I expected `No changes` after the import. The plan showed an in-place update, because `terraform_data` keeps `input` only in state, so the import could not bring it in. Lesson: after an import, read the first plan carefully and reconcile code and real settings before applying.

**Robility application:** If a Terraform resource is renamed or moved into a module, a plan that shows destroy plus create must be stopped in review. Fix it with a `moved` block in the PR, or `state mv` when the code cannot change.

**Interview answers:**
- Rename shows destroy and create: do not apply. Add a `moved` block, or run `state mv`, then confirm the plan says no changes.
- `state rm` does not delete real resources. The code must also be changed, or the resource is created again as a duplicate.
- `import` adopts an existing object, but the first plan can still show differences. Read them before applying.

**Honest limits:**
- Done on the built-in `terraform_data` resource with local state, not on real Azure resources.
- No remote backend, locking or workspaces were used.
- Back up real state before any `state mv` or `state rm`.

**Status:** Lab done in a scratch folder and cleaned up, PR pending.

**Webex summary:** Practised Terraform state commands: state list/show, state mv for renames, state rm and import. Learned to stop destroy-and-create plans in review.

## Module 15: Helm chart with per-environment values (Oct 15)

**What it does:** A Helm chart packages Kubernetes manifests as templates with placeholders. One chart serves every environment, and a values file per environment changes only what differs.

**Commands run:**
- `helm create webapp` generated a starter chart.
- `helm lint` checked the chart for errors.
- `helm template demo webapp` rendered the final YAML locally, with no cluster. The release name filled the `{{ }}` placeholders.
- Created `values-dev.yaml` (1 replica) and `values-prod.yaml` (3 replicas), then rendered both and compared them with `diff`. Only the replica count differed.
- Added `helm-check.yml` so every PR lints and renders the chart for each environment.
- Pushed a deliberately broken values file. `helm-check` failed (the other 7 checks stayed green). Fixed with `git revert`, not a reset, because the bad commit was already pushed.

**What went wrong:** I expected `[ERROR]` output from lint, but Helm failed earlier while parsing the YAML. The image tag was empty by default and silently fell back to the chart `appVersion`, so I set the tag explicitly in each values file.

**Robility application:** The same pattern fits many services with the same shape: one chart, with a values file per environment (Development, Testing, SIT, Production). A CI check that lints and renders each values file catches broken charts before deployment.

**Interview answers:**
- Helm vs raw manifests: templates remove copy-paste between environments, and a values file shows exactly what differs.
- How to review a chart change: render with `helm template` for each environment and diff the output.
- Chart versioning: bump `version` when the chart changes, and `appVersion` for the app.

**Honest limits:**
- Nothing was installed on a cluster. Only lint and template were used, so no `helm install`, `upgrade` or `rollback` was practised.
- No chart repository, OCI registry or dependency charts were used.
- `helm-check` is not a required check in the ruleset yet.
- Starter-chart files such as the ingress, hpa and httproute templates were left unmodified.

**Status:** Chart and CI check added, PR #43.

**Webex summary:** Built a Helm chart with dev and prod values, rendered and compared them locally, and added a CI check that fails on a broken chart.

## Module 16: Helm release lifecycle on kind (Oct 15)

**What it does:** Helm tracks every install and upgrade as a numbered revision, so a bad release can be rolled back without redeploying by hand.

**Commands run:**
- Created a kind cluster and loaded `nginx:1.27-alpine` with `docker save` and `kind load image-archive`, because the node cannot reach Docker Hub.
- `helm install web helm-practice/webapp -f values-dev.yaml` gave revision 1 with 1 pod.
- `helm upgrade` with `values-prod.yaml` gave revision 2 and scaled to 3 pods.
- Upgraded with a tag that does not exist and `--wait --timeout 40s`. It failed (revision 3), the 3 old pods kept serving, and revision 2 stayed deployed.
- `helm rollback web 2` created revision 4 (`Rollback to 2`). Failed revisions stay in history.
- Repeated the bad upgrade with `--atomic`. Helm rolled back by itself to the last good revision (4) with no one watching.

**What went wrong:** I expected `ErrImagePull` on the broken pod, but it was still in `ContainerCreating` when I looked. `helm uninstall` at the end failed with "cluster unreachable" because kubectl had no current context. I did not find out why. Deleting the cluster removed the release anyway.

**Robility application:** For a service deployed to Development and Testing, `helm upgrade --atomic --timeout` in a pipeline stage gives a safe default: a release that never becomes ready is rolled back automatically, and the history records why.

**Interview answers:**
- Upgrade fails halfway: with `--wait` or `--atomic`, Helm marks the revision `failed`. The old pods keep serving until the new ones are ready.
- Rollback: `helm rollback RELEASE REVISION` creates a new revision, so history is never rewritten.
- `--wait` only reports failure. `--atomic` also rolls back for you, which suits pipelines.
- Always set `--timeout`, or a stuck release hangs the pipeline for a long time.

**Honest limits:**
- Local kind cluster only, one release, one namespace, an nginx image from the local machine.
- No Helm repository, OCI registry, chart dependencies or Helm hooks.
- No AKS, no Azure DevOps deployment task and no Helm secrets or values from Key Vault.
- A rollback restores the Kubernetes objects but never data, so databases need their own backup plan.

**Status:** Lab done and cluster deleted, PR pending.

**Webex summary:** Practised the Helm release lifecycle on kind: install, upgrade, failed upgrade, manual rollback and automatic rollback with --atomic.

## Module 17: Pinning tool versions (Oct 15)

**What it does:** An unpinned `latest` tag means a CI check can start failing one day with no change in our code. Pinning makes every run use the same tool version, and upgrades become a reviewed change.

**Commands run:**
- `grep -rn "latest"` over the workflows found 4 unpinned uses in 3 files: `prom/prometheus:latest` (twice), the Bicep download from `releases/latest`, and `gitleaks:latest`.
- Read the real versions from the tools instead of guessing: promtool 3.15.0, Bicep 0.48.1, gitleaks v8.30.1.
- Verified each pinned version exists before editing: `docker pull`, `docker run ... version`, and `curl -I` on the Bicep URL (302 then 200).
- Changed the files with `sed`, then PR #45 ran `prometheus-check` and `bicep-check` on the pinned versions. All 8 checks passed.

**What went wrong:** I expected about 2 lines from the first `grep` and there were 4 (the Bicep download was a third file). My first Bicep check used `head -n 1`, which showed only the `302` redirect, so I re-ran it with `grep "^HTTP"` to see the final `200`.

**Robility application:** Shared pipeline templates and build agents should pin the versions of scanners and tools they call. Then one template update cannot silently change what ~400 pipelines run, and a scanner upgrade becomes one reviewed PR.

**Interview answers:**
- Why pin: reproducible builds. A `latest` tag can change under you and break or weaken a check without any change in your repo.
- Cost of pinning: someone must upgrade on purpose. Dependabot can open PRs for Docker and Actions versions to automate that.
- Stronger than a tag: pin by digest (`image@sha256:...`), because tags can be moved.

**Honest limits:**
- The gitleaks pin in `azure-pipelines-practice/` is not run by any GitHub check. I only checked that the tag exists and prints the right version.
- I pinned by tag, not by digest.
- Runner labels like `ubuntu-latest` and the `actions/*` versions were not changed here.
- Open gap: `terraform-check`, `bicep-check`, `prometheus-check` and `helm-check` are still not required checks in the ruleset. Adding them needs the browser (Settings, Rules, protect-main), which I have not done yet.

**Status:** Three files pinned, PR #45.

**Webex summary:** Pinned the Prometheus, Bicep and gitleaks versions used in CI after verifying each version exists, and logged the remaining ruleset gap.

## Module 18: Docker image hardening (Oct 16)

**What it does:** Reduces what an attacker can do if the container is compromised: run as a normal user, add a health check, and drop privileges at run time.

**Commands run:**
- Built the old image as the baseline: 103 MB, `id` showed `uid=0(root)`.
- Switched the base to `nginxinc/nginx-unprivileged:1.31-alpine` after checking the tag exists (it runs as `uid=101`, port 8080). Used `USER root` only for `apk upgrade`, then `USER nginx`.
- Added `COPY --chown`, a `HEALTHCHECK`, and a `.dockerignore`.
- New image: 91.5 MB, runs as `uid=101(nginx)`, returned HTTP 200 and showed `(healthy)`.
- Ran it with `--read-only --tmpfs /tmp --cap-drop ALL --security-opt no-new-privileges`. It still served HTTP 200.
- Trivy image scan (0.57.1): both images showed 0 HIGH or CRITICAL findings.
- Trivy config scan of the Dockerfile: the old one failed 2 checks (HIGH: no non-root USER, LOW: no HEALTHCHECK), the new one passed. Exit codes were 1 for old and 0 for new.
- Added `dockerfile-check.yml` so a Dockerfile that runs as root fails the PR. PR #46 showed 10 successful checks.

**What went wrong:** I guessed the old image was about 50 MB, and `docker images` showed 103 MB. I pressed Ctrl+C during the first baseline image scan, so I had to run it again. I used `--no-progress` with `trivy config`, which does not accept it, so I switched to `--quiet`.

**Robility application:** Container images for the Robility services should run as a non-root user, and a Dockerfile scan in the PR gate stops a root-running image before it reaches a registry. The runtime flags (read-only filesystem, dropped capabilities) are for the container spec or Helm values.

**Interview answers:**
- A clean vulnerability scan does not mean a secure image. Both my images had 0 CVEs, but only one ran as non-root. Image scans and Dockerfile or config scans find different problems.
- Why non-root: if the app is compromised or the container escapes, the attacker does not start as root.
- Ports below 1024 need root, so an unprivileged image listens on 8080 and the service maps the port.
- Multi-stage builds only help when there is a build step. A static page has none, so I did not force one.

**Honest limits:**
- Local Docker only. No registry push, image signing, SBOM or base-image digest pinning.
- The base image is pinned by tag, not by digest.
- `dockerfile-check` is not a required check yet (the ruleset still needs the browser change), and I never made it fail in CI. I only showed the old Dockerfile fails with exit code 1 locally.
- In Kubernetes the same limits would be set with `securityContext` (runAsNonRoot, readOnlyRootFilesystem, drop capabilities). I did not test that here.
- The lab used a small static nginx page, not a real Robility service.

**Status:** Dockerfile hardened and Dockerfile scan added, PR #46.

**Webex summary:** Hardened the Docker image (non-root, health check, locked-down runtime flags) and added a CI scan that fails a Dockerfile running as root.

**Robility application:** Container images for the Robility services should run as a non-root user, and a Dockerfile scan in the PR gate stops a root-running image before it reaches a registry. The runtime flags (read-only filesystem, dropped capabilities) are for the container spec or Helm values.

**Interview answers:**
- A clean vulnerability scan does not mean a secure image. Both my images had 0 CVEs, but only one ran as non-root. Image scans and Dockerfile or config scans find different problems.
- Why non-root: if the app is compromised or the container escapes, the attacker does not start as root.
- Ports below 1024 need root, so an unprivileged image listens on 8080 and the service maps the port.
- Multi-stage builds only help when there is a build step. A static page has none, so I did not force one.

**Honest limits:**
- Local Docker only. No registry push, image signing, SBOM or base-image digest pinning.
- The base image is pinned by tag, not by digest.
- `dockerfile-check` is not a required check yet (the ruleset still needs the browser change), and I never made it fail in CI. I only showed the old Dockerfile fails with exit code 1 locally.
- In Kubernetes the same limits would be set with `securityContext` (runAsNonRoot, readOnlyRootFilesystem, drop capabilities). I did not test that here.
- The lab used a small static nginx page, not a real Robility service.

**Status:** Dockerfile hardened and Dockerfile scan added, PR #46.

**Webex summary:** Hardened the Docker image (non-root, health check, locked-down runtime flags) and added a CI scan that fails a Dockerfile running as root.

## Module 19: Alertmanager routing and the Grafana stack (Oct 16)

**What it does:** Prometheus decides when an alert fires. Alertmanager decides who hears about it: grouping, routing by severity, and inhibition so one failure does not page you ten times. Grafana shows the same data as dashboards.

**Commands run:**
- Read the real tool versions from the images before pinning: Alertmanager 0.34.1, Grafana 13.2.4 (Prometheus v3.15.0 from Module 17), and checked each pinned tag exists with `docker pull`.
- Wrote `alertmanager.yml` (group_by alertname and job, critical alerts to a separate receiver, one inhibit rule), `docker-compose.yml` bound to 127.0.0.1, and a Grafana data source file. The webhook URL is a placeholder on `example.invalid`.
- Validated offline with `promtool check config`, `amtool check-config` and `docker compose config`. All passed.
- Started the stack. Prometheus, Alertmanager and Grafana all answered their health endpoints.
- `amtool config routes test` showed critical goes to `critical-oncall` and warning goes to `default`.
- Posted a critical and a warning alert for the same service to the Alertmanager API. The warning showed `suppressed` and the critical was `active`, which proves the inhibit rule works.
- Added an Alertmanager config check and a compose validation step to `prometheus-check.yml`, and proved the check fails on a config that routes to an undefined receiver (exit code 1).

**What went wrong:**
- Prometheus showed the `alertmanager` scrape target as down with `context deadline exceeded`. Inside the Prometheus container the name `alertmanager` did not resolve, and a request to the container IP also timed out. In this Codespace, containers cannot reach each other. I did not find a fix, so the full stack was not tested end to end.
- I thought `prometheus.yml` was cut off by the paste, but the file was fine and only the terminal display was garbled.
- My first failure test for `amtool` gave `permission denied` on the file instead of a config error, so it proved nothing. I fixed the permissions and the second run failed with the correct message.

**Robility application:** For Robility services, alerts should be routed by severity and grouped by service, with a critical alert suppressing the warnings for the same failure. That cuts pages during an incident, and the config is checked in the PR before it goes live.

**Interview answers:**
- Prometheus vs Alertmanager: Prometheus evaluates rules and fires alerts. Alertmanager groups, routes, silences and inhibits them, and sends the notifications.
- Alert fatigue: group related alerts, route only critical alerts to the on-call receiver, inhibit warnings when a critical alert is firing, and use `for:` so short blips do not page anyone.
- Debugging a target that is down: read the target's `lastError` in Prometheus, check whether the name resolves from inside the container, then test by IP to separate DNS from network.
- Metrics, logs and traces: metrics show that something is wrong and how much, logs show what happened, and traces show where time went across services.

**Honest limits:**
- The full stack was never confirmed working end to end: containers could not reach each other in the Codespace, so Prometheus did not scrape Alertmanager and Grafana never reached Prometheus. No dashboard was built or checked.
- No real notification receiver (Teams, Webex or email) was used. The webhook is a placeholder and a real one is a secret.
- Grafana runs with default login on localhost only. A real setup needs proper credentials and persistent storage.
- No Loki, tracing or Azure Monitor integration.
- The routing and inhibition tests used manually posted alerts, not alerts generated by Prometheus rules.
- `prometheus-check` is still not a required check in the ruleset.

**Status:** Alerting config added and checked in CI, PR pending.

**Webex summary:** Set up Alertmanager routing and inhibition, validated the monitoring configs offline and added an Alertmanager check to CI. The full stack could not run end to end because container networking is blocked in the Codespace.

## Module 20: DORA metrics from my own repo (Oct 16)

**What it does:** DORA metrics measure delivery performance: deployment frequency, lead time for changes, change failure rate and time to restore. I calculated the first two from the real PR history of this repo.

**Commands run:**
- `gh pr list --state merged --json number,createdAt,mergedAt,author` to get the data (45 merged PRs).
- Wrote `dora-practice/dora.py` (pure Python, reads a JSON file) with unit tests built from sample data with known answers (median 20, max 60, two active days). All 3 tests passed before I used it on real data.
- Results for all 45 PRs: 9 day span, 5 active days, about 5 merges per day, median lead time 2.1 min, 90th percentile 47.4 min, maximum 320.8 min.
- Found the slowest PRs were Dependabot bumps (#34 and #35, about 5 hours) that I left open on purpose to review major-version changes.
- Split the data into human and bot PRs. Human: 41 PRs, p90 16.3 min, max 54.3 min. Bot: 4 PRs, median 162.3 min.
- Added `dora-check.yml` so the unit tests run on every PR.

**What went wrong:** My first `py_compile` created a `__pycache__` folder in the repo folder, so I added a `.gitignore` before committing. I also nearly quoted a 90th percentile from only 4 bot PRs, which is just the maximum.

**Robility application:** The same approach could report how long Robility pipeline PRs wait for review and how often changes ship, pulled from Azure DevOps instead of GitHub. That turns "we feel slow" into numbers a manager can act on.

**Interview answers:**
- The four DORA metrics: deployment frequency, lead time for changes, change failure rate, and time to restore service. The first two measure speed, and the last two measure stability.
- My lead time is understated: I measured from PR opened to merged, but the real metric starts at the first commit.
- Bots and one-off outliers can distort a metric, so I split Dependabot PRs from human PRs before drawing conclusions.
- Percentiles need enough data: a 90th percentile from 4 samples is meaningless.
- Measuring one person's learning repo is not the same as measuring a team. Metrics should guide improvement, not rank people.

**Honest limits:**
- Merges to `main` stand in for deployments. Nothing here is actually deployed, so deployment frequency is only a proxy.
- Change failure rate and time to restore were not measured, because there are no production incidents or failed deployments in this repo.
- Lead time starts when the PR is opened, not at the first commit.
- One person's learning repo, 9 days of data, 45 PRs. Not a team or a production system.
- The script was tested on sample data only, not on edge cases like PRs merged on the same second or time zone changes.

**Status:** Script, tests and CI check added, PR pending.

**Webex summary:** Calculated deployment frequency and lead time from my own PR history with a tested Python script, and learned how bots, outliers and small samples distort delivery metrics.

## Module 21: Policy as code with Conftest (Oct 16)

**What it does:** Conftest checks configuration files (Kubernetes manifests, rendered Helm output) against rules written in Rego. A rule that fails turns the PR check red, so unsafe config is blocked before it is deployed.

**Commands run:**
- Read the real version from the image before pinning: Conftest v0.71.1 (OPA 1.21.1), and checked the pinned tag exists. OPA 1.x needs the newer Rego syntax (`deny contains msg if { ... }`).
- Wrote `policy/k8s.rego` with three `deny` rules (no resources.limits, image without a tag, image with the latest tag) and one `warn` rule (no runAsNonRoot). A `deny` fails the check, and a `warn` only reports.
- Ran it on `k8s-deploy/` and `k8s-practice/no-resources-pod.yaml`. The deliberately broken demo pods failed as expected, and `web.yaml` passed with one warning.
- Rendered my Helm chart with `helm template` and piped it into Conftest. The policy found 3 real failures in my own chart: no limits on the Deployment, no limits on the Helm test pod, and the test pod image `busybox` had no tag.
- Fixed them: added `resources` to `values-dev.yaml` and `values-prod.yaml`, pinned `busybox:1.37.0` (checked the tag exists and prints BusyBox v1.37.0), and added limits to the test pod. Both environments then passed with exit code 0.
- Added `policy-check.yml` so every PR renders the chart for dev and prod and runs the policy.

**What went wrong:** My first policy run exited with 1 because the demo manifests are deliberately broken, so I limited CI to files that should be clean. My first attempt to read the busybox version only showed the pull message, so I confirmed it with a second command. The policy file I pasted was not written the first time because only the pull command ran.

**Robility application:** The same rules can be run against the Kubernetes or Helm output for any Robility service before deployment, so a missing resource limit or a latest tag is caught in the PR. The rules live in one folder, so one change updates the standard everywhere.

**Interview answers:**
- What policy as code is: rules written as code, versioned and reviewed like any other code, and enforced automatically in the pipeline instead of by a person remembering a checklist.
- `deny` vs `warn`: deny fails the check, warn only reports. Start new rules as warnings so you can improve gradually, then promote them to deny.
- Why check the rendered output, not just the templates: the templates contain placeholders, and what actually gets deployed is the rendered YAML.
- Conftest checks files before deployment. Admission controllers such as OPA Gatekeeper or Azure Policy for Kubernetes enforce the same kind of rules inside the cluster at deploy time. A good setup uses both.

**Honest limits:**
- Only a handful of simple rules for two workload kinds (Pod and Deployment). StatefulSet, DaemonSet, Job and init containers are not covered.
- The "no tag" rule is naive: an image from a registry with a port (host:5000/image) would count as tagged.
- `runAsNonRoot` is only a warning, so the chart still runs as root by default.
- Rules were tested only on my own manifests, with no automated tests for the rules themselves (Conftest has a `verify` command for that).
- Nothing was deployed. I did not test admission control inside a cluster.
- `policy-check` is not a required check in the ruleset yet.

**Status:** Policy added, chart fixed and CI check added, PR pending.

**Webex summary:** Wrote policy-as-code rules with Conftest, found and fixed three real issues in my Helm chart (missing resource limits and an untagged image), and added a CI check that blocks them.

## Module 22: Blameless postmortem (Oct 16)

**What it does:** A postmortem records what happened in an incident, why, and what will change, without blaming a person. The aim is to fix the system and the process so the same problem does not repeat.

**Commands run:**
- Wrote `postmortems/2026-10-16-container-network.md` about a real problem from this morning: Prometheus could not scrape Alertmanager because containers on one Docker network could not reach each other in the Codespace.
- Sections: summary, impact, timeline with exact times, root cause, what went well, what went poorly, action items.
- Separated what is known (container to container traffic times out, by name and by IP) from what is not known (why, and whether it is the same cause as the earlier kind DNS problem).
- Action items are concrete: a 30 second network smoke test before building any multi-container stack, keep the config checks in CI, and finish the end-to-end test on a machine with normal container networking.

**What went wrong:** I pasted the second half of the document twice, so the file had 11 headings instead of 7. I found it with `grep -c`, looked at the line numbers with `grep -n`, and cut the file to the first 54 lines.

**Robility application:** The same format fits a real incident on the Robility platform, such as a failed deployment or a pipeline outage. A shared template makes the write-ups consistent, and the action items become tracked work instead of good intentions.

**Interview answers:**
- What blameless means: the write-up asks what in the system, the process or the tooling allowed the mistake, instead of who made it. People then report problems early instead of hiding them.
- A postmortem is useful when the action items are specific, have an owner and are actually done. "Be more careful" is not an action item.
- Say what you do not know. "Root cause partly known" is more honest and more useful than a confident guess.
- Typical structure: summary, impact, timeline, root cause, what went well, what went poorly, action items.

**Honest limits:**
- This was a low severity problem in a personal lab with no users, so there was no on-call response, no customer impact and no incident commander.
- The root cause is only partly known: the Codespace network may block container traffic, but I did not verify that.
- The action items have no owner or due date beyond me, and none has been done yet.
- I have not written a postmortem for a real production incident at work, and none of this has been reviewed by anyone else.

**Status:** Postmortem written, PR pending.

**Webex summary:** Wrote a blameless postmortem for the container networking problem found while testing the monitoring stack, separating what is known from what is not and listing concrete action items.

## Module 23: Required status checks (governance)

Date: 2026-10-16

What I did:
- Edited the protect-main ruleset in the GitHub browser UI to require nine status checks before merging: build-check, secret-scan, terraform-check, bicep-check, prometheus-check, helm-check, dockerfile-check, dora-check, policy-check.
- Verified the saved rule from the terminal with a read-only call: gh api repos/Raji302026/POD/rulesets/24634824.
- Proved the rule works with a throwaway PR (#51). I added an invalid line to helm-practice/webapp/values-dev.yaml.

What happened:
- helm-check failed. The other 11 checks passed.
- gh pr merge 51 --squash was refused: "the base branch policy prohibits the merge."
- I did not use --auto (it merges as soon as the check passes) or --admin (it bypasses the rule).
- I closed PR #51, deleted the branch, and confirmed main has no broken line (grep count 0).

What I learned:
- A check only protects main once it is marked required in the ruleset. A check that runs but is not required can be ignored.
- Always test a gate with a deliberately bad change. Seeing green checks proves nothing about blocking.
- Required checks are matched by job name, so a renamed job can silently stop being required.
- This is the same idea as Azure DevOps branch policies with build validation, plus the "Extends template required check" for pipeline templates.

Limits (honest):
- docker-build and CodeQL are not required. docker-build is path-filtered, so it does not run on every PR and would block unrelated PRs.
- The "require branch to be up to date" setting is off, so a PR can merge without being re-tested against the latest main.
- The checks only cover what they run. A passing check does not mean the change is safe.
- This is a one-person repo with an empty bypass list. In a team, I would decide carefully who can bypass.
- This is a GitHub lab. I could not practice Azure DevOps branch policies directly because Azure DevOps is blocked on the work network.

## Module 24: SBOM and supply chain scanning

Date: 2026-10-16

What I did:
- Rebuilt webapp:hardened in a fresh Codespace. The first build failed with "content digest not found" (a half-downloaded base layer). Running docker pull on the base image fixed it.
- Trivy was not installed, so I ran it as a container pinned to 0.57.1, the same version CI uses.
- Generated a CycloneDX SBOM: trivy image --format cyclonedx --output sbom.cdx.json webapp:hardened.
- The SBOM lists 71 packages on Alpine 3.24.2.
- Scanned the SBOM file itself: trivy sbom --severity HIGH,CRITICAL. Result: 0 HIGH, 0 CRITICAL.

What I learned:
- An SBOM is an inventory of every package in an image. It can be stored and rescanned later without rebuilding.
- CycloneDX output has no vulnerability data. The scan is a separate step against the SBOM.
- Same reason as before for pinning the Trivy version: results should be repeatable.

Limits (honest):
- A clean result means no known HIGH/CRITICAL issues today. It must be rescanned as new vulnerabilities are published.
- The SBOM was not signed or attested, so nothing proves it matches the image.
- It covers OS packages only. No language-specific files were found (num=0).
- The SBOM file is generated output, so it is not committed.

## Module 25: Kubernetes RBAC (Role and RoleBinding)

Date: 2026-10-21

What I did:
- Created a kind cluster, a namespace (rbac-demo) and a service account (viewer).
- Checked its permissions before any Role: kubectl auth can-i list pods returned no. A new service account has no permissions.
- Created a Role (pod-reader: get, list, watch on pods) and a RoleBinding (viewer-binding) in rbac-demo.
- Tested with kubectl auth can-i --as=system:serviceaccount:rbac-demo:viewer. List pods in rbac-demo: yes. Delete pods in rbac-demo: no. List pods in default: no.

What I learned:
- RBAC is deny by default. A Role lists allowed verbs on resources, and a RoleBinding gives it to a subject.
- A Role only works inside its own namespace. A ClusterRole is needed for cluster-wide access.
- kubectl auth can-i --as=... tests permissions without logging in as that account.
- Least privilege: grant only the verbs needed (read, not delete).

Problem hit and limits (honest):
- The kind cluster from 4 days earlier did not survive the Codespace restart. Docker reported the container storage layer as missing, so the container could not start. I deleted and recreated the cluster. Labs should be scripted so they can be rebuilt quickly.
- I tested permissions with can-i only. I did not run a real pod using the service account token.
- ClusterRole and group bindings were not practiced.

## Module 26: Blue/green release with a Service selector

Date: 2026-10-21

What I did:
- Built plain Kubernetes files in bluegreen-practice/: two Deployments (web-blue, web-green) and one Service (web). Pods carry a slot label (blue or green).
- The Helm chart selects pods only by name and instance, so it cannot switch between two versions. I left the chart unchanged.
- Loaded the nginx image into kind with docker save --platform linux/amd64 and kind load image-archive, because kind load docker-image failed with "content digest not found" again.
- Service pointed at blue: endpoint 10.244.0.5. Patched the selector to green: endpoint 10.244.0.6. No pods restarted.
- Switched back to blue to roll back (endpoint back to 10.244.0.5).
- Ran the files through my Conftest policies: 4 tests passed.

What I learned:
- Blue/green runs two full versions at once and switches traffic by changing the Service selector. Rollback is one command and takes about a second.
- Cost: you pay for double the pods while both run. Canary sends only part of the traffic to the new version.
- The nginx tag 1.31-alpine now has a different digest than on Oct 16 (b5047b9b vs 378d0c32), so a tag can move. Pinning by digest would make builds repeatable.

Limits (honest):
- I switched the Service but did not send real requests to compare the two versions.
- Both versions ran the same image, so the lab shows the mechanism, not a real release.
- There was no readiness gate or automated check before the switch.
- Database changes (the hard part of blue/green) were not covered.

## Module 27: Key Vault pipeline pattern and hardcoded-secret rule (offline)

Date: 2026-10-21

What I did:
- Wrote azure-pipelines-practice/azure-pipelines-keyvault.yml using the AzureKeyVault@2 task to read db-password and api-key, then pass them to a script as environment variables. The service connection and vault names are placeholders.
- Wrote a Conftest rule (policy/pipeline.rego, package pipeline) that denies variables whose names look like secrets (password, secret, token, api-key) when they have a hardcoded value.
- Made a fake bad example in policy-testdata/bad-pipeline.yml. The rule failed it with a clear message. The Key Vault pipeline passed.

What I learned:
- Secrets should live in Key Vault and be fetched at run time, not stored in YAML or variables.
- A policy rule can catch hardcoded secrets before merge, as a second layer next to secret scanning.
- Secret-looking values are masked in logs, but passing them through environment variables is safer than command-line arguments.

Limits (honest):
- Nothing was run against real Azure. Azure DevOps is blocked from my network, so the task inputs are written from knowledge and not validated.
- The rule only checks variable names against a word list, so a secret with an unusual name would be missed. It does not inspect values.
- It only looks at the top-level variables block, not variable groups or templates.
- All values in the test file are fake.

## Module 28: Pinning container images by digest

Date: 2026-11-04

What I did:
- Searched the repo for image references (34 found) and split them into three groups: intentional practice files (k8s-practice nginx:latest, k8s-debug bad tag and crash demos), real images worth pinning, and the Helm chart (needs a template change).
- Pinned seven references with @sha256 digests: the Dockerfile base image, blue.yaml and green.yaml, the Prometheus, Alertmanager and Grafana images in docker-compose.yml, and the busybox test pod in the Helm chart.
- Looked up each digest with docker pull and docker inspect (RepoDigests).
- Checked: docker compose config passed, helm lint passed (0 failed), and the pinned Dockerfile built successfully.

What I learned:
- A tag is a label that can be moved. A digest identifies one exact image build. The nginx 1.31-alpine tag pointed to a different digest on Oct 21 than on Oct 16, and busybox 1.37.0 changed between Oct 21 and Nov 4.
- Pinning makes builds repeatable, but it also stops automatic security patches. A routine is needed to update digests, for example Dependabot or Renovate.
- I kept the tag next to the digest (image:tag@sha256:...) so people can still read the version.

Problems and limits (honest):
- My first set of edits on Oct 21 was never committed. The Codespace was rebuilt and they were lost, so I redid them. Commit early.
- The compose file was checked with config only. I did not start the stack with the pinned images.
- The Helm chart main image (1.27-alpine), k8s-deploy files and the practice files are not pinned.
- I did not add a policy rule requiring digests, because it would fail CI on the unpinned files above.

## Module 29: Kubernetes fundamentals with kubectl (guided lab)

Date: 2026-10-29

What I did:
- Worked in a hosted Kubernetes lab (one master and two worker nodes), connected to the master over SSH with MobaXterm. This was not my own cluster or repo.
- Pods: created pods with kubectl run (nginx, and httpd with a label), and generated a pod YAML with --dry-run=client -o yaml before creating it from the file.
- Deployments: created and scaled Deployments by command and from YAML files.
- Services: looked at the default kubernetes ClusterIP Service and its endpoints, created a ClusterIP Service with kubectl expose, and created a NodePort Service on port 30001 from a YAML file.
- ReplicaSets: created one from a YAML file, deleted a pod, and saw the ReplicaSet create a replacement.
- Rolling update: changed a Deployment image from nginx to httpd with kubectl set image, watched the rollout, saw the old ReplicaSet kept at zero pods, and rolled back with kubectl rollout undo.

What I learned:
- A Deployment manages ReplicaSets, and a ReplicaSet keeps the wanted number of pods running.
- A Service finds pods by labels (the selector), not by fixed IPs, so endpoints update as pods are replaced or scaled.
- ClusterIP is internal only. NodePort opens one port on every node.
- A rolling update replaces pods gradually. The old ReplicaSet stays with zero pods so rollback is fast.
- This is the same idea as my blue/green lab (Module 26), except Kubernetes manages the switch.

Limits (honest):
- The steps were guided by the lab instructions, so this shows I can run the commands, not that I designed the setup.
- It ran in a hosted lab, so I did not use my own repo, CI or policy checks here.
- I did not cover probes, resource limits or autoscaling in this lab.

## Module 30: Kubernetes NetworkPolicy (deny-all and allow by label)

Date: 2026-11-11

What I did:
- Reinstalled kind v0.33.0 (pinned) after the Codespace was rebuilt, and created a kind cluster named netpol.
- Loaded the nginx-unprivileged and busybox images into the cluster with docker save and kind load image-archive.
- Created a web pod (label app=web) and a ClusterIP Service on port 80 (targetPort 8080).
- Baseline: a client pod (label role=client) reached web and got the nginx page.
- Applied a deny-all ingress policy (podSelector empty, policyTypes Ingress). The client then got "wget: download timed out".
- Applied a second policy that allows ingress to app=web only from pods labeled role=client on TCP 8080. The client worked again. A pod labeled role=intruder still timed out.
- Saved both policies in netpol-practice/ in the repo.

What I learned:
- Pods accept traffic from any pod by default. A NetworkPolicy that selects a pod makes it deny everything not explicitly allowed.
- Policies are additive. A deny-all policy plus a small allow policy gives least privilege.
- Policies match the pod port (8080), not the Service port (80).
- A timeout (not "bad address") showed that DNS still worked and only the connection to the pod was dropped.
- This is network-level least privilege, the same idea as RBAC (Module 25) but for pod traffic.

Problems and limits (honest):
- After the Codespace paused, kubectl was refused because the API server port changed. kind export kubeconfig --name netpol fixed it.
- DNS lookups failed (bad address) for a short time after the restart. They worked after CoreDNS settled, so I retried before drawing conclusions.
- I only tested ingress rules. Egress policies, namespace selectors and policies across namespaces were not practiced.
- This is a single-node kind cluster. I did not test it on a production-style cluster or with a policy engine like Calico or Cilium.
- The lab pods were created with kubectl run, not from files, so only the policy files are in the repo.

## Module 31: Repeatable lab setup script (pinned tools and checksums)

Date: 2026-11-11

What I did:
- Wrote scripts/install-lab-tools.sh to install kind v0.33.0, kubectl v1.37.2 and helm v4.3.1 at pinned versions.
- Each download is verified with the checksum file the project publishes. The script stops if a check fails.
- It is safe to re-run: a tool that already has the pinned version is skipped.
- BIN_DIR can be overridden, so I could test the install path in a throwaway folder (/tmp/labbin-test) without touching my installed tools.
- Tested: bash -n (syntax ok), a run with all tools already installed (three "already installed" lines), and a real install into the throwaway folder (three checksum OK lines and the pinned versions).

What I learned:
- Pinning versions and verifying checksums makes a rebuilt environment repeatable and safer than downloading "latest".
- A script that can be re-run safely (idempotent) and tested in a throwaway folder is easier to trust.
- My first attempt to write the script through the terminal was scrambled by a long paste. Writing it in three short parts and checking the line count after each part worked.

Limits (honest):
- I did not test a failing checksum, so I have not seen the script stop on a bad file.
- It only supports Linux amd64 and installs three tools. Docker is not installed by it, because Codespaces provides it.
- The checksum files come from the same sites as the binaries, so this protects against corruption and wrong files but not against a compromised release.
- The versions will go out of date and need a regular review.

## Module 32: Kubernetes persistent storage (PVC)

Date: 2026-11-11

What I did:
- Created a kind cluster named storage and loaded the busybox image into it with docker save and kind load image-archive.
- Created a PersistentVolumeClaim (data-pvc, 100Mi, ReadWriteOnce) from storage-practice/pvc.yaml. It stayed Pending until a pod used it, because kind's default class (standard) waits for a pod before creating the volume.
- Created a pod (writer) that mounts the claim at /data and writes a note file at startup. The claim changed to Bound and a volume was created automatically.
- Wrote a second file (proof.txt) that the pod never creates itself, deleted the pod, and recreated it. The claim stayed Bound, and proof.txt was still in /data in the new pod.

What I learned:
- A pod's own filesystem is lost when the pod is deleted. A volume from a PVC outlives the pod.
- A StorageClass creates the volume automatically when a claim is made (dynamic provisioning).
- With waiting-for-consumer binding, a claim stays Pending until a pod uses it. That is normal and not an error.
- To prove persistence, test with a file the pod does not create itself. My first test file was rewritten by the pod at startup, so it proved nothing.

Problems and limits (honest):
- An early Forbidden error from the API server went away by itself. I recreated the cluster anyway, which was more than needed.
- The image archive in /tmp and my first claim file were missing after a Codespace rebuild, so I recreated them.
- I did not practice StatefulSets, access modes beyond ReadWriteOnce, or what happens to the data when the claim itself is deleted (reclaim policy).
- The volume is local to one kind node. This does not show how storage behaves on a real multi-node cluster or in AKS.

## Module 33: Advanced Git (branches, rebase, cherry-pick, reflog, conflicts)

Date: 2026-11-18

What I did:
- Worked in a throwaway repo (~/git-lab), outside my real repo, so nothing could be damaged.
- Made three commits and confirmed a branch is only a label: a new branch pointed at the same commit and copied nothing.
- Made main and a feature branch diverge, then ran git rebase main. The feature commit got a new ID and the history became one straight line.
- Used git cherry-pick to copy only the newest commit from another branch. It got a new ID, and the earlier commit on that branch was not copied.
- Did a git reset --hard HEAD~1 on purpose, found the "lost" commit with git reflog, and restored it with git reset --hard HEAD@{1}.
- Made a merge conflict (two branches changed line 1 differently), read the conflict markers, resolved the file by hand, ran git add and git commit, and got a merge commit with two parents.

What I learned:
- Merge keeps both histories and adds a merge commit. Rebase rewrites my commits onto a new base, so its commits get new IDs. Do not rebase commits that others already pulled.
- Cherry-pick copies one commit, and the copy has a new ID.
- Reflog is a private diary of where HEAD has been, so a committed change is rarely truly lost. It does not rescue uncommitted changes thrown away by reset --hard, and it is local to my machine.
- A conflict only happens when both sides change the same lines. Git merges the rest cleanly. git merge --abort goes back to before the merge.
- Interview answer: if I committed to the wrong branch, I can cherry-pick the commit to the right branch and then remove it from the wrong one, or use reflog if I reset too far.

Problems and limits (honest):
- I ran git merge a second time while the first conflict was still open, and Git refused. I had to finish the first merge first.
- I tried to create a branch that already existed and got an error. It was harmless.
- This was a local practice repo. I did not practice conflicts in a pull request, interactive rebase, git bisect or force-push rules.
- The lab files are not saved in the repo, because they were throwaway.

## Module 34: ConfigMaps and Secrets in Kubernetes

Date: 2026-11-18

What I did:
- Used my kind cluster with a new namespace, cfg-lab, and made a ConfigMap (LOG_LEVEL, APP_MODE) and a Secret (DB_PASSWORD). All values were fake.
- Viewed both as YAML. The ConfigMap showed plain text. The Secret showed a base64 string, which I decoded with base64 -d back to the original value.
- Wrote configmap-practice/pod.yaml, a pod that reads LOG_LEVEL and DB_PASSWORD as environment variables and mounts the ConfigMap as files in /etc/app-config.
- Changed LOG_LEVEL from debug to info in the ConfigMap. The environment variable stayed debug and the mounted file changed to info after a short delay. After I recreated the pod, the environment variable also showed info.
- Deleted the Secret and recreated the pod. It failed with CreateContainerConfigError and the event said secret "app-secret" not found. I recreated the Secret and the pod recovered to Running by itself.

What I learned:
- A ConfigMap holds normal settings and a Secret holds sensitive ones, but a Secret is only base64-encoded, not encrypted. Anyone who can read the Secret can decode it, so I limit access with RBAC and keep the real secrets in Key Vault, not in Git.
- Environment variables are fixed when the pod starts, so they need a pod restart to change. Mounted files update by themselves after a delay, but the app must re-read them.
- A missing Secret does not stop the pod from being scheduled, but the container cannot start. The fix is to read the events with kubectl describe, then create the missing object. Kubernetes retries by itself.
- Interview answer: I pass config to pods as environment variables or mounted files, I treat Secrets as access-controlled and not encrypted, and I use mounted files when values must change without a restart.

Problems and limits (honest):
- The Codespace slept and the kind cluster stopped (Exited 128), so the first command gave connection refused. I restarted the container and ran kind export kubeconfig. The cluster and namespace had survived.
- I ran the first apply while the old pod was still terminating and got a warning. I also skipped the Secret delete once, so the pod stayed Running until I redid it in the right order.
- I did not measure exactly how long the mounted file took to update. It had changed within about a minute.
- I did not practice envFrom, subPath mounts, immutable ConfigMaps, encryption at rest for Secrets, or external secret tools. The Secret was created from the command line, so no Secret YAML is stored in the repo.

## Module 35: Linux troubleshooting (disk, deleted files, processes)

Date: 2026-11-19

What I did:
- Worked in a throwaway folder (~/linux-lab) in my Codespace, not on a real server.
- Disk: made a fake 100 MB log and a fake 5 MB backup, then found the big one with du -sh and checked the disk with df -h. I also checked my real Codespace: 57% used, and docker system df showed 3.9 GB of images with 2.4 GB reclaimable.
- Deleted but still open: a background tail -f held the log file open. After rm, ls -l /proc/PID/fd showed the file marked (deleted), and stopping the process released it.
- Runaway process: started yes > /dev/null, found it with ps aux --sort=-%cpu and top, checked it with ps -p, and stopped it with kill.
- Process that ignores kill: started a bash loop with trap "" TERM. A plain kill did nothing and the process stayed in state R. Then kill -9 stopped it.

What I learned:
- Method: look first, change later. Symptom, then logs or status, then what changed, then fix, then confirm.
- df shows how full the disk is and du finds what is using it. A deleted file that a process still holds open keeps its space until that process stops. On a real server I would find it with lsof and restart that service.
- ps is a snapshot and top is live. I check what a process is and who owns it before I kill it, and I never kill the editor server processes.
- kill sends SIGTERM, a polite stop that lets a process clean up but can be ignored. kill -9 cannot be ignored by the process, but it gives no chance to clean up, so it is the last resort.
- Interview answer: for "No space left on device" I run df -h, then du -sh down the biggest folders, and I check for deleted files still held open by a process.

Problems and limits (honest):
- I typed kil once and got command not found. It was harmless.
- I skipped the baseline df, so I have no before and after numbers. On a disk this large the change would not have shown anyway.
- A copy of the ignore-kill process from the evening before was still running when I started, so I used that one for the experiment.
- I did not try systemctl, journalctl, lsof, ss or the OOM killer. Those parts I only read about and did not practice.
- du sizes were slightly bigger than the file sizes I made because it counts whole disk blocks.

## Module 36: Kustomize (base, overlays, patches)

Date: 2026-11-19

What I did:
- Made kustomize-practice with a base (a Deployment named web, 1 replica, busybox:1.37.0) and two overlays, dev and prod.
- Printed each with kubectl kustomize. The base came out with the same content and reordered fields. The dev overlay added the namespace kz-dev and the prefix dev-. The prod overlay added the namespace kz-prod, the prefix prod-, 3 replicas and the image tag 1.36.0. A diff of the two outputs showed exactly four differences.
- Applied the dev overlay with kubectl apply -k. The first try failed because the namespace kz-dev did not exist. I created it and applied again.
- Added a patch file to the dev overlay to set 2 replicas. My first patch used the name dev-web and failed with no matches for Id Deployment.v1.apps/dev-web. After I changed it to web, it worked and I saw two pods running.
- Deleted the kz-dev namespace afterwards. I only printed the prod overlay and never applied it.

What I learned:
- A base holds the common YAML once, and each overlay holds only the differences. The base files are never edited.
- kubectl kustomize only prints the result. kubectl apply -k builds it and applies it to the cluster.
- The namespace field sets the namespace on objects but does not create it, so the namespace must exist first.
- Patches are matched against the original name from the base, before the prefix is added, so the patch uses web and not dev-web.
- Kustomize vs Helm: Helm uses templates and values and also gives packaging and release history. Kustomize layers changes over plain YAML and has no templates. Interview answer: Helm for packaging and sharing apps, Kustomize for per-environment tweaks.

Problems and limits (honest):
- The Codespace slept and the kind cluster stopped. The first apply gave connection refused, then kubectl showed a temporary Forbidden error for a few minutes. It cleared by itself and I did not need to recreate the cluster.
- I once pasted old output by mistake and had to run the command again.
- The prod overlay was never applied, because the busybox 1.36.0 image is not loaded in my cluster.
- I did not practice configMapGenerator, secretGenerator, components, remote bases, or using Kustomize with Helm or a GitOps tool.

## Module 37: StatefulSets, DaemonSets and Jobs

Date: 2026-11-19

What I did:
- Made a workloads-practice folder and a namespace wl-lab in my kind cluster.
- StatefulSet: created db with 3 replicas and a volumeClaimTemplate. The pods came up in order as db-0, db-1 and db-2, each with its own volume (data-db-0, data-db-1, data-db-2).
- Wrote a file into db-1, then deleted that pod. The replacement came back with the same name, db-1, and the file was still there.
- Job: job-ok ran once and completed, and its log printed the message. job-fail exits with an error and has backoffLimit 2. It created three pods, with a 10 second then a 20 second delay between them, and stopped with BackoffLimitExceeded.
- DaemonSet: created one agent pod on my single node.
- Deleted the StatefulSet. The pods went away but the three volumes stayed Bound. Then I deleted the whole namespace.

What I learned:
- A StatefulSet gives each pod a stable name and its own volume, and starts pods in order. That is why a database needs one and not a Deployment.
- Deleting a StatefulSet does not delete its volumes. That protects the data, but the leftover volumes keep costing storage until someone removes them.
- A Job runs to completion and retries failures up to backoffLimit, with a delay that doubles each time. After that it is marked Failed.
- A DaemonSet runs one pod per node and has no replica count. My cluster has one node, so it could not show the multi-node behaviour.
- Interview answer: Deployment for interchangeable pods, StatefulSet for stable identity and storage, DaemonSet for one pod per node, Job for run-once work, CronJob for scheduled work.

Problems and limits (honest):
- I made counting mistakes in the expected line counts for two files and had to correct them. The files themselves were fine.
- I mistyped a command once (command not found). It was harmless.
- I did not create the headless Service that a real StatefulSet database needs, so I did not test per-pod DNS names.
- I did not practice CronJob, StatefulSet updates or scale-down order, or the setting that controls whether volumes are kept when a StatefulSet is deleted. CronJob was only a lesson.

## Module 38: Networking basics (DNS, TCP, TLS)

Date: 2026-11-19

What I did:
- Worked in my Codespace. dig, nslookup and nc were not installed, so I used getent, curl, openssl and ss.
- DNS: looked up github.com with getent and got an IPv4 address. A name that cannot exist (.invalid) returned nothing with exit code 2, and curl reported error 6, could not resolve host.
- TCP: connecting to my own machine on port 9, where nothing listens, failed at once with error 7 after 0 ms. Connecting to 10.255.255.1 with a 5 second limit failed with error 28, a timeout, after 5002 ms.
- Started a small web server on port 8000 and then stopped it. After it stopped, the same request on port 8000 failed instantly with error 7, so the open door had become a closed one.
- TLS: read the github.com certificate with openssl and curl. The subject was github.com, the issuer was Sectigo, and it was valid for about 90 days. A deliberately expired test site failed with error 60, certificate has expired.

What I learned:
- A request passes four layers in order: DNS, the TCP connection, TLS, and then HTTP. Each layer fails with its own message, so the message tells me where to look.
- Refused fails instantly and a timeout waits for the full limit. Refused means the machine answered and nothing listens on that port. A timeout means packets are being dropped, usually by a firewall or a network rule.
- curl error 6 is DNS, 7 is refused, 28 is a timeout and 60 is a certificate problem.
- Certificates are short-lived on purpose, so renewal has to be automatic. An expired certificate is a common cause of an outage.
- 502 means a bad answer from the backend and 504 means no answer in time. I only read about these and did not reproduce them.
- Interview answer: for a site that is down, I check DNS, then the port, then TLS, then the response and the logs, one layer at a time.

Problems and limits (honest):
- I typed echo $ instead of echo $? once and also pasted old output twice, so I had to rerun commands.
- I did not practice load balancers, Azure NSGs, DNS record types and TTL, traceroute or packet capture. 502 and 504 were only a lesson.
- The timeout test used an address that may behave differently on another network, because some networks answer with no route instead of staying silent.

## Module 39: Pipeline caching in GitHub Actions

Date: 2026-11-20

What I did:
- Wrote a workflow called caching-lab with two jobs that install the same three pinned Python packages (pandas, numpy and scipy). The no-cache job uses pip with no cache. The with-cache job uses the pip cache of setup-python.
- The workflow runs when I push a change to the caching-practice folder or to the workflow file.
- First run: no-cache took 11 seconds and with-cache took 12 seconds. The cache was empty, and it was saved at the end of that run.
- I could not re-run it from my Codespace, because the command was refused with Resource not accessible by integration. Instead I pushed a comment-only change to the workflow file to start a second run.
- Second run: the log showed Cache hit and Cache restored successfully. no-cache took 13 seconds and with-cache took 8 seconds.

What I learned:
- The first run only fills the cache, so only later runs can benefit. A cache hit is visible in the log, and I check it before I trust a timing.
- The cache key comes from a hash of requirements.txt. If I change a package version, the key changes and the next run is a cache miss.
- The gain here was about 4 to 5 seconds, because the packages are small. A bigger dependency set or a slower download would save more.
- Interview answer: I measure the slow steps first, then add caching keyed on the lock or requirements file, and I confirm the hit in the logs. Azure DevOps has the same idea in its Cache task.

Problems and limits (honest):
- Only two runs, single measurements. The no-cache job alone varied from 11 to 13 seconds, so the numbers are rough.
- gh run rerun was refused, so I used a comment-only push to trigger the second run. I did not see the output of my YAML syntax check.
- I pasted old output a few times and mistyped a branch name once, so some commands had to be rerun.
- I did not try the explicit actions/cache action, caching across branches, or the Azure DevOps Cache task.

## Module 40: Docker multi-stage builds and image scanning

Date: 2026-11-25

What I did:
- Wrote a tiny Go program and four Dockerfiles in docker-multistage: single-stage, multi-stage, multi-stage with a newer Go build stage (1.27), and multi-stage with an extra apk upgrade line.
- Built go-single (413MB on disk, 86.5MB compressed) and go-multi (15.6MB on disk, 4.95MB compressed). Both printed hello from docker.
- Scanned all images with Trivy 0.57.1 for HIGH and CRITICAL findings. go-single had 24 OS findings (22 HIGH, 2 CRITICAL) plus 21 Go binaries with 26 findings each. go-multi had 2 OS findings and 26 findings in the hello binary. go-multi-new had only the 2 OS findings. go-multi-fixed had 0.
- Broke it on purpose by copying from a stage called builder, which does not exist. The build failed at the start.

What I learned:
- Multi-stage builds keep the compiler and tools out of the final image, so it is smaller, faster to pull and has far fewer files to scan.
- A Go binary carries the Go standard library it was built with, so a small image still needs a current toolchain. Multi-stage removed the 20 tool binaries, and upgrading the build stage removed the findings in my own binary.
- The remaining 2 findings came from musl in the Alpine base. An apk upgrade line in the final stage cleared them.
- Docker treats an unknown stage name as an image name, so a typo makes it try to pull that name from Docker Hub instead of failing quietly.
- apk upgrade makes builds less repeatable. In a real project I would pin the base image by digest and rebuild on a schedule.
- Interview answer: I use multi-stage builds, a small current base, a non-root user and ordered layers, and I scan the result with Trivy in the pipeline.

Problems and limits (honest):
- The findings depend on Trivy's database today and will change. I did not open the CVE pages myself.
- I pasted old output twice and stopped one scan early with Ctrl+C, so I had to rerun commands.
- The base image tags were not pinned by digest. I set a non-root user but only checked that the program printed its message.
- I did not try distroless or scratch images, a dockerignore file or build cache mounts, and I did not deploy these images anywhere.

## Module 41: Ingress with Traefik in kind

Date: 2026-11-25

What I did:
- Found out that the NGINX ingress controller is retired, so I used Traefik instead, which still reads normal Ingress objects.
- Made a new kind cluster, ingress-lab, with a port mapping from node port 30000 to Codespace port 8080. I loaded the Traefik and busybox images into it by hand, and installed Traefik with Helm as a NodePort service.
- Before any rules existed, curl returned Traefik's own 404 page not found, which proved the traffic reached the controller.
- Deployed two small apps, web and api, each with a Service, and one Ingress with two path rules. /web returned hello from web, /api returned hello from api, and /other returned 404.
- Scaled api to zero pods. /api returned 503 with no available server while /web kept working. Scaling back to one pod restored it.
- Deleted the cluster afterwards. The kind config, the app files and the Ingress file are saved in ingress-practice.

What I learned:
- An Ingress is only a set of rules, and it does nothing without a controller. The controller reads the rules and routes HTTP traffic by path or host to Services.
- The three answers I saw: 404 means no rule matched, 503 with no available server means the Service has no ready pods behind it, and 200 means the route and the backend are healthy.
- A Helm chart checks the settings I give it. My first guess, service.type, was rejected, and helm show values showed the right key, service.spec.type.
- Interview answer: Service gives one app an address, Ingress routes HTTP from one entry point to many Services and needs a controller. If an Ingress does nothing, I check that a controller is running, that the rules match, and that the Service has ready pods.

Problems and limits (honest):
- The official Traefik page does not cover kind. The NodePort and port mapping setup was my own design and I tested it in this lab only.
- The Codespace slept and the cluster restarted. I saw connection reset and a temporary Forbidden error, and it cleared by itself without recreating the cluster.
- The node label ingress-ready in my kind config is not needed for Traefik. I did not remove it.
- I did not try host-based routing, TLS, pathType Exact, the Traefik dashboard, the Gateway API or any other controller.

## Module 42: CronJobs and StatefulSet updates in kind

Date: 2026-11-25

What I did:
- Reused the kind cluster named config. My kubeconfig had lost its context (kubectl tried localhost:8080), and kind export kubeconfig --name config fixed it.
- Made a CronJob named ticker that runs every minute and prints the date. The Job names carry the scheduled time in minutes, so they went up by one each minute. The logs showed the time in UTC.
- Set successfulJobsHistoryLimit to 2. After the fifth run only the two newest finished Jobs and their pods were left, and the older ones were deleted automatically.
- Added sleep 90 so each run took about 92 seconds while a new run was due every 60. With concurrencyPolicy Allow, two Jobs were Running at the same time.
- Switched to Forbid. The CronJob events then showed JobAlreadyActive with the message that the prior execution is running and the policy is Forbid, so a run was skipped.
- Suspended the CronJob with a patch. About 3 minutes later it showed SUSPEND True, ACTIVE 0 and no new Job.
- Made a 3-pod StatefulSet named web with a headless Service. Set partition 2 and changed the image to busybox:1.36.0. Only web-2 was replaced. Then I set partition 0 and web-1 followed, then web-0, one at a time.
- Broke it on purpose with image busybox:9.9.9. web-2 was replaced first and went to ErrImagePull and ImagePullBackOff with a not found error, and web-0 and web-1 were not touched.
- Changed the image back to a good tag. web-2 stayed stuck for more than a minute, so I deleted that pod, and the new web-2 came up on the good image.
- Deleted both lab namespaces afterwards. The two YAML files are saved in cronjob-practice.

What I learned:
- A CronJob makes a Job on a schedule, and the Job makes the pod. The history limits only delete finished Jobs. A Job that is still running is never cleaned up.
- concurrencyPolicy decides what happens when a run is still going. Allow starts another run and they overlap, Forbid skips the new run, and Replace kills the old run. I tested Allow and Forbid.
- suspend pauses the schedule without deleting the CronJob or its history.
- A StatefulSet rolling update replaces pods in reverse order, one at a time, and waits for each pod to be Ready. The partition value means only pods with an ordinal at or above it are updated, so partition 2 on three pods is a canary on web-2, and lowering it to 0 rolls out the rest.
- A bad image stops a StatefulSet rollout at the first pod it touches, so the others keep serving the old version. This is the safety feature.
- Fixing the spec did not clear the stuck pod by itself in my run. A pod that is not Ready stayed on the bad image until I deleted it.
- Checking right after a change often showed the old state. I learned to wait for the controller and then check again.
- Interview answer: A CronJob overlap is controlled by concurrencyPolicy, with Allow, Forbid and Replace, and the Forbid skip shows up as a JobAlreadyActive event. For a safe StatefulSet release I use partition to update the highest ordinal first, check it, and then lower the partition.

Problems and limits (honest):
- Every result is from one run on a one-node cluster, so the timings are single measurements.
- The two Jobs that overlapped right after I switched to Forbid were most likely started under Allow. The Forbid proof is the JobAlreadyActive event, not those two Jobs.
- I only checked the suspended CronJob about 3 minutes after suspending it. I did not check the Job list again before deleting the namespace, and I did not check what happened to the Job that was running at that moment.
- Pods took about 30 seconds to stop. I think the container ignores the stop signal, but I did not test that.
- The pods showed 3 restarts later. My guess is the sleep 3600 command ending and the Codespace idling, but I did not check the cause.
- The saved statefulset-update.yaml has the first image and no partition. The updates were done with kubectl patch and kubectl set image, so the file shows only the starting state.
- The StatefulSet had no volume claim templates, so I did not test whether data survives an update.
- I did not try the Replace policy, startingDeadlineSeconds, the timeZone field, the OnDelete strategy or the Parallel pod management policy.

## Module 43: Resource requests, limits and QoS in kind

Date: 2026-11-26

What I did:
- Reused the kind cluster named config. I started the lab the evening before and finished it the next morning, after the Codespace had slept. The cluster was still running.
- Made a pod named mem-hog with a memory request of 20Mi and a limit of 50Mi. Its command, exec tail /dev/zero, keeps reading data with no line breaks, so memory grows without end. The pod went to OOMKilled with exit code 137. I set restartPolicy to Never so the status stayed visible.
- Made a pod named big-ask that requested 100 CPUs. It stayed Pending and never crashed. The scheduler event said FailedScheduling, 0/1 nodes are available, 1 Insufficient cpu.
- Looked at the node with kubectl describe node. CPU requests were 950m, shown as 47 percent, so the node has about 2 CPUs. The CPU limits column showed 0 because I set none.
- Changed the request to 100m. I deleted the pod and applied it again, and it went to Running. I did not try a plain apply first, so I did not see the error that a pod spec cannot be changed in place.
- Checked the QoS class of both pods with a custom-columns query. Both were Burstable.
- Deleted the lab namespace afterwards. The two pod files are saved in resources-practice.

What I learned:
- A request is what the scheduler reserves and counts when it places a pod. A limit is the ceiling while the container runs. A container that goes over its memory limit is killed, and the pod shows OOMKilled with exit code 137, which is 128 plus signal 9.
- A Pending pod has not crashed, because it never got onto a node. The scheduler event under kubectl describe pod says why, here that one node did not have enough CPU. I had already practiced this in an earlier module with 64 CPU, so this part was a repeat.
- kubectl describe node shows Allocated resources, which is the sum of the requests of the pods placed on it as a percentage of the node. A Pending pod is not counted in those numbers.
- I deleted and recreated the pod to change its request. I was told a pod spec cannot be changed in place for resources, but I did not run a plain apply first, so I did not see that error myself.
- Both of my pods had the QoS class Burstable. From general Kubernetes knowledge, Guaranteed needs requests equal to limits for CPU and memory in every container, and BestEffort means no requests or limits and is evicted first. I did not create either of those.
- Interview answer: For a Pending pod I read the events under describe pod and look for insufficient CPU or memory, taints, or a volume that is not bound. For a container that restarts with exit code 137 and OOMKilled, I raise the memory limit or fix the memory use, and I set requests from measured usage.

Problems and limits (honest):
- Every result is from one run on a one-node cluster.
- The memory-hog command was my own design. It worked on the first try here, and I did not measure how much memory it used before it was killed.
- I did not try CPU limits or CPU throttling, the Guaranteed or BestEffort classes, the eviction order under real memory pressure, a LimitRange, a ResourceQuota or autoscaling.
- The memory-hog pod used restartPolicy Never, so I did not see CrashLoopBackOff for it.

## Module 44: Gateway API with Traefik in kind

Date: 2026-11-26

What I did:
- Read the Traefik v3.8 docs for the Gateway API provider before starting. They install the Gateway API CRDs from release v1.7.0 and turn the provider on with providers.kubernetesGateway.enabled.
- Reused the kind cluster named config. I loaded the traefik v3.8.0 image into it by hand, applied the CRDs, and installed the traefik chart 43.0.0 with the Gateway provider on and a ClusterIP service.
- The chart made its own GatewayClass named traefik and a Gateway named traefik-gateway in the traefik namespace. The class showed Accepted True and the Gateway showed Programmed True. The provider is off by default, and gateway.enabled is true by default once it is on.
- The Gateway had one listener named web on port 8000, which matches Traefik's own web entrypoint, and its allowedRoutes setting was from Same.
- Reused the web and api apps from the Ingress lab in a new namespace, gw-lab, and wrote one HTTPRoute with two path rules, /web and /api.
- The route was refused. Accepted was False with the reason NotAllowedByListeners, while ResolvedRefs was True. The route was in gw-lab and the Gateway only accepted routes from its own namespace.
- Fixed it with helm upgrade and gateway.listeners.web.namespacePolicy.from=All. The listener then showed from All and the route became Accepted.
- Used kubectl port-forward on port 8081. /web returned hello from web, /api returned hello from api, and /other returned 404. The browser got 404 on the root path, because no rule matches it.
- Broke it on purpose with a wrong Service name. ResolvedRefs went to False with BackendNotFound, /api returned HTTP 500 with an empty body, and /web kept working.
- Applied the correct route file again to fix it. I did not record the result of that check.
- Removed the namespaces, the Helm release and the Gateway API CRDs afterwards. The app files and the route file are saved in gateway-practice.

What I learned:
- The Gateway API splits what Ingress puts in one object. A GatewayClass names the controller, a Gateway is the entry point with its listeners, and an HTTPRoute holds the routing rules. The platform side can own the Gateway and the app side can own the routes.
- A Gateway decides which namespaces may attach routes to it. Mine allowed only its own namespace, so a route in another namespace was refused with NotAllowedByListeners. The route status told me this without reading any logs.
- A listener port has to match a port Traefik really listens on. The chart's Gateway used 8000, the same as the web entrypoint, and the Service port 80 forwards to it. I had to read the chart's values and the Gateway to find that out.
- The route status has two separate conditions. Accepted says whether the Gateway took the route, and ResolvedRefs says whether the backend Services exist. A missing backend showed ResolvedRefs False with BackendNotFound while the other route kept working.
- A 404 on the root path was Traefik answering because no rule matched, which proves the traffic reached the controller.
- Setting from All is fine in a lab. On a shared cluster I would use a selector on namespace labels so only approved namespaces can attach routes.
- Interview answer: Ingress is one object for routing with controller-specific annotations, and the Gateway API separates GatewayClass, Gateway and HTTPRoute so platform and app teams own different parts. If a route does not work I read its status conditions first, Accepted for the Gateway side and ResolvedRefs for the backend side.

Problems and limits (honest):
- Every result is from one run on a one-node cluster with one controller, Traefik chart 43.0.0, so the Gateway values and behaviour are specific to that chart version.
- The value shape for namespacePolicy was my own guess from the Gateway API field. It worked, and the listener showed from All afterwards, but the chart comment did not state it.
- The standard install of the CRDs listed more route kinds than I expected, such as TCPRoute and UDPRoute. I do not know why, and I only used HTTPRoute.
- I did not record the result after applying the corrected route, so the fix is not proven in my notes.
- Access was only through kubectl port-forward, so I did not test a real external address or a load balancer.
- I did not try weighted traffic splitting, header matching, hostnames, TLS or HTTPS, a ReferenceGrant for backends in another namespace, a ListenerSet, a selector namespace policy, or the ingress2gateway conversion tool.

## Module 45: HPA autoscaling with metrics-server in kind

Date: 2026-11-26

What I did:
- Checked first that kubectl top nodes failed with Metrics API not available, and that no metrics API was registered.
- Applied the metrics-server release manifest. I applied it twice with different versions, so the Deployment ended on image v0.9.1 with two ReplicaSets and two pods.
- Both pods showed CreateContainerConfigError after the Codespace had slept. The event said services have not yet been read at least once, cannot construct envvars, which cleared by itself when the kubelet restarted the containers.
- The real problem was that the pods never became ready. The readiness probe returned HTTP 500, and the log said the node certificate could not be validated because it had no IP SANs. The metrics API showed False with MissingEndpoints.
- Added the flag --kubelet-insecure-tls with a JSON patch. The new pod became ready and kubectl top nodes showed 128m CPU at 6 percent and 1253Mi memory at 15 percent. The flag turns off the certificate check, so I used it only in this throwaway cluster.
- Made a Deployment named burner with a CPU request of 100m and a limit of 200m, and an HPA with a 50 percent CPU target, 1 to 4 replicas and a 60 second scale-down window. The idle pod used 0m and the HPA showed 0 percent of 50 percent.
- Changed the pod command to an endless loop. The pod used 202m, the HPA showed 200 percent of 50 percent and went from 1 to 4 replicas in one jump. I had predicted steps, and that was wrong.
- Changed the command back to sleep. The rollout replaced the pods, the target showed unknown for a short time, and the HPA then scaled back to 1 with the reason All metrics below target. The two rescale events were about 2.5 minutes apart. I did not note the exact time from my patch to the scale-down.
- Removed the whole resources block. At first the HPA showed unknown with the message did not receive metrics for targeted pods, which also happens for a brand-new pod. A few minutes later the condition said missing request for cpu in container burner.
- Deleted the hpa-lab namespace afterwards and left metrics-server installed. The two files are saved in hpa-practice.

What I learned:
- An HPA and kubectl top both need metrics-server. Without it, kubectl top says Metrics API not available.
- The HPA measures CPU as a percentage of the pod's CPU request, not of the node. With a 100m request and a pod using 200m, it saw 200 percent, and with a 50 percent target it asked for 4 times as many pods, which is the maximum I had set.
- The HPA reacts with a delay. The metrics lag by about a minute, and the HPA checks about every 15 seconds. A new pod shows unknown for the first minute, so I wait before deciding something is broken.
- Scaling down is held back by a stabilization window. I shortened it to 60 seconds for the lab, so these timings are not the default behaviour.
- With no CPU request, the HPA cannot compute a percentage. The condition ScalingActive was False, and after a few minutes its message named the pod and the container that had no CPU request.
- A CreateContainerConfigError with the message about services not yet read can be a short start-up error after a cluster restart. It cleared by itself. The real problem was a different one, and I only found it by reading the pod log.
- In kind, metrics-server could not validate the node certificate. The flag --kubelet-insecure-tls fixed it, but it turns off a security check, so it belongs in a lab and not in a real cluster.
- Interview answer: An HPA scales a Deployment on average utilization against a target, and it needs metrics-server and CPU requests on the pods. If the target shows unknown, I check that kubectl top works, that the pods have requests, and what the conditions in kubectl describe hpa say.

Problems and limits (honest):
- Every result is from one run on a one-node cluster, so the timings are single measurements. The Codespace also slept during the lab.
- I applied metrics-server twice with different versions and ended with two ReplicaSets. I did not work out exactly which pod ran which version.
- The load was a pod burning its own CPU in a loop, not real traffic, so I did not test the HPA under a request load.
- I did not record the exact time between my patch and the scale-down to 1 pod.
- I did not run the check that the pod had an empty resources block. The HPA message named the missing request, which is what I relied on.
- I did not try memory metrics, several metrics at once, custom or external metrics, the vertical pod autoscaler, a cluster autoscaler, KEDA, or the default scale-down window.

## Module 46: Pipeline performance with GitHub Actions

Date: 2026-11-26

What I did:
- Wrote a workflow named perf-lab that runs on a push to the perf-practice folder or to the workflow file, and can also be started by hand. This is GitHub Actions, used as a stand-in because Azure DevOps is blocked on my network.
- Compared one job with three 20-second steps against a matrix of three parallel jobs doing the same work. The sequential job took 1m3s, and the parallel jobs took 23s, 23s and 22s. The matrix finished in about 23 seconds on the clock but used about 68 seconds of runner time in total, against 63 for the sequential job.
- Added a concurrency group with cancel-in-progress and pushed twice, about 8 seconds apart. The older run stopped at about 24 seconds and all four of its jobs were cancelled, with the annotation Canceling since a higher priority waiting request exists. The newer run finished with success in 1m22s.
- Pushed a file outside the path filter, and no perf-lab run started.
- Added a job that sleeps for 120 seconds with timeout-minutes set to 1. It was stopped with the annotation that the job exceeded the maximum execution time of 1m0s. It showed 1m14s in total, and the other four jobs passed.
- Removed the hung job and the test file afterwards. The workflow and a small readme are saved in the repo.

What I learned:
- Parallel jobs save time on the clock but not runner time. The matrix finished in about a third of the time, and each job paid its own start-up, so the total was slightly higher. It pays off when the jobs are independent and long compared with their start-up.
- From general knowledge, not tested here: on a private repo each job is billed rounded up to the next minute, so many short parallel jobs can cost more than one longer job. My repo is public, so I was not charged.
- A concurrency group with cancel-in-progress stops an older run when a newer push arrives on the same branch. The cancelled run used about 24 seconds instead of about 63. I would not use it on a deployment workflow, because it could cancel a deploy half way.
- A path filter stops a run from starting at all when the changed files do not match. With hundreds of pipelines this is probably the biggest saving of the four, but I only tested it on one workflow.
- timeout-minutes stops a hung job at the limit. Without it, a job runs until the default limit, which I believe is much longer, but I did not test the default.
- I believe the Azure DevOps equivalents are parallel and matrix strategies, trigger paths, batch for superseded runs, and timeoutInMinutes, but I did not try any of them.
- Interview answer: To make slow pipelines faster and cheaper I run independent jobs in parallel, cache dependencies, filter triggers by path, cancel superseded runs on branches, and set timeouts so a hung job cannot burn minutes.

Problems and limits (honest):
- This was GitHub Actions on a public repo, not Azure DevOps, and every result is a single run with sleep commands, not real builds.
- I did not test billed minutes, self-hosted agent sizing, cost tracking, or combining caching with a matrix.
- I did not test cancel-in-progress on pull requests or on a deploy workflow, and I did not test the default job timeout.
- The second run in the cancel test took 1m22s against 1m7s for the first run. That is one measurement each, and I do not know the reason.

## Module 47: Pod security with securityContext and Pod Security Admission in kind

Date: 2026-11-26

What I did:
- Reused the kind cluster named config and made a namespace named psa-lab. I labelled it with enforce set to restricted, which is the strictest built-in Pod Security level.
- Applied a plain busybox pod with no securityContext. The API server refused it and listed four problems: allowPrivilegeEscalation was not false, capabilities were not dropped, runAsNonRoot was not true, and there was no seccompProfile.
- Wrote a second pod that set runAsNonRoot, runAsUser 1000, a RuntimeDefault seccompProfile, allowPrivilegeEscalation false and drop ALL for capabilities. It was accepted and ran, and id showed uid 1000 with gid 0.
- Applied a Deployment with the plain pod template. The Deployment itself was accepted and showed 0 of 1 ready, no pod appeared, and the ReplicaSet events showed FailedCreate with the same violates PodSecurity message, repeated as it retried.
- Changed the namespace to enforce baseline and warn restricted. The Deployment got its pod by itself without any re-apply. Applying the plain pod again printed a warning that it would violate restricted, and the pod was created.
- Applied a pod with privileged set to true. The baseline level refused it with the message that privileged must not be set.
- Deleted the namespace afterwards. The three pod files and the Deployment file are saved in psa-practice.

What I learned:
- Pod Security Admission is built into Kubernetes and is switched on by labels on a namespace. There are three levels, privileged, baseline and restricted, and three modes, enforce, warn and audit. I tried enforce and warn, and I did not try audit.
- The restricted level wants four things on a pod, and the error message names each one, so I could fix the pod by reading it.
- runAsNonRoot only works if the container really runs as a non-root user. Busybox runs as root by default, so I also set runAsUser 1000. I did not test what happens without it.
- A Deployment can be accepted while its pods are blocked. The failure shows up in the ReplicaSet events, so with 0 of 1 ready and no pods I run kubectl describe rs.
- Warn mode shows what would break without blocking it, so a sensible rollout is to enforce baseline and warn about restricted, fix what the warnings list, and then enforce restricted.
- The baseline level allows root but still blocks things like a privileged container.
- Interview answer: Pod Security Admission checks each pod when it is created, using namespace labels. I use baseline or restricted on application namespaces, I check warnings before enforcing, and if a Deployment has no pods I read the ReplicaSet events.

Problems and limits (honest):
- Every result is from one run on a one-node cluster. The level was set to latest, so the exact messages may change between Kubernetes versions.
- I did not try audit mode, exemptions, cluster-wide defaults, readOnlyRootFilesystem or runAsGroup. The group stayed 0 in my secure pod.
- I did not test what happens to pods that already exist when the level changes.
- I did not look at admission tools such as Kyverno or Gatekeeper, or check an image that already has a non-root user built in.

## Module 48: GitOps with Argo CD in kind

Date: 2026-11-26

What I did:
- Reused the kind cluster named config and installed Argo CD v3.5.6 from the release install.yaml with server-side apply. The pods came up after a short wait.
- Made a throwaway branch named gitops-lab, because main is protected. It held a small Deployment named hello (busybox 1.37.0, 2 replicas) under gitops-practice/app.
- Wrote an Application named hello that tracks the gitops-lab branch, with automated sync, prune, selfHeal and CreateNamespace. The cluster then showed 2 pods, Synced and Healthy.
- Changed replicas from 2 to 3 in Git and pushed. The cluster stayed at 2 pods for some minutes and then made the third pod by itself, before I ran a manual refresh.
- Scaled the Deployment to 1 by hand with kubectl. Within seconds Argo CD replaced the pods and the Deployment was back at 3 of 3.
- Pushed a bad image tag (busybox 9.99.99) on purpose and asked for a refresh. The Application showed Synced and Progressing. One new pod was in ImagePullBackOff and the 3 old pods kept running.
- Changed the tag back in Git and pushed. The broken pod went away and the Application returned to Synced and Healthy with the same 3 old pods.
- Deleted the Application, the gitops-app namespace and the Argo CD install, then checked that no argoproj CRDs were left.

What I learned:
- GitOps means Git is the source of truth and a controller inside the cluster pulls from it and makes the cluster match. I did not run kubectl apply for the app after the first Application.
- Argo CD checks Git on a timer, so a push does not change the cluster at once. A manual refresh annotation asks it to check right now.
- Self-heal watches the cluster as well as Git. A manual change that disagrees with Git was reverted within seconds.
- Synced only means the cluster matches Git. It does not mean the app works. The bad image was Synced, and the health status was Progressing.
- Argo CD did not protect the app from the bad tag. The Kubernetes rolling update did, by keeping the old pods until a new one was ready.
- The GitOps way to roll back is to fix Git and let the controller follow, not to repair the cluster by hand.
- Deleting the Application did not remove the gitops-app namespace, so I deleted it by hand. My Application had no cleanup finalizer.

Problems and limits (honest):
- I predicted the manual refresh would make the third pod. It did not. The timer did, before I ran it. I did not measure the polling delay, because I do not know the exact push time.
- I did not catch the moment the Deployment was at 1 pod, so I have no exact number of seconds for self-heal. I also did not capture whether OutOfSync appeared.
- For the bad image I used the manual refresh to save time, so I did not see how long the timer would have taken.
- I did not capture the event text for the image pull error. I only saw ImagePullBackOff and the bad tag in the pod description.
- I did not wait to see whether the health status changed from Progressing to Degraded.
- I did not test prune, invalid YAML in Git, a private repo, the web UI or CLI login, Helm or Kustomize sources, ApplicationSet, projects, RBAC or a high-availability install.
- The install steps came from a release page and a third-party article, because the official page was blocked.
- Single run on a one-node kind cluster. The repo is public, so I used no credentials.

## Module 49: Kubernetes RBAC with roles and bindings in kind

Date: 2026-11-26

What I did:
- Reused the kind cluster named config. Made a namespace named rbac-lab and a service account named dev-bot, then used kubectl auth can-i with --as to test what it could do.
- Checked a brand new service account first. It could not list pods in rbac-lab or in default.
- Made a Role named pod-reader that allows get, list and watch on pods only. Before binding it, can-i list pods still said no. A role alone gave nothing.
- Made a RoleBinding to give dev-bot that role. After that it could list pods in rbac-lab, but not in default, not delete pods and not list deployments.
- Added a second RoleBinding to the built-in view ClusterRole inside rbac-lab. It could then list deployments, but still could not delete pods or list pods in default.
- Made a ClusterRoleBinding to view for the whole cluster. It could then list pods in default and kube-system, but still could not delete pods. It could not read secrets in default.
- Deleted the rbac-lab namespace. The ClusterRoleBinding was still there afterwards, so I deleted it by hand and confirmed it was gone with NotFound.

What I learned:
- An RBAC permission has three parts: who (a service account here), what (a Role or ClusterRole) and where (the namespace, or the whole cluster). Azure RBAC uses the same idea with a security principal, a role definition and a scope.
- A new identity starts with no permissions. A role does nothing until a binding connects it to a who.
- Permissions add up. The second binding added read access and took nothing away.
- A RoleBinding stays inside its namespace, even when it points to a ClusterRole. A ClusterRoleBinding opens every namespace, so the scope is the main thing to keep small.
- The built-in view role is read-only and did not allow reading secrets in default.
- A ClusterRoleBinding is not stored in a namespace, so deleting the namespace left it behind. Bindings need clean-up when an identity is removed.
- kubectl auth can-i with --as is a quick way to test permissions without making a real request.

Problems and limits (honest):
- I made a typo in the first default check (dev-botc), so that answer proved nothing. I reran it with the right name and it said no.
- I did not paste the role creation output at first. I confirmed the role with kubectl get role, because a RoleBinding can be created for a role that does not exist.
- I only tested with can-i. I did not run a real pod using the service account or make real API calls with its token.
- This was Kubernetes RBAC, not Azure RBAC. I did not practice Azure role assignments, deny assignments or Entra ID roles in this lab.
- I did not make a custom ClusterRole, test aggregated roles, or test what happens if a new service account reuses the old name.
- Single run on a one-node kind cluster. No lab files were kept, because I used kubectl commands only.

## Module 50: Health probes (readiness, liveness and startup) in kind

Date: 2026-11-27

What I did:
- Reused the kind cluster named config and made a namespace named probe-lab. Made a busybox pod named probe-demo with an exec readiness probe (cat /tmp/ready) and an exec liveness probe (cat /tmp/alive), both checking every 5 seconds.
- Deleted /tmp/ready inside the pod. READY went to 0/1 with no restart, and the events showed Unhealthy with the readiness probe failing. After I made the file again it went back to 1/1.
- My first check came too early. The readiness probe needs 3 failures in a row at 5 seconds each, so it takes about 15 seconds to show.
- Deleted /tmp/alive. The events showed the liveness probe failing and then Killing. The container was restarted inside the same pod and RESTARTS went to 1. The start command made both files again.
- About 31 seconds passed between Killing and the new Started event. I think this is the default stop wait of 30 seconds, but I did not test that.
- Made a second pod named slow-demo whose app needs about 20 seconds to make its health file, with a liveness probe that gives up after about 10 seconds. It went into CrashLoopBackOff with 4 restarts after 100 seconds and never became healthy.
- Made a third pod named slow-fixed with the same app plus a startup probe (5 second period, 12 failures allowed). It showed Startup probe failed warnings at first, then was 1/1 Running with 0 restarts at 46 seconds.
- Deleted the namespace afterwards. The three pod files are saved in probes-practice.

What I learned:
- Readiness decides whether a pod gets traffic, and liveness decides whether a container is restarted. I saw both: a failing readiness probe gave 0/1 with no restart, and a failing liveness probe killed and restarted the container in the same pod.
- A probe needs several failures in a row, so the effect shows after about failureThreshold times the period, not at once.
- A liveness probe that is too impatient for a slow app causes a restart loop. The app never gets time to start, and the pod ends in CrashLoopBackOff.
- A startup probe fixes this by holding off the liveness probe until the app has started. The fix was to give the startup probe enough room (12 checks at 5 seconds), not to loosen the liveness probe.
- The restart counter and the events lag behind a kill by a few seconds. Kubernetes folds repeated identical events into one line, so counting event lines gives the wrong number. The RESTARTS column is the one to trust.

Problems and limits (honest):
- This overlaps with my earlier entry from 2026-10-15 on deployments, probes and rollbacks. I did not check that entry before starting, because my first search only looked at Module headings. What is new here is the liveness restart, the impatient liveness loop and the startup probe.
- I only used exec probes. I did not try HTTP or TCP probes, check Service endpoints, or run a rolling update with probes in this lab.
- I did not test timeoutSeconds, initialDelaySeconds or successThreshold.
- I set terminationGracePeriodSeconds to 1 on the two slow pods to speed up the lab. That is not a production setting.
- My explanation of the 31 second gap after Killing (the default 30 second stop wait) is a guess that I did not test.
- Several of my first checks came too early, because the probes need about 10 to 15 seconds to show.
- Single run on a one-node kind cluster.

## Module 51: Composite actions in GitHub Actions

Date: 2026-11-27

What I did:
- Made a branch named composite-lab and a local composite action in .github/actions/greet with one input (who), one output (message) and two steps. The input goes through an environment variable and not straight into the run line, which is the safer pattern.
- Made a workflow named composite-lab that runs on push when the action or the workflow file changes, with contents read permission and a 5 minute timeout. It checks out the repo, calls the local action with who set to Raji and prints the output. The run succeeded and the log showed Output was Hello Raji and Done greeting.
- Removed shell from the first step on purpose. The run failed in 7 seconds, before any step of the action ran, with Required property is missing: shell, pointing at line 14.
- My first fix added the shell line twice, probably because the insert command ran twice. The run failed again with shell is already defined at line 16. I deleted the duplicate and the run passed with Output was Hello Raji.

What I learned:
- A composite action packages a few steps so that many workflows can call them. It is the step-level version of a reusable workflow, which packages whole jobs.
- Every run step in a composite action needs its own shell. Normal workflow steps do not need one. A missing shell is a hard error at load time, and a duplicate shell is a hard error too.
- An action declares inputs and outputs. The output is set by writing name=value to the GITHUB_OUTPUT file in a step, and the action maps it with value from the step id.
- Passing an input through an env variable and then using the variable in the script is safer than putting the input expression directly in the run line, because a bad value cannot become part of the command.
- A local action is called with a path that starts with ./ and needs the repo to be checked out first.
- A green run is not enough proof. I also read the log to see that the output really was Hello Raji.

Problems and limits (honest):
- Reusable workflows were already done on 2026-10-08. This lab covers composite actions only, and I did not compare the two side by side.
- I did not check my own file before pushing the first fix. A grep count would have shown 3 shell lines instead of 2 and saved one failed run.
- The step "which keyword is required" was meant as a prediction for me to write down, but I did not record my own answer before running it.
- I did not test a composite action from another repo, versioned with a tag, or published to the marketplace. I also did not test a composite action that calls another action with uses.
- I did not test what happens with untrusted input in the unsafe pattern. I only used the safe pattern.
- The checkout action is on v7, which came from an earlier Dependabot change, and it is not pinned by commit.
- Single run on GitHub-hosted runners. The workflow stays in the repo and runs again when its files change.

## Module 52: Init containers and sidecars in kind

Date: 2026-11-27

What I did:
- Reused the kind cluster named config and made a namespace named init-lab.
- Made a pod named waiter with an init container that keeps asking DNS for a service named db-svc until it exists. While the service was missing, the pod showed Init:0/1 and READY 0/1, the init log repeated NXDOMAIN and waiting, and the main container did not start.
- Made the service with kubectl create service clusterip. The pod then went to 1/1 Running, the init log showed an address for db-svc and the app printed app started. I checked a couple of minutes later, so I did not measure how long it took.
- Made a pod named bad-init whose init container exits with an error. It went to Init:CrashLoopBackOff within 7 seconds with 1 restart. The init log said failing, and asking for the app log gave a PodInitializing error because the main container never ran.
- Made a pod named logger with two containers that share an emptyDir volume. The app writes the date to a file every 2 seconds and a second container named shipper reads the file with tail. It showed 2/2 Running and the shipper log showed the date lines.
- Made a broken copy named logger-broken where the shipper has no volume mount. It still showed 2/2 Running, but the shipper log said it could not open the log file.
- Deleted the namespace afterwards. The four pod files are saved in init-practice.

What I learned:
- An init container runs to completion before the main containers start. Pods can have several, and they run one after another. This makes them a good way to wait for a dependency or to prepare something first.
- STATUS shows the progress. Init:0/1 means 0 of 1 init containers are done. A failing init container gives Init:Error and then Init:CrashLoopBackOff, and the main container never starts.
- To read an init container's log, use kubectl logs with -c and its name. Asking for the main container's log before it starts gives PodInitializing.
- A sidecar is a second container in the same pod. Containers in a pod can share files through a volume such as emptyDir, and each container must mount the volume itself.
- Running and 2/2 only prove that the processes are alive. The broken sidecar looked healthy while it did nothing, so I read its logs to find the problem.

Problems and limits (honest):
- I only used a DNS lookup as the dependency check. I did not test waiting for a real database, a TCP port or an HTTP endpoint.
- I did not measure how long the pod took to start after I made the service, because I checked a couple of minutes later.
- I used classic sidecars (a second regular container). I did not test the newer native sidecar form, which runs as an init container that keeps running.
- I did not test init container resource limits, or what happens when a sidecar crashes while the main container keeps running.
- Single run on a one-node kind cluster.

## Module 53: Taints and tolerations in kind

Date: 2026-11-27

What I did:
- Reused the kind cluster named config. It has one node, config-control-plane, and it had no taints at the start. Made a namespace named taint-lab.
- Added a NoSchedule taint (lab=special) to the node. A new pod named plain, made with kubectl run and no toleration, stayed Pending, and the event said FailedScheduling with 1 node had untolerated taint. The pods already running in kube-system stayed Running.
- Made a pod named tolerant with a matching toleration (key lab, value special, effect NoSchedule). It went to Running, while plain stayed Pending.
- Made a pod named wrongval with a toleration whose value is other. It stayed Pending with the same event message as plain, so the message alone does not say whether a toleration is missing or wrong.
- Removed the taint with the trailing minus sign. Both plain and wrongval became Running on their own, with no restart.
- Deleted the namespace and checked that the node showed Taints none again. The two pod files are saved in taint-practice. The plain pod had no file because I made it with kubectl run.

What I learned:
- A taint on a node pushes pods away. A toleration on a pod allows it onto a node with a matching taint. A taint and a toleration together control where pods can go.
- A toleration only permits a pod to land on a tainted node. It does not send the pod there, and it does not help any other pod.
- A NoSchedule taint only blocks new pods. Pods that were already running stayed, which I saw in kube-system.
- A wrong toleration (the wrong value) gives the same FailedScheduling message as no toleration at all. To find out which it is, I compare the pod's tolerations with the node's taints.
- When the taint is removed, Pending pods get scheduled by themselves, because the scheduler keeps retrying.
- Removing a taint needs the same key, value and effect followed by a minus sign. I also confirmed that no taint was left on the node, because a forgotten taint would block every new pod.

Problems and limits (honest):
- Single node cluster. I could not see pods spread between tainted and untainted nodes, or use a taint to reserve a node for special workloads.
- I did not use NoExecute, because it would have evicted system pods from my only node. I did not test PreferNoSchedule, the operator Exists, or the built-in not-ready and unreachable taints that appeared in earlier pod descriptions.
- I did not combine tolerations with nodeSelector or node affinity. A toleration alone does not pin a pod to a node.
- I did not cordon or drain the node.
- Some of my checks, such as the file contents of the copy with the wrong value, were not pasted. The behavior showed the files were correct.
- Single run on a one-node kind cluster.

## Module 54: An LLM gateway with LiteLLM and a fake model

Date: 2026-11-27

What I did:
- Made a Python virtual environment outside the repo and installed LiteLLM 1.111.0 with the proxy extras on Python 3.14. A first check said the package was not found, although the disk use had grown. A second install run finished. I did not capture the error from the first attempt.
- Wrote a tiny fake model server in Python (genai-practice/fake_llm.py) that answers on port 9000 in the standard chat format with the text FAKE reply to followed by my message. A direct call returned that answer.
- Wrote a gateway config (genai-practice/config.yaml) with one model name, fake-gpt, pointing at the fake server, a fake backend key and a fake gateway master key. Started the gateway on port 4001.
- Called the gateway with the gateway key. It returned the fake answer with the model name fake-gpt. The fake server's request count went up by exactly 1 for one good call (8 to 9).
- Asked for an unknown model name. The gateway returned HTTP 400 with an invalid model name message, and the fake server's count did not change. The models endpoint listed only fake-gpt.
- Used a wrong key. The gateway returned HTTP 400 with the message No connected db, because my gateway had no database. In a before and after test the fake server's count did not change.
- Stopped the fake server and called the gateway again. It returned HTTP 500 with a connection error and the note that no fallback was attempted, while its liveliness check still said it was alive.
- Stopped the gateway and the fake server afterwards. The two files are saved in genai-practice.

What I learned:
- An LLM gateway gives apps one endpoint in the standard chat format. It maps a gateway model name to a backend, so apps only know the gateway name and the gateway key. The backend key stays in the gateway config.
- The gateway turned away an unknown model name and a wrong key before anything reached the backend. I measured this by counting the requests the fake server received, before and after each call.
- Without a database, my gateway only knew its master key. Virtual keys, per-key budgets and revoking one key need a database.
- A gateway that is alive does not mean its models work. With the backend stopped, the liveliness check still answered while real calls returned HTTP 500. A gateway needs health checks for each model, and fallbacks.
- A before and after count is a better test than assuming. I guessed wrong twice (the wrong key status and the request count), and the measurements fixed both.

Problems and limits (honest):
- The model was a fake Python server, so there was no real LLM, no streaming, no real token counting and no latency to see.
- My gateway had no database, so I did not try virtual keys, budgets, rate limits, spend logs or per-key model access.
- I did not test fallbacks, retries, load balancing across two backends or Langfuse tracing.
- The wrong-key answer (HTTP 400 with No connected db) is specific to a gateway without a database. I do not know what a gateway with a database answers, and I did not touch the real LiteLLM setup on the server.
- I predicted a 401 for the wrong key and the result was a 400, so my prediction was wrong.
- The fake server's count jumped from 9 to 11 between two checks. I could not explain it. A before and after test showed that a wrong key did not cause it, so it was probably calls I did not paste.
- I did not capture the error from the first install attempt, which looked partial.
- The keys are fake and the master key sits in a config file in a public repo, which is fine for a lab and wrong for real use. There is no TLS or hardening.
- Single run in a Codespace on Python 3.14.

## Module 55: Two backends behind one model name in an LLM gateway

Date: 2026-11-27

What I did:
- Reused the LiteLLM environment from Module 54. Wrote a second fake model server (genai-practice/fake_llm_labeled.py) that takes a port and a name from the command line and puts the name in its answer. Started two copies, A on port 9001 and B on port 9002. A direct call to each returned its own label.
- Wrote a gateway config (genai-practice/config-two.yaml) that lists the model name fake-gpt twice, once for each backend, and started the gateway on port 4001.
- Sent 10 identical requests through the gateway. A answered 3 and B answered 7. The split was uneven, which fits a random pick, but it was one run.
- Stopped backend A and sent 10 more requests. All 10 returned HTTP 200 and all 10 were answered by B, so the client never saw a failure.
- Stopped backend B as well. Three requests returned HTTP 500, and the gateway liveliness check still said it was alive.
- Started backend A again and sent 5 requests straight away. All 5 returned HTTP 200, so I saw no waiting period before the gateway used it again. I did not run the planned second batch after 60 seconds, because the first batch had already succeeded.
- Stopped the gateway and the fake servers afterwards. The new files are saved in genai-practice.

What I learned:
- A gateway can have several backends behind one model name. The client only asks for the model name and never knows how many backends there are.
- With one backend down, the client saw no failures in my test. The gateway kept the dead backend out of the way. I do not know whether it retried each failed request or set the backend aside, because I did not read the reason in its log.
- With every backend down, the client gets an error (HTTP 500) while the gateway itself stays alive. So a liveliness check on the gateway says nothing about whether its models work.
- When the backend came back, the gateway used it at once in my test. I saw no waiting period.
- Counting answers over several requests shows the real behaviour. Looking at one answer would have hidden the split and the failover.

Problems and limits (honest):
- The backends were fake Python servers, so I saw nothing about real latency, real errors such as rate limits, streaming or token cost.
- The 3 and 7 split came from a single run of 10 requests. It is consistent with a random pick, but I did not test the routing setting or try more requests.
- I did not read the gateway log for the retry or cooldown reason. I searched for it, but I did not paste the result, so I do not know what it showed.
- I did not set up fallbacks to a different model, a retry count, a cooldown time or weights.
- The recovery test used one restart a couple of minutes after the failure. A different timing could behave differently. I also never confirmed from the answers that A, and only A, replied after the restart.
- No database, so no virtual keys, budgets or per-key limits. The keys are fake and in a config file in a public repo, which is fine for a lab only.
- Single run on a Codespace with Python 3.14.

## Module 56: Debugging a pod without a shell using kubectl debug

Date: 2026-11-27

What I did:
- Reused the kind cluster named config (Kubernetes v1.37.0) and made a namespace named debug-lab. Made a pod named nosh from the pause image, which has no shell. It showed 1/1 Running.
- Tried kubectl exec with sh. It failed with an error saying the executable sh was not found in the path. The pod logs were empty.
- Used kubectl debug to add a debug container with the busybox image to the running pod. The pod was not restarted (RESTARTS stayed 0) and the debug container showed up under the pod's ephemeral containers.
- Ran kubectl debug again without the target option. The process list in the debug container showed only its own ps command and nothing from the pod's program.
- Each kubectl debug run added one more debug container. After a few runs the pod listed three of them.
- My first attempt to read the process list with the target option was lost, because I deleted the namespace before reading the logs. I made a fresh pod, added one debug container with the target option and read its log. The list showed the pause program as PID 1 (user 65535) and the debug container's own ps (root).
- Deleted the namespace afterwards. No lab files were kept, because everything was done with kubectl commands.

What I learned:
- kubectl debug adds a temporary debug container to a running pod. It brings its own image, so I can debug a pod whose image has no shell without changing the pod or restarting it.
- With the target option, the debug container shares the process space of the target container, and I could see the pod's own program (pause as PID 1). Without it, the debug container only saw its own processes.
- The debug container is a separate container and can run as a different user. The pod's program ran as user 65535 and my debug container ran as root.
- Every kubectl debug run adds another container to the pod. As far as I know, they cannot be removed until the pod is deleted, but I did not test that.
- kubectl printed a warning that all commands and output from a debug session are recorded in the container logs, including any credentials typed in. Debug sessions need the same care as any shell on a production pod.

Problems and limits (honest):
- I used one image (busybox), one tiny pod and one cluster. I did not debug a real distroless application.
- I did not try looking at the target container's files through its process, using network tools, or tracing system calls.
- I did not try the copy mode (making a debuggable copy of a pod), debugging a node, or the debug profiles.
- I did not test whether ephemeral containers can be removed, who is allowed to add them, or whether a restricted Pod Security level blocks them.
- My first attempt to read the target process list was lost because I deleted the namespace too early. I redid it with a fresh pod and the result was confirmed.
- Single run on a one-node kind cluster with Kubernetes v1.37.0.

## Module 57: Reviewing an Azure Pipelines Key Vault file

Date: 2026-12-02

What I did:
- Read the practice pipeline azure-pipelines-practice/azure-pipelines-keyvault.yml, which reads two secrets from Key Vault and passes them to a deploy script. All names in it are placeholders.
- Got a review of it. What it does well: the secrets filter names only two secrets, the secrets reach the script through env, and there are no real values in the file.
- The review listed these weaker points: the deploy was a plain script step with no environment, so no approvals or history; the image was ubuntu-latest, which changes over time; the secrets were fetched for the whole job; there was no timeout; the service connection settings and the deploy script were not visible.
- Applied five changes. Moved the steps into a deployment job tied to an environment named dev, pinned the image to ubuntu-24.04, set a 15 minute timeout, added an explicit checkout step, and set RunAsPreJob to false so the secrets are fetched only in the deploy steps.
- Checked the new file with a YAML parser. The syntax is valid and the file is 29 lines.

What I learned:
- A deployment job tied to an environment makes approvals, checks and deployment history possible. A plain script step has none of these.
- ubuntu-latest changes over time, so a pinned image version makes runs more repeatable.
- Fetching secrets only in the steps that need them limits which steps can read them. Every step after the fetch, including third-party tasks, can see the values.
- As far as I know, a deployment job does not check out the repo by itself, so a script that lives in the repo needs an explicit checkout step. I could not test this.
- A valid YAML syntax does not mean Azure DevOps accepts the pipeline. The parser only checks the YAML, not the Azure Pipelines rules.

Problems and limits (honest):
- I did not run this pipeline. Azure DevOps is blocked from my Codespace, so none of the changes were tested there.
- I did not write my own review first. I read the review I was given and then looked at the file, so I did not practice finding the problems myself.
- I did not choose the changes myself either. The five changes were picked for me from the review list, and I applied them.
- I did not check the service connection settings, the deploy script, or whether the environment named dev already exists or gets created on first run.
- I did not validate the file against an Azure Pipelines schema, and I did not review the other three pipeline files in the folder.
- The diff is large because moving the steps under stages changes the indentation of almost every line.

## Module 58: Kubernetes Services and DNS (headless, normal, ExternalName)

Date: 2026-12-02

What I did:
- Created a StatefulSet with 2 pods (web-0, web-1) and a headless Service (clusterIP None) in a namespace called dns-lab.
- Used a busybox test pod to look up names. nslookup web returned two addresses, the two pod IPs (10.244.0.6 and 10.244.0.7), not one Service IP.
- Looked up per-pod names. The full names web-0.web.dns-lab.svc.cluster.local and web-1.web.dns-lab.svc.cluster.local returned the right pod IPs.
- Created a normal Service (web-normal) for the same pods. It got one virtual IP (10.96.97.224) and its endpoints listed both pods.
- Created an ExternalName Service (alias) pointing at web-0.web.dns-lab.svc.cluster.local. ping alias reached the web-0 pod IP.
- Broke it on purpose: patched alias to point at web-9, which does not exist.
- Cleaned up by deleting the namespace and checking that only system pods were left.

What I learned:
- A headless Service has no virtual IP. DNS returns the pod IPs directly, and a StatefulSet pod gets its own stable name (pod.service.namespace.svc.cluster.local).
- A normal Service returns one virtual IP and does not create per-pod names. web-0.web-normal gave bad address.
- A ClusterIP does not answer ping (100% loss) but traffic on the Service port works. A wget to port 80 got an HTTP 404 from the busybox web server, which proves the connection works.
- An ExternalName Service is only a DNS alias with no IP of its own. Kubernetes accepted a patch to a name that does not exist, and the error only showed up when something tried to look it up (bad address). The Service object still existed.
- busybox nslookup prints extra NXDOMAIN lines for search-domain guesses. The answer is the Name and Address lines at the top.

Problems and limits (honest):
- nslookup web-0.web (short name) gave NXDOMAIN, but ping web-0.web worked and the full name worked with nslookup. I think it is a busybox nslookup quirk with names that contain a dot. I did not confirm the exact reason.
- Before the lab, kubectl get nodes first gave connection refused and then Forbidden after the kind container restart. It worked after waiting a short time. I think it was a startup delay, but I did not see the cause.
- ExternalName was only tested against a name inside the cluster, not a real external site.
- I did not check the wget to web-0.web (a per-pod HTTP request) and did not test StatefulSet pods being recreated with the same name and a new IP.
- Predictions were not written down in every step.

## Module 59: HPA under real request load, and scale-down timing (follow-up to Module 45)

Date: 2026-12-03

What I did:
- Module 45 already covered HPA with a CPU-burning loop and a missing request. This lab repeated parts of it and added real traffic.
- Checked that metrics-server was running and that kubectl top nodes returned numbers.
- Created a Deployment (php-apache, image registry.k8s.io/hpa-example, CPU request 200m, limit 500m) and a Service in a namespace called hpa-lab.
- Created an HPA with 1 to 4 replicas, a CPU target of 50 percent, and a scale-down stabilization window of 60 seconds.
- Started a busybox pod that sent web requests to the Service in a loop. The Deployment grew from 1 pod to 3 and then to 4. At 3 pods each used about 200m CPU, which is about 100 percent of its request.
- Deleted the load pod. The events showed 4 to 3 and then 3 to 1, 15 seconds apart.
- Removed the resources section from the Deployment as a break step. This repeated Module 45.
- Deleted the namespace and checked that it was gone.

What I learned:
- The rule is: desired pods = ceil(current pods x current CPU percent / target percent), capped by min and max replicas. At 3 pods and 100 percent against 50 percent, the answer is 6, so it stopped at the maximum of 4.
- Under real requests, scale-up started about 25 to 40 seconds after the load began. Scale-down took about 3 minutes after the load was removed and went 4 to 3 to 1.
- A brand-new pod first gave no metrics returned from resource metrics API, which was only metrics lag. The real cause, missing request for cpu, appeared about a minute later. Waiting before reading the message mattered.
- kubectl top still showed CPU use for the pod after the request was removed. metrics-server and the HPA are two different things.

Problems and limits (honest):
- I started the lab before checking the log. Module 45 already covered HPA, and the files in hpa-practice were overwritten. I restored them from Git and kept today's files in hpa-load-practice.
- The first pull request (112) merged the two YAML files without this log entry, because I skipped the check of the commit contents. This entry was added in a follow-up pull request.
- I did not confirm that putting the request back restored autoscaling. The check showed unknown only about a minute after the fix, and I deleted the namespace before looking again. I am not sure the apply ran before that.
- I saw the scale-up and scale-down steps in the HPA events and the pod list, not live in the watch.
- The default scale-down wait is longer than the 60 seconds I set. I did not test the default.
- Single node kind cluster, so no node scaling. Memory metrics, custom metrics and KEDA were not tried.
- I did not write down predictions before every step.

## Module 60: Reviewing and merging a Dependabot update (setup-python 5 to 7)

Date: 2026-12-03

What I did:
- Found the open Dependabot pull request (79) that bumped actions/setup-python from 5 to 7.
- Searched the repo for where the action is used. Only caching-lab.yml uses it, on two lines, and both jobs run on ubuntu-latest.
- Read the pull request diff. It changed exactly those two lines from v5 to v7 and nothing else.
- Read the release notes for v6.0.0 and v7. The one breaking change was in v6: the action moved from Node 20 to Node 24, and the notes say the runner must be v2.327.1 or later.
- Checked the pull request checks. All required checks passed, including the two caching-lab jobs that really run the action on the Dependabot branch.
- Merged the pull request with squash and checked that the workflow ran again on main and passed.

What I learned:
- Passing checks only prove something if they run the changed line. Only the two caching-lab jobs used setup-python. The other checks (terraform, bicep, helm and so on) never touch it.
- A major version bump of an action can change the Node version, and that can require a newer runner. For GitHub-hosted runners this is rarely a problem. For self-hosted runners it needs a check first.
- Reading the diff first (two lines only) and the release notes before merging is a small habit that makes a Dependabot pull request safe to merge.

Problems and limits (honest):
- I read the release notes from mirror pages and a copy of the README, not from the github.com release page itself. I did not read the v7.0.0 release page, only the v7 README.
- I did not see the runner version number in a log. I believe ubuntu-latest on GitHub is newer than v2.327.1, but I did not check it.
- The run on main took 25 seconds and passed, but it is one run of a small lab workflow, not a real project.
- I did not write down my own answer to why passing checks might not prove it is safe before checking it.

## Module 61: Signing and verifying a container image with cosign

Date: 2026-12-03

What I did:
- Installed cosign v3.1.6 from the GitHub releases page. The first run failed with permission denied until I made the file executable.
- Started a local registry (registry:2) on port 5000 and pushed busybox as localhost:5000/lab/app:1.0.
- The registry stored a different digest (66a6...) than Docker Hub (a7db...), because only the single-platform image was pushed. My docker inspect command showed the wrong digest, so I checked the digest with a request to the registry itself.
- Created a key pair with a fake password in a folder outside the repo.
- The first signing attempt used --tlog-upload=false from the help examples, and cosign 3 refused it. I made a signing config without the transparency log, using the recipe in the error message, and signing worked. The signature was stored in the same repository as a tag named after the digest.
- Verified the image by digest and by tag with the public key. Both passed.
- Tampered with the tag: pushed a different busybox under the same tag 1.0. Verifying by tag then failed with no signatures found, and verifying by the old digest still passed.
- Deleted the registry container, the local tag and the key folder. git status was clean.

What I learned:
- A signature belongs to the image digest, not to the tag. A tag is only a label and can be moved to a different image, and then the new image has no signature.
- In a Kubernetes manifest, referring to an image by digest is safer than by tag. Signing alone does not block anything. Something has to check the signature before the deploy, such as an admission policy.
- Help text examples can be out of date. cosign 3 refused the flag shown in its own help, and the error message gave the way forward.
- The digest in a local registry can differ from the Docker Hub digest. Check the digest from the registry itself before signing.

Problems and limits (honest):
- The wrong-key step was repeated later the same day with fresh keys. Verifying with the wrong public key failed with: no matching attestations, accepted signatures do not match threshold, Found 0, Expected 1. This differs from no signatures found, which I got when the tag was moved. It was one run only.
- Signing and verifying skipped the transparency log, which is not a good practice for real use. The verify output still said the log existence was verified offline, and I did not find out why.
- I did not try keyless signing, keys in a key vault, or any admission policy that blocks unsigned images in Kubernetes.
- I downloaded cosign from the latest release without checking its checksum. The program is still installed on the Codespace.
- I did not write down predictions in every step.

## Module 62: Subnet planning and overlap checking with Python

Date: 2026-12-03

What I did:
- Read about Azure networking basics (VNet and subnets, NSG rule priority, VNet peering not being transitive and needing non-overlapping ranges, private endpoints) and did a short quiz. This part was reading only, not tested in Azure.
- Used the Python ipaddress module in the Codespace to count addresses, cut a /16 into /24 subnets and check whether ranges overlap.
- Wrote network-practice/plan_check.py. It reads a text plan with one name and range per line, checks every pair for overlap, prints each clash, and exits with 1 if there is any.
- Ran it on a clean plan of four ranges. Result: 0 overlaps and exit code 0.
- Broke it on purpose by adding test 10.1.4.0/24 inside the app range 10.1.0.0/16. The script printed the clash and exited with 1.
- Tried a second break with a malformed range that has host bits set (10.4.0.5/24), then removed it.
- Restored the plan to the clean version before saving it.

What I learned:
- A range that sits inside another range overlaps with it, so a /24 inside a /16 clashes. This is the kind of mistake that makes a peering fail.
- A plan kept as a text file can be checked by a small script, and a non-zero exit code can fail a pipeline step before anyone creates the networks.
- Reading facts from the quiz: a lower NSG priority number is checked first, peering is not transitive, peered ranges must not overlap, and a private endpoint gives a service a private IP in my subnet.

Problems and limits (honest):
- No Azure subscription was used. Everything about NSG, peering and private endpoints is reading and quiz only, not tested.
- I did not see the output of the ValueError run for the malformed range, so I do not know the exact error message.
- I did not check the outputs of the address-count and subnet-listing commands in this session.
- I believe Azure reserves 5 addresses in each subnet, but I did not look it up.
- The script only checks overlap. It does not check that subnets fit inside their VNet range.
- I did not write down predictions in every step.

## Module 63: systemd in a container (units, status, journalctl, restart limits)

Date: 2026-12-03

What I did:
- Checked the Codespace first. Process 1 is docker-init and the systemctl there is only a wrapper that says systemd is not running, so I could not practice on it directly.
- Built an Ubuntu 24.04 image with systemd and ran it as a container. The first runs exited silently with code 255. Adding a terminal (-t) and debug logging showed the reason: it could not mount tmpfs on /run/lock. Mounting /run/lock myself fixed it.
- systemctl is-system-running said degraded. systemctl --failed showed one failed unit, systemd-resolved. Its log said it failed to keep CAP_SYS_ADMIN, with exit status 217/USER, and then hit the restart limit.
- Wrote a small service (ticker) that prints a line every 5 seconds. Started it, read its status and its journal. It showed active (running) and a tick every 5 seconds, but it was only started, not enabled.
- Wrote a crasher service with Restart=on-failure and RestartSec=1. It restarted once per second, and after 5 restarts systemd stopped with Start request repeated too quickly.
- Also wrote a unit with a program path that does not exist. I did not see its output.
- Removed the container and the image.

What I learned:
- degraded means the system is up but at least one unit failed. systemctl --failed lists them, systemctl status shows the reason, and journalctl -u NAME shows the log of one unit.
- Exit status 217/USER and the message about CAP_SYS_ADMIN meant the service needed a permission the container did not give it. The log line named the cause directly.
- systemd limits restarts. After 5 starts in a short time it stops and the unit stays failed, so a crashing service does not loop forever.
- start runs a unit now, and enable makes it start at boot. The ticker was disabled, and a unit with no Install section (the crasher) shows static and cannot be enabled.
- docker logs without a terminal showed nothing. Adding -t and a debug log level made systemd print its reason. I also learned that docker logs prints errors on stderr, so a pipe to tail misses them unless I add 2>&1.

Problems and limits (honest):
- This ran in a container with some mounts loosened, not on a real server. The journal here lives in memory, and real servers differ.
- I did not see the output of the broken-path unit, so I do not know its exact status code.
- I did not fix the systemd-resolved failure, and I did not use --privileged or add CAP_SYS_ADMIN.
- I did not test enabling a service at boot, timers, or editing a unit with drop-in files.
- I did not write down predictions in every step.

## Module 64: etcd health, snapshot and what is stored (kind, read-only)

Date: 2026-12-04

What I did:
- Checked that the etcd pod was running and that etcdctl 3.7.0 was available inside it.
- Checked etcd health and status using the client certificates from the kubeadm folder. The status table showed a database size of 12 MB with 1.5 MB in use (88 percent not in use), a 2.1 GB quota, and that this single node is the leader.
- Took a snapshot with etcdctl snapshot save into the etcd folder on the node, copied it to a folder outside the repo with docker cp (about 12 MB) and listed only the keys under /registry/namespaces, not any values.
- Created a namespace called snap-test. The snapshot taken before it had 0 matches for the name, and a second snapshot taken after it had 14.
- Broke it on purpose by running the health check without a client certificate. It failed with tls: certificate required and reported the cluster as unhealthy.
- Deleted the namespace, the two snapshot files on the node and my local copy.

What I learned:
- etcd is where Kubernetes keeps all of its objects. Each object is a key under /registry, for example one key for every namespace.
- A snapshot is a copy of the state at one moment. It does not change afterwards, so a namespace created later was not in it.
- etcd needs a client certificate (mutual TLS). Without one, the tool said unhealthy, but the cluster was fine. It only could not log in, so I should read the error lines above that message.
- A snapshot contains everything including Secrets, and Secrets are not encrypted in etcd unless encryption at rest is set up. It must stay out of Git and be deleted after the lab.
- A database can have a lot of free space inside it (88 percent here), and defragmentation is what reclaims it. The quota is 2.1 GB, and an etcd that reaches it stops accepting writes.

Problems and limits (honest):
- I did not do a restore. Restoring on a running cluster is risky, and I would only try it on a throwaway cluster, so the part that matters most in a real recovery is not practiced.
- This is a single node kind cluster, so there is no multi-member etcd, no leader election between members and no backup schedule.
- I did not see the output of the snapshot save command or of a snapshot status check. I know the save worked because the file existed with the expected size.
- The count of 14 matches for the namespace name was not explained.
- A namespace called dns-labs existed, created on 2026-12-02 at about the time of the DNS lab, probably by a typo of dns-lab. I deleted it without looking at what was inside, so I cannot say it was empty.
- I did not write down predictions in every step.

## Module 65: Finding who uses a port with ss and lsof

Date: 2026-12-04

What I did:
- Checked that ss and lsof were installed, then started a small Python web server on 127.0.0.1 port 8099 in the background and confirmed it answered with HTTP 200.
- Used ss -ltnp and lsof -i :8099 to find the process listening on the port. Both showed the same process ID and the same socket.
- Broke it on purpose by starting a second server on the same port. It failed with OSError Errno 98, Address already in use.
- Found the owner of the port with ss, stopped it with a normal kill (no -9), and checked that the port was free again.
- Started a new server on the same port to show that it can be reused, then stopped it and deleted the lab folder.

What I learned:
- ss -ltnp shows listening TCP sockets with the owning process. lsof -i :PORT shows the same from the file side, because a socket is a file for the process (the FD column).
- Only one process can listen on a given address and port. A second one fails with Address already in use, and the fix is to find the owner, not to retry.
- kill sends SIGTERM, the polite stop. The server ended and the port was free again right after, so kill -9 was not needed.
- With the long Python traceback, the last line is the real error. The lines above it are the call chain.
- It is easy to swap digits in a PID. I typed 30802 instead of 32802 and got No such process, so I copy the PID from the ss output.

Problems and limits (honest):
- I did not see the first stop of the original server in this session. The port was free afterwards because a new server could start on it.
- This was a local test server on 127.0.0.1 only. I did not look at connections from other machines, firewall rules, or ports on a real server.
- I did not try the OOM killer, which my earlier module also listed as not tried.
- I did not write down predictions in every step.

## Module 66: The Linux OOM killer seen from Docker (memory limit and exit 137)

Date: 2026-12-04

What I did:
- Checked the log first. Module 43 covered OOMKilled in Kubernetes, but the Linux and Docker side was marked not tried. Docker had about 8.3 GB of memory and cgroup version 2.
- Ran a Python program that fills about 200 MB of memory in a container with a 300 MB limit. It printed allocated and exited with code 0.
- Ran the same program with a 50 MB limit and swap set equal to the limit. The container exited with code 137, and docker inspect showed OOMKilled true.
- Tried to read the kernel log with dmesg. It said operation not permitted.
- Removed the test container.

What I learned:
- A memory limit is enforced by the Linux kernel. When a process goes over it, the kernel kills the process, and it does not slow down or get a gentle error.
- Exit code 137 means 128 plus signal 9 (SIGKILL). docker inspect shows the proof with OOMKilled true. Exit 137 alone could also come from a manual kill -9.
- The same program works with a bigger limit, so the program is fine and the limit is what decides.
- Setting swap equal to the limit stopped swap from hiding the problem.

Problems and limits (honest):
- I did not see the output of the 50 MB run on screen. I know the result from docker ps and docker inspect, which showed exit 137 and OOMKilled true.
- I could not read the kernel message in this Codespace because dmesg is not permitted, so I did not see the kernel log line about the kill.
- I did not try a memory limit on a systemd service or a normal process, or see how the OOM killer chooses between processes on a host.
- I did not write down my prediction before the run.

## Module 67: Kubernetes QoS classes and CPU throttling in kind

Date: 2026-12-04

What I did:
- Followed up Module 43, which only saw Burstable pods. Made a namespace qos-lab in the kind cluster and wrote qos-practice/qos.yaml with three busybox pods: g (requests equal to limits), b (requests only) and e (nothing set).
- Read the QoS class of each pod with a custom-columns query. g was Guaranteed, b was Burstable and e was BestEffort.
- Wrote qos-practice/burn.yaml with two pods that run a busy loop: burn-limited (CPU request 50m, limit 100m) and burn-free (CPU request 50m, no limit).
- Read /sys/fs/cgroup/cpu.stat inside both pods. burn-limited showed nr_periods 184, nr_throttled 153 and throttled_usec about 6.9 seconds. burn-free showed 0 for all three, and it used about 26 seconds of CPU against about 1.9 seconds for burn-limited.
- Break it on purpose: made burn-tiny (request and limit 10m, qos-practice/burn-tiny.yaml). It showed nr_periods 166 and nr_throttled 156, about 94% throttled, against about 83% for the 100m pod.
- Checked that all three burn pods stayed Running with 0 restarts.
- Deleted the namespace and checked that it was NotFound and that no burn pods were left.

What I learned:
- The QoS class comes only from requests and limits. Guaranteed needs requests equal to limits for CPU and memory, Burstable has some request or limit, BestEffort has none.
- A CPU limit makes the kernel pause the container when it uses its whole quota. The pod is not killed and does not restart. A memory limit kills it (Module 66).
- cpu.stat in the container cgroup shows throttling directly. A higher nr_throttled share means more waiting.
- A tighter limit gave a higher throttled share and about 1 percent of a core used for 10m.
- A pod with no CPU limit was never throttled and used a full core of the busy loop.

Problems and limits (honest):
- I did not write down predictions before the runs.
- I did not see the line counts of the three yaml files, so I do not know they matched the expected counts.
- The first time I read the burn pods, they did not exist because I skipped creating the file and the apply. I redid the steps in order.
- kubectl top did not show the burn pods when I first ran it (metrics lag). I did not see a later kubectl top for them, so the CPU numbers come only from cpu.stat.
- I read the throttled share as nr_throttled out of nr_periods. I did not confirm the period length in this lab, so the link to the 10 percent of a core figure is a likely reading, not a checked one.
- I did not try eviction under real memory pressure, a LimitRange, or how Guaranteed and BestEffort pods are treated by the kubelet. Only the class labels and throttling were tested.
- This was a single kind node with busybox, not a production cluster, and I did not test real Azure DevOps agents or AKS.
- Pressing Ctrl+C stopped the wait for the namespace delete. I checked again and the namespace was gone.

## Module 68: Kubernetes LimitRange and ResourceQuota in kind

Date: 2026-12-04

What I did:
- Made a namespace quota-lab and wrote quota-practice/limitrange.yaml: a LimitRange with default requests of 50m CPU and 32Mi memory, default limits of 100m and 64Mi, and a maximum of 200m and 128Mi per container.
- Created a pod (plain) with no resources set. It got the defaults put in: requests 50m and 32Mi, limits 100m and 64Mi. Its QoS class was Burstable.
- Break it on purpose: tried a pod (big, quota-practice/big.yaml) with a CPU limit of 500m. The API server refused it with "maximum cpu usage per Container is 200m, but limit is 500m". The pod did not exist afterwards.
- Added a ResourceQuota (quota-practice/quota.yaml) with requests.cpu 100m and 5 pods. It counted the pod that already existed: 1 pod and 50m used.
- Created a second pod (two), which used up the 100m. A third pod (three) was refused with "exceeded quota: rq, requested: requests.cpu=50m, used: requests.cpu=100m, limited: requests.cpu=100m".
- Checked that only plain and two existed, and that the quota showed 2 of 5 pods and 100m of 100m.
- Deleted the namespace and checked that it was NotFound and that no pods were left.

What I learned:
- A LimitRange fills in default requests and limits for containers that set none, and the pod gets them when it is created. Here that made the pod Burstable.
- A LimitRange maximum rejects a pod at creation. The pod object is never made, which is different from Pending with Insufficient cpu, where the pod exists but cannot be scheduled.
- A ResourceQuota caps the total requests in a namespace, and it counts pods that were already running.
- A pod over the quota is also refused at creation, and the error shows what was requested, used and limited.
- The default request of 50m from the LimitRange is what each pod counted against the quota.

Problems and limits (honest):
- I did not write down predictions before the runs.
- I did not see the wc -l output for limitrange.yaml. The counts for big.yaml (13) and quota.yaml (9) were as expected.
- I did not test a pod with no requests in a namespace that has a quota but no LimitRange. I expect it to be refused, but I did not see it.
- I did not try the memory side of the quota, a minimum in the LimitRange, limit to request ratios, or object count quotas other than pods.
- I did not check what happens to a running pod when the quota is lowered afterwards.
- This was a single kind node with busybox, not a production cluster, and I did not test real Azure DevOps agents or AKS.
- Pressing Ctrl+C stopped the wait for the namespace delete. The first cleanup check was a garbled paste, so I repeated it before trusting it.
- Cleanup was confirmed only by the namespace being NotFound and no leftover pods.

## Module 69: Bash scripts that fail properly (set -e, set -u, pipefail)

Date: 2026-12-09

What I did:
- Wrote bash-practice/step.sh: ls on a folder that does not exist, then two echo lines. ls returned exit code 2, the script still printed step 2 and step 3, and the whole script returned exit code 0.
- Wrote step-strict.sh with set -e. It stopped after the failed ls, did not print the next line, and returned exit code 2.
- vars.sh used an unset variable in a path. It printed "would clean: /tmp/bash-lab-" with nothing after the dash and returned 0. vars-strict.sh with set -u stopped with "ENVIRONMENT: unbound variable" and exit code 1. These scripts only print, nothing was deleted.
- pipe.sh ran ls on a missing folder piped into wc -l. It printed 0 and the pipeline exit code was 0. pipe-strict.sh with set -o pipefail printed 0 and then exit code 2.
- Break it on purpose: final.sh with set -euo pipefail and the failing pipe. It printed step 1 and 0, did not print step 2, and returned exit code 2.
- I ran every script with bash file, so I did not need chmod.

What I learned:
- A script returns the exit code of its last command, so it can return 0 even when an earlier command failed. A pipeline step can show green for this reason.
- set -e stops the script at the first failing command and returns that command's exit code.
- set -u stops on an unset variable. Without it the variable is silently empty, which is dangerous in a path used with a delete command.
- A pipe returns only the exit code of its last command unless set -o pipefail is on.
- set -euo pipefail together looks like a sensible first line for a pipeline script. That is general knowledge, I did not test it in a real pipeline.

Problems and limits (honest):
- I did not show written predictions before the runs.
- I did not see the wc -l output for vars.sh and vars-strict.sh. The other line counts were as expected.
- The exit code 2 for ls is from GNU ls on this Codespace. Other systems may differ.
- I did not test set -e inside if conditions, functions or subshells, the || true escape, trap, PowerShell error handling, or what a real Azure DevOps Bash task does with these options. I only ran the scripts in a Codespace terminal.
- A separate permissions lab in /tmp was started and left unfinished, and nothing from it is in the repo.

## Module 70: git stash and git bisect in a scratch repo

Date: 2026-12-09

What I did:
- Made a scratch repo in /tmp/git-lab, outside the POD repo, and used git -C for every command. It had one commit. I made an uncommitted change to notes.txt and an untracked file new.txt.
- git stash saved the change and git stash list showed stash@{0}. git stash pop brought notes.txt back and dropped the stash entry. A second stash pop said "No stash entries found".
- git stash -u also stashed the untracked new.txt: status was empty and ls showed only notes.txt. A plain git stash left new.txt in place, and status showed ?? new.txt.
- Made a second scratch repo, /tmp/bisect-lab, with 8 commits where commit 5 added a BUG line that stayed in every later commit. Wrote a small test script outside the repo that exits 1 if app.txt contains BUG.
- Ran git bisect start, bad HEAD, good HEAD~7 and then bisect run. Git tested commits 4, 6 and 5 and named commit 5 as the first bad commit.
- Break it on purpose: before git bisect reset the status said "HEAD detached at 16c4a32" and "You are currently bisecting". After the reset it said "On branch main" and a clean working tree.
- Deleted both scratch repos and the script and checked that they were gone.

What I learned:
- git stash saves uncommitted changes to tracked files and puts the working tree back to the last commit. stash pop restores them and removes the stash entry.
- A plain git stash leaves untracked files alone. git stash -u includes them.
- git bisect does a binary search between a good and a bad commit, so 8 commits needed only 3 tests.
- bisect run needs a test script that exits 0 for a good commit and non-zero for a bad one.
- Bisect leaves the repo on a detached HEAD until git bisect reset is run.

Problems and limits (honest):
- I did not show written predictions before the runs.
- I did not see the output of the 8-commit loop or git log --oneline. The first part of the stash run was also missing from my paste, so I repeated the plain stash and stash -u checks.
- I did not try a stash that conflicts on pop, named stashes (git stash push -m), stash apply, stash drop, or using a stash on another branch.
- I did not try bisect on a real project where the test needs a build, git bisect skip, or a manual bisect with good and bad typed one commit at a time.
- This was done in scratch repos in a Codespace, not in a pull request or a real Azure DevOps repo.
- Cleanup was confirmed by ls showing No such file or directory for the three scratch paths.

## Module 71: git interactive rebase (fixup) in a scratch repo

Date: 2026-12-09

What I did:
- Made a scratch repo in /tmp/rebase-lab, outside the POD repo, and used git -C for every command. It had 6 commits: initial commit, add notes, two typo fix commits, add feature and fix feature.
- Ran git rebase -i HEAD~5 with GIT_SEQUENCE_EDITOR changing lines 2, 3 and 5 of the to-do list from pick to fixup. The repo went from 6 commits to 3: add feature, add notes and initial commit. notes.txt and feature.txt kept all their lines.
- Compared the IDs using ORIG_HEAD and the reflog. The initial commit kept its ID (9f737e1). add notes changed from 688087e to a9680d0, and add feature from 1a5a1d5 to f8033c7. The old tip a1787e3 was still in ORIG_HEAD and the reflog.
- A rebase run with cat as the editor changed nothing: the reflog showed a start and a finish on the same commit a1787e3.
- Break it on purpose: changed pick to pik in the to-do list. Git said "invalid command 'pik'" and left the repo in "interactive rebase in progress" with 2 commands remaining. git rebase --abort put it back on main with a clean tree and the same 3 commits.
- The first scratch repo was gone before I could look at its reflog (cause not confirmed), so I rebuilt it and ran the rebase again. The IDs above are from that second run.
- Deleted the scratch repo and checked that it was gone.

What I learned:
- An interactive rebase opens a to-do list of commits, oldest first. pick keeps a commit, and fixup melds it into the commit above it and drops its message.
- GIT_SEQUENCE_EDITOR lets a command edit the to-do list, so a rebase can run without opening an editor.
- A rebase makes new commits. The commits after the changed point get new IDs and the ones before keep theirs, which is why commits that others already have should not be rebased.
- The old commits stay reachable through ORIG_HEAD and the reflog, so the old history can be found again. I did not restore it.
- A bad line in the to-do list stops the rebase before anything is changed, and git rebase --abort returns to the old state.

Problems and limits (honest):
- I did not show written predictions before the runs.
- I did not see the 6-commit git log from before the rebase in the second run, or the to-do list printed by the cat run. The ORIG_HEAD output gave the same before-history.
- I did not try reword, edit, drop or reordering lines, a conflict during a rebase, rebase --continue, or git pull --rebase.
- I did not restore the old history from the reflog after the rebase.
- This was done in scratch repos without a remote. I did not rebase a branch that was pushed or force push, and did not test a pull request or a real Azure DevOps repo.

## Module 72: bash strict mode in a real GitHub Actions workflow

Date: 2026-12-09

What I did:
- Made a throwaway branch, bash-strict-lab, with a workflow that runs only on pushes to that branch (no secrets, no third-party actions, contents: read). It had three jobs: default-shell (a failing pipe, ls /does-not-exist piped into wc -l, with no shell line), explicit-bash (the same pipe with shell: bash) and stop-on-first-error (false, then an echo).
- In the first run default-shell passed and printed "step finished". explicit-bash failed with exit code 2. stop-on-first-error failed with exit code 1, and its echo did not print.
- The logs showed the shell flags: the two steps with no shell line used "bash -e {0}", and the explicit shell: bash step used "bash --noprofile --norc -e -o pipefail {0}".
- Break it on purpose and fix: added set -o pipefail as the first line of the default-shell script. In the second run all three jobs failed, default-shell with exit code 2, and no "step finished" line printed.
- Saved a copy of the workflow as actions-practice/bash-strict-lab.yml (30 lines), outside .github/workflows so it does not run.
- Deleted the lab branch locally and on GitHub without merging it, and checked that git ls-remote printed nothing and no lab workflow was left in .github/workflows.

What I learned:
- In a GitHub Actions run step with no shell line, bash runs with -e only. A failing command on its own line stops the step, but a failing command on the left of a pipe does not.
- shell: bash adds pipefail, so the same pipe fails the step. Adding set -o pipefail inside the script gives the same result.
- The annotation shows the exit code of the failed step: 2 for the failing ls in the pipe and 1 for false.
- A workflow that only triggers on its own branch can be tried without touching main, and the branch can be deleted afterwards.
- This matches Module 69, now seen in real workflow logs.

Problems and limits (honest):
- I did not show written predictions before the runs.
- I only tested ubuntu-latest and the default bash shell. I did not test PowerShell, Windows runners, sh, or a defaults.run.shell setting.
- I did not test set -u, trap or || true in the workflow, or what the Azure DevOps Bash task does with these options. The Azure DevOps behavior is still untested.
- The two runs stay in the Actions history, and I did not delete them.
- The lab branch and its two commits were deleted, so the only saved copy of the workflow is the file in actions-practice/.

## Module 73: A local 3-tier app with Docker Compose (500, 502 and 504)

Date: 2026-12-10

What I did:
- Wrote three-tier-practice/ with app.py (a small Python standard-library app standing in for Flask, 18 lines), nginx.conf (a reverse proxy to app:8000 with proxy_connect_timeout 5s and proxy_read_timeout 3s, 8 lines) and compose.yaml (web nginx:1.27-alpine, app python:3-slim, db postgres:16-alpine with trust authentication and no published port, 20 lines).
- docker compose config -q returned exit code 0 and docker compose up -d started all three services. Only web published a port (8080). The database showed 5432/tcp without a host address.
- Healthy: curl through Nginx returned "app ok, db reachable" with HTTP 200.
- Stopped the db container: the app answered "app up, db NOT reachable" with HTTP 500, and Nginx passed it on.
- Reproduced 504 twice. A /slow request (the app sleeps 10 seconds, Nginx waits 3) gave the log line "upstream timed out (110) while reading response header". With the app container stopped, the request returned 504 after 5.0 seconds, and the log said "upstream timed out (110) while connecting to upstream".
- My prediction for the stopped app was 502, and it was wrong. A stopped container's address does not answer, so Nginx waited for the connect timeout.
- Break it on purpose for a real 502: with the app running I changed proxy_pass to app:9999 and restarted web. curl returned HTTP 502 in 0.013 seconds and the log said "connect() failed (111: Connection refused) while connecting to upstream". I changed it back to app:8000 and the request returned HTTP 200 again.
- Ran docker compose down and checked that no containers were left, nothing answered on port 8080 (000) and the file line counts were 18, 8 and 20.

What I learned:
- 500, 502 and 504 point at different layers. Here 500 came from the app (database unreachable), 502 meant Nginx could not get an answer from the app (connection refused), and 504 meant Nginx waited too long, either to connect or to read the reply.
- The Nginx error log gives the real reason (connection refused, timed out while connecting, timed out while reading), so it should be read before changing anything.
- A stopped container gave a 504 after the connect timeout, not a 502, because nothing answered at its address. A refused connection gives a fast 502.
- The timeouts in nginx.conf set how long a request waits: 5 seconds to connect and 3 seconds to read here.
- In Compose, services reach each other by service name (app, db), and only the web service published a port, so the database was not reachable from outside.

Problems and limits (honest):
- I did not show written predictions before the runs.
- I did not see the output or timing of the /slow request itself, only its Nginx log lines.
- The app is a standard-library stand-in for Flask and handles one request at a time. The database check was only a TCP connection, not a real query, and there was no RDS, load balancer, security group or AWS at all.
- The images are pinned by tag only (nginx:1.27-alpine, python:3-slim, postgres:16-alpine), not by digest.
- A browser request through the Codespaces forwarded port also appeared in the Nginx log. I left those lines out of this log because they contain a public address.
- I did not try Flask, a real Postgres query, Compose health checks, restart policies, or Nginx retries and load balancing across two app containers.
- Cleanup was confirmed by compose ps -a being empty, grep -c printing 0 and port 8080 returning 000. The three images stay on the machine.

## Module 74: Docker Compose health checks and start order

Date: 2026-12-10

What I did:
- Followed up Module 73. Copied app.py and nginx.conf from three-tier-practice/ into a new folder, compose-health-practice/, so the Module 73 files stayed unchanged, and wrote a new compose.yaml (32 lines).
- The new file gave db a health check (pg_isready -U postgres), gave app a health check (a Python request to its own page, which fails when the database is unreachable) and used depends_on with condition: service_healthy so that app waits for db and web waits for app.
- docker compose up -d waited about 18.6 seconds: db became healthy first (9.9 s), then app (6.7 s), and web started last (0.4 s). docker compose ps showed db and app as healthy and web as Up with no health state, because web has no health check.
- curl through Nginx returned "app ok, db reachable" with HTTP 200.
- Break it on purpose: stopped the db container. docker inspect showed the app container as unhealthy.
- Started db again. After about 20 seconds db and app were healthy again, and the app showed an uptime of 4 minutes, so it was not restarted.
- Ran docker compose down and checked that no containers were left, nothing answered on port 8080 (000) and the file line counts were 18, 8 and 32.

What I learned:
- A health check lets Compose tell "running" from "working". A container can be Up and still unhealthy.
- depends_on with condition: service_healthy makes docker compose up wait for a dependency to be healthy before starting the next service, so the start order was db, app, web.
- Compose did not restart the unhealthy container on its own. The app stayed up, its status changed when the database stopped, and it went back to healthy when the database came back.
- A service without a health check, like web here, shows no health state, and nothing can wait for it with service_healthy.
- Because the app's health check requests the app's own page, a database failure showed up as an unhealthy app.

Problems and limits (honest):
- I did not show written predictions before the runs.
- I did not see the config exit code, and I did not see the compose ps and curl outputs from the moment the database was stopped. Only docker inspect (unhealthy) came from that moment, so the 500 response was not seen in this module's unhealthy phase (it was seen in Module 73).
- The CREATED column showed "49 minutes ago" next to "Up 24 seconds" and I could not explain it.
- I did not test a restart policy, start_period, or whether Nginx still routes requests to an unhealthy app.
- The images are pinned by tag only, and the app's check is a simple Python request, not a real database query.
- This was done locally in a Codespace, not on a real server, AWS or Azure.
- I pressed Ctrl+C during a sleep once, which cancelled the wait, so I repeated the break-it step.
- Cleanup was confirmed by compose ps -a being empty, grep -c printing 0 and port 8080 returning 000.
## Module 75: A Flask and Postgres lab blocked by the container network

Date: 2026-12-10

What I did:
- Wrote a Flask app with a Postgres hit counter and a health route (27 lines), a Dockerfile (8 lines), an Nginx config (8 lines) and a compose file (24 lines) in flask-practice/.
- Checked the compose file with docker compose config -q; it exited 0.
- Ran docker compose up -d --build; the build failed after 105 seconds because pip could not reach pypi.org (5 retries of 15 seconds, then "No matching distribution found for flask").
- Checked from the Codespace: curl -sI https://pypi.org/simple/flask/ returned HTTP/2 200.
- Ran a Python urlopen to PyPI inside a container on the default network: it failed with "The handshake operation timed out".
- Ran the same test with --network host: the same failure, so Docker's bridge network is not the cause.
- Stopped trying workarounds and checked that nothing was left running: no containers, and port 8080 returned 000.
- Kept flask-practice/ untracked and did not commit it, because the code never ran.

What I learned:
- A working curl on the host does not prove a container can reach the same site.
- A build that fails on pip points at the network, not at the Flask code.
- Running the same request on the default and host networks separates a Docker network problem from a wider one.
- A pip timeout shows as repeated retries and then "No matching distribution", which looks like a missing package but is a connection failure.

Problems and limits (honest):
- The cause is unexplained: curl works on the host, but Python's secure handshake times out in containers.
- I did not write predictions before the build. I did not try another base image, a mirror, a proxy, an MTU change or building outside the Codespace.
- The Flask code, the hits table and the 500 on a database failure never ran, so none of it is tested.
- Packages in the Dockerfile are unpinned.
- flask-practice/ is not in the repo, so this module is log-only.

## Module 76: PodDisruptionBudget and node drain on a 3-node kind cluster

Date: 2026-12-10

What I did:
- Made a kind cluster named pdb-lab with one control plane and two workers, and a 3-replica nginx Deployment with a readiness probe (pdb-practice/web.yaml, 22 lines). The pods landed 2 on one worker and 1 on the other.
- Loaded the nginx image into the nodes with kind load docker-image, so the nodes did not have to pull it.
- Test 1, no budget: drained the worker with 2 pods using kubectl drain --ignore-daemonsets --delete-emptydir-data. Both pods were replaced on the other worker and the third pod was untouched. I did not capture the ready count during this drain, so I did not see whether availability dipped.
- Test 2, minAvailable 2 (pdb-practice/pdb.yaml, 9 lines): drained the worker holding all 3 pods. The drain evicted one pod, got "Cannot evict pod as it would violate the pod's disruption budget" for the others, and retried every 5 seconds.
- A ready count printed every second during Test 2 never went below 2, and the drain finished in about 12 seconds.
- Test 3, minAvailable 3 (applied with kubectl patch, not saved in the file): ALLOWED DISRUPTIONS showed 0. I ran the drain with --timeout=20s. I did not paste its output, but afterwards all 3 pods were unmoved and the node was still SchedulingDisabled.
- The Codespace disk was 93% full before the lab, so I first cleared Docker build cache (812 MB), pip cache (224 MB) and 5 unused images (about 2.9 GB).
- Deleted the pdb-lab cluster, switched kubectl back to kind-config, and checked the disk: 7.8 GB free.

What I learned:
- A drain cordons the node first and then evicts pods one by one through the eviction API, which is the step a PodDisruptionBudget can refuse.
- ALLOWED DISRUPTIONS is the number to read: ready pods minus minAvailable.
- With a budget the drain retries until a replacement is Ready, so it is slower but the app keeps its minimum.
- A failed drain does not undo the cordon: the node stayed SchedulingDisabled until the cluster was deleted.

Problems and limits (honest):
- I did not write down predictions before the tests.
- I did not capture the ready count in Test 1 and did not paste the drain output in Test 3, so those two results rest on the final pod and node state only.
- A budget only covers voluntary disruptions such as drains. I did not test a node crash, maxUnavailable, a percentage budget, or a real node upgrade on AKS.
- One app with one readiness probe on a local kind cluster, no AKS.
- The saved pdb.yaml says minAvailable 2. The value 3 was applied with kubectl patch and is not in the file.
- I did not see kind get clusters after deleting pdb-lab; the single node in kubectl get nodes and the freed disk space show it is gone.

## Module 77: Node selectors and pod anti-affinity on a 3-node kind cluster

Date: 2026-12-10

What I did:
- Made a kind cluster named spread-lab with the same 3-node config as Module 76 (one control plane, two workers), loaded the nginx image into the nodes, and labeled the workers disktype=ssd and disktype=hdd.
- Test 1: a pod with nodeSelector disktype ssd ran on the worker labeled ssd (affinity-practice/selector.yaml, 21 lines, which also holds Test 2's pod).
- Test 2: a pod with nodeSelector disktype nvme stayed Pending. The event said "0/3 nodes are available: 1 node(s) had untolerated taint(s), 2 node(s) didn't match Pod's node affinity/selector".
- Relabeled the second worker to disktype=nvme with --overwrite. The same pod (same name, 6 minutes old) was scheduled on that worker within 8 seconds, with no recreate.
- Test 3: a 3-replica Deployment with a required podAntiAffinity on the hostname (anti.yaml, 24 lines). Two pods ran, one on each worker, and the third stayed Pending for about 3 minutes. The event said "1 node(s) had untolerated taint(s), 2 node(s) didn't match pod anti-affinity rules".
- Test 3b: the same idea with a preferred rule (anti-soft.yaml, 26 lines). All 3 pods ran, 2 on one worker and 1 on the other.
- Deleted the spread-lab cluster, switched kubectl back to kind-config, and checked: only the config cluster is left and the disk has 7.8 GB free.

What I learned:
- A nodeSelector only allows nodes with a matching label, and the scheduler retries Pending pods by itself when a label changes.
- A required anti-affinity rule on the hostname allows one pod per eligible node, so extra replicas stay Pending. A preferred rule only tilts the choice and still places every pod.
- The FailedScheduling event gives a reason for each group of nodes, so it shows the tainted control plane ruled out separately from the workers.
- A 3-node kind cluster has only 2 usable nodes for these pods, because the control plane is tainted.

Problems and limits (honest):
- I did not write down predictions before the tests.
- I did not see the output of kind load docker-image; the pods started without an image pull error, so it probably worked.
- I did not try nodeAffinity itself (matchExpressions, required or preferred), topologySpreadConstraints, zones, or tolerations combined with a selector.
- Each test ran once. I did not vary the weight of the preferred rule, so the 2 and 1 split is one result, not a rule.
- Single local cluster, no AKS, and no node failure or new node that would let the Pending pod run.

## Module 78: Terraform count versus for_each and variable validation

Date: 2026-12-10

What I did:
- Installed Terraform v1.17.3 by downloading the zip from releases.hashicorp.com and installing the binary to /usr/local/bin with sudo -n. I did not see the output of the checksum check, and I did not verify the GPG signature.
- Wrote tf-foreach-practice/main.tf (28 lines) with a names list, an env variable with a validation rule, the same three resources built with count and with for_each, and an output. It uses only the built-in terraform_data resource, with triggers_replace so a changed value forces a replacement. fmt -check exited 0, and init and validate succeeded.
- Applied it. The state held six entries: by_count[0], [1] and [2], and by_key for app, cache and db.
- Planned with db removed from the middle of the list. The count copies planned to replace by_count[1] (db to cache) and destroy by_count[2]. The for_each copies planned to destroy only by_key["db"]. The summary was 1 to add, 0 to change, 3 to destroy.
- Planned with env=staging. Terraform refreshed the state and then failed with Invalid value for variable and my message, env must be dev, test or prod. The state still had six entries.
- Found that terraform.tfstate was not ignored in the new folder: git check-ignore printed nothing and git status listed it. Added tf-foreach-practice/.gitignore (3 lines) and checked that the state file is now ignored.
- Destroyed the six entries (state list showed 0) and deleted the scratch download folder. Terraform stays installed.

What I learned:
- count identifies resources by position, so removing a middle item shifts the rest and replaces a resource that did not need to change. for_each identifies them by key, so only the removed key is destroyed.
- A validation block stops the plan with the message I wrote and does not change the state.
- The plan gives the reason for each destroy, for example that index 2 is out of range for count or that a key is not in the for_each map.
- Piping a plan through grep only showed some lines until I added -no-color, so a script that reads plan output should turn colour off.
- A new Terraform folder needs a git check-ignore check before git add, because a state file can be untracked without being ignored.

Problems and limits (honest):
- I did not write down predictions before the tests.
- I did not see the checksum output or the Apply complete line (my tail cut it off). The six state entries show that the apply worked.
- I did not try lifecycle rules such as prevent_destroy and create_before_destroy, workspaces, a remote backend with locking, a map of objects in for_each, or terraform import into a for_each key.
- Only the built-in terraform_data resource was used, so there were no real Azure resources or providers.
- Terraform is installed outside the repo, so a Codespace rebuild removes it.

## Module 79: Terraform lifecycle rules prevent_destroy and ignore_changes

Date: 2026-12-10

What I did:
- Wrote tf-lifecycle-practice/main.tf (24 lines) with three terraform_data resources that share one input variable: guarded (prevent_destroy true), ignored (ignore_changes on input) and plain. I added a .gitignore (3 lines) first and checked that the state file is ignored. fmt -check exited 0 and init succeeded.
- Applied it: 3 added, and the state held three entries.
- Planned with msg=v2. The guarded and plain resources were updated in place and the ignored one did not appear. The summary was 0 to add, 2 to change, 0 to destroy.
- Ran destroy. It failed with "Instance cannot be destroyed", naming terraform_data.guarded and lifecycle.prevent_destroy. All 3 resources were still in state afterwards, so the unprotected ones were not destroyed either.
- Applied with msg=v2: 2 changed. The state showed input v2 for guarded and plain but v1 for ignored.
- Cleaned up with terraform state rm on the guarded entry, and then destroy removed the other 2 (state list showed 0). The saved main.tf still has prevent_destroy = true.

What I learned:
- prevent_destroy blocks a destroy but not an in-place update, and a destroy that includes a guarded resource fails as a whole before anything is destroyed.
- ignore_changes makes Terraform skip an attribute, so the state kept v1 while the config said v2. That difference stays hidden.
- To remove a guarded resource I can set prevent_destroy to false and apply, or make Terraform forget it with state rm. I only used state rm.
- With a real resource, state rm would leave the real object running without Terraform managing it. Here it was only a local entry.

Problems and limits (honest):
- I did not write down predictions before the tests.
- I did not try create_before_destroy, replace_triggered_by, precondition and postcondition blocks, or ignore_changes = all.
- I did not try setting prevent_destroy to false and applying, which is the normal way to remove a guarded resource.
- Only the built-in terraform_data resource was used, so there was no real resource, provider or remote backend.
- The saved main.tf keeps prevent_destroy = true, so anyone who applies it and then runs destroy will hit the same error.

## Module 80: Terraform workspaces with separate state for dev and prod

Date: 2026-12-10

What I did:
- Wrote tf-workspace-practice/main.tf (12 lines): a count of terraform_data resources that is 3 when terraform.workspace is prod and 1 otherwise. I added a .gitignore (4 lines) with an extra terraform.tfstate.d/ line. fmt -check exited 0, init succeeded and the folder started in the default workspace.
- Created workspaces dev and prod. Listing state in a new, empty workspace said "No state file was found!". After applying, dev held terraform_data.app[0] and prod held 3 entries.
- Found one terraform.tfstate per workspace, under terraform.tfstate.d/dev/ and terraform.tfstate.d/prod/. The dev one is ignored by line 4 of the .gitignore. After switching back to dev it still held 1 resource, so the prod apply did not touch it.
- Tried workspace delete dev while it held a resource. It failed with "Workspace is not empty", named terraform_data.app[0] and offered -force. The dev workspace stayed in the list and I did not use -force.
- Cleaned up by destroying the resources in each workspace and deleting dev and prod from default. workspace list then showed only default and state list showed 0.

What I learned:
- A workspace gives the same configuration its own state, and terraform.workspace lets the configuration change per workspace (3 copies in prod, 1 in dev).
- A new workspace starts empty and does not see the state of the other workspaces.
- Deleting a workspace that still tracks resources is refused, because Terraform would lose track of them. The -force option makes it forget them, which with real resources would leave them running unmanaged.
- Workspace state files live in terraform.tfstate.d, so that folder needs its own ignore rule in the .gitignore.

Problems and limits (honest):
- I did not write down predictions before the tests.
- I did not see the dev apply output, the two destroy outputs or the two workspace delete outputs. The end state shows the result: workspace list showed only default and state list showed 0.
- The default workspace was left with a 181-byte terraform.tfstate that has no resources, and the terraform.tfstate.d folder stayed behind empty. I did not find out why the file was written.
- I did not try a remote backend, state locking, a tfvars file for each workspace, or separate folders for each environment as an alternative to workspaces.
- Only the built-in terraform_data resource and local state were used.

## Module 81: Terraform state locking with the local backend

Date: 2026-12-10

What I did:
- Wrote tf-lock-practice/main.tf (11 lines): a local backend with the state path state/lab.tfstate and one terraform_data resource with a local-exec provisioner that sleeps 30 seconds. I added a .gitignore (4 lines) that covers the state folder. fmt -check exited 0, init and validate succeeded, and the state path was ignored.
- Started an apply in the background and ran a normal plan while it was running. The plan failed with "Error acquiring the state lock" and "resource temporarily unavailable". The lock info showed an ID, the path, the operation OperationTypeApply and the user and host that held it.
- Ran plan -lock=false during the same apply. It succeeded and said "Plan: 1 to add" even though the resource was being created, so it planned against a state that did not yet show it.
- The apply finished with 1 added. The state was in state/lab.tfstate, with no terraform.tfstate in the folder and no leftover lock file. A file .terraform/terraform.tfstate also exists, which I did not open.
- Destroyed the resource (state list showed 0) and deleted the scratch log. The destroy also created a lab.tfstate.backup file.

What I learned:
- The local backend locks the state while a command that writes state is running, and a second command fails with the lock details.
- -lock=false skips that check. The plan I got during the apply was based on a state that did not yet include the resource being created, so it is unsafe to use while another run is active.
- The lock info says who holds the lock and for which operation, which helps decide whether to wait or to investigate.
- A backend block decides where state is stored, here state/lab.tfstate instead of terraform.tfstate in the folder.

Problems and limits (honest):
- I did not write down predictions before the tests.
- I did not try terraform force-unlock, a lock left behind by a killed process, init -migrate-state, or a remote backend. There is no Azure access, so the Azure storage backend was not tested.
- I ran the lock test once and did not time how long the second command took to fail.
- Only the built-in terraform_data resource with a local-exec sleep was used, so there were no real resources.
- I did not open .terraform/terraform.tfstate. I believe it holds the backend settings, but I did not check.

## Module 82: Pod-level resources for two containers in one pod

Date: 2026-12-11

What I did:
- Read about Kubernetes 1.38 (scheduled for December 16) and picked pod-level resources to try. On the v1.37.0 kind cluster, kubectl explain pod.spec.resources showed a resources field described as the total CPU and memory required by all containers in the pod.
- The cluster container had stopped (connection refused). I restarted it with docker start and refreshed the kubeconfig with kind export kubeconfig. The node showed Ready and the kube-system pods were Running, with higher restart counts from the restart.
- Applied plres-practice/shared.yaml (19 lines) in namespace plres-lab: a pod with requests 200m and 128Mi and limits 400m and 256Mi on spec.resources, and two busybox containers with no resources of their own. It was accepted and both containers ran (2/2) after about 25 seconds.
- The QoS class was Burstable. The node's pod table showed one row for the pod with 200m and 400m CPU and 128Mi and 256Mi memory, so the pod-level numbers were counted once.
- Applied plres-practice/bad.yaml (15 lines), where a container limit of 500m is above the pod limit of 400m. It was rejected with "must be less than or equal to pod limits of 400m" and a second error about spec.resources.requests.
- Deleted the namespace. The cluster container stopped again during the cleanup, so the first check failed. Once it answered, the namespace showed NotFound and the node listed no pods from it.

What I learned:
- spec.resources sets one request and limit budget for the whole pod, and the scheduler counted it once, not once per container.
- The pod was Burstable even though neither container had resources of its own, so the QoS class came from the pod-level values.
- A container limit above the pod-level limit is rejected when the pod is created.
- A kind cluster container stops when the Codespace stops or idles. docker start and kind export kubeconfig brought the same cluster back, with its 28-day-old node.

Problems and limits (honest):
- I did not write down predictions before the tests.
- I did not test two containers competing for the shared CPU budget, a memory limit kill, per-container requests together with pod-level ones, or resizing a running pod.
- I only used server v1.37.0 and did not check whether the feature is on by default there or still beta. Kubernetes 1.38 was not released yet, so I did not test it.
- I did not see the docker start output either time. After the second start, the first kubectl command printed a TLS handshake timeout and the next ones worked.
- No AKS cluster was used, so none of the AKS announcements I read about were tested.

## Module 83: Reading TCP traffic with tcpdump

Date: 2026-12-11

What I did:
- Installed tcpdump 4.99.4 in the Codespace and captured traffic on the loopback interface only, using a Python test web server on port 8081 and fake values.
- Captured a connection to a closed port, then to an open port, then a request with a made-up header.
- Ran each capture and its curl in the same paste, because a short timeout ends tcpdump before a later paste.

What I learned:
- A closed port answers a SYN with an instant reset: [S] then [R.] 14 microseconds apart, and curl exited with code 7.
- An open port shows the handshake ([S], [S.], [.]), then [P.] packets for the request (77 bytes) and the response (185 bytes of headers, 10 bytes of body), then [F.] from both sides. My capture had 12 packets.
- The server sent the first [F.], after it had sent the whole response.
- tcpdump -A showed the GET line, the Host header and my fake X-Fake-Token header in plain text. A real token must never go over plain HTTP.

Problems and limits (honest):
- I did not write down predictions before the captures.
- Loopback only: I did not capture real network traffic, HTTPS or traffic between machines, so I saw no packet loss or retransmits.
- My first capture attempts showed 0 packets because the timeout ended before the curl ran. I fixed it by putting the capture and the curl in one paste.
- I did not save any capture files in the repo, and I did not inspect the raw packet bytes beyond the readable text.

## Module 84: PriorityClass and preemption

Date: 2026-12-11

What I did:
- Created three PriorityClasses on the kind cluster (lab-low 100, lab-high 100000, lab-high-never 100000 with preemptionPolicy Never) and a namespace prio-lab.
- Filled the node with 4 low-priority pods (200m CPU each, node requests 1850m of 2000m), then created a high-priority pod asking for 400m CPU.
- Deleted the high-priority pod, then created a pod with preemptionPolicy Never and the same priority number.
- Removed the namespace and the three PriorityClasses at the end and saved the manifests in prio-practice/.

What I learned:
- A higher-priority pod that does not fit makes the scheduler evict lower-priority pods on the node. Two of my four low-priority pods got Preempted events, and the Deployment's replacements stayed Pending.
- Preemption is not instant. The victims stay Terminating for their grace period (sleep as PID 1 ignores SIGTERM, so about 30 seconds), and the high-priority pod stayed Pending until they were gone. Node CPU requests still counted them.
- With preemptionPolicy Never the pod has the same priority number but evicts nothing. It stayed Pending and the event said "preemption: not eligible due to preemptionPolicy=Never".
- When the high-priority pod was deleted, the two Pending low pods were scheduled again and all four were Running.

Problems and limits (honest):
- I did not write down predictions before the tests.
- My timing prediction was wrong: I expected the high-priority pod to be Running after 15 seconds, but it waited for the evicted pods to finish terminating.
- Single-node kind cluster only. I did not test several nodes, PodDisruptionBudgets together with preemption, or system-cluster-critical pods.
- I ran the last test as a doubled paste with Ctrl-C presses, so that output was messy, but the final state was clear.

## Module 85: Terraform create_before_destroy

Date: 2026-12-11

What I did:
- Wrote a Terraform folder with three terraform_data resources: one with the default replacement, one with create_before_destroy, and one with create_before_destroy whose create step fails if a fixed file name already exists.
- Applied release v1, changed it to v2 and watched the fixed-name resource fail, leaving a tainted object and deposed objects in the state.
- Removed the file that caused the clash and applied again, then changed to v3 and read the order of Creating and Destroying in the apply output.
- Destroyed everything at the end. The state, order.log and slot.txt are ignored by git.

What I learned:
- With the default, Terraform destroys the old object first and then creates the new one (plain: Destroying, then Creating). With create_before_destroy it creates the new one first and then destroys the old one, which is listed as a deposed object (cbd and named).
- If the new object cannot be created, for example because a fixed name is already taken, the replacement fails: the old object is kept as deposed and the new one is tainted. I ran it four times and ended with 1 tainted and 4 deposed objects until I removed the clash.
- So resources with create_before_destroy need names that differ per version, otherwise the new object collides with the old one.
- In my runs the destroy-time local-exec commands wrote to order.log for the default resource but not for objects destroyed after a create_before_destroy replacement (cbd and named). I did not find out why.

Problems and limits (honest):
- I did not write down predictions before the tests.
- My prediction that the destroy step would delete slot.txt was wrong, because that step did not run for the old objects.
- The apply that removed the leftovers said 2 destroyed while the plan said 5, and I could not explain the difference.
- I ran the v2 test several times by accident, so the output I saw was from the third or fourth run, not the first.
- terraform_data with local-exec only, no real cloud resource. I did not try force-unlock or a remote backend.
