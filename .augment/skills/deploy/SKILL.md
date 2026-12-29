---
name: deploy
description: Publish Printerators changes to the live site (GitHub Pages) and check them. Use when the user asks to push, deploy, publish or release.
---

# Deploying

Only after the user has agreed. Pushing to `main` publishes everything: all generators and the landing page.

1. Make sure what is committed was tested after the last change: `npm test` (with "skipped 0") and, if a model
   changed, `swift test`. A change to `shared/` or `landing/` needs only `npm test`.
2. Commit with a message saying what changed for visitors, and `git push`.
3. Watch the run in the background: `gh run watch <id> -R printerators/printerators.github.io --exit-status`, with
   the id from `gh run list -R printerators/printerators.github.io --limit 1`. The workflow builds every generator, runs
   the page tests and deploys; the model tests run beside it in their own job, which doesn't hold back the deploy
   but must pass too. If anything fails, `gh run view <id> --log-failed`.
4. Check the live site: `curl -sL https://printerators.github.io/<id>/` (or the changed file) and look for the change.
   Browsers cache: tell the user to reload with Cmd+Shift+R.
5. Report what is live, the run's result and what was checked.
