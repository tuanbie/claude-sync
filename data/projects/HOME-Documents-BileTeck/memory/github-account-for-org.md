---
name: github-account-for-org
description: "gh's active account (JacobNguyen201) can't see BileTeck-Company repos; use the tuanbie account's token for git/gh on org repos"
metadata:
  node_type: memory
  type: reference
  originSessionId: 2ddd0ad9-6085-476f-bddc-094e8afb566b
  modified: 2026-12-09T17:38:30.798Z
---

`gh auth status` has two accounts: JacobNguyen201 (active) and tuanbie. Only **tuanbie** can access the private repos of the GitHub org BileTeck-Company (bileedu-*, bioder, bileteck-website…); with the active account, `git fetch` returns "repository not found".

How to apply without switching the user's global account: per command use `GH_TOKEN=$(gh auth token -u tuanbie) gh ...`, and for git `git -c credential.helper= -c "credential.helper=!f(){ echo username=tuanbie; echo password=$(gh auth token -u tuanbie); }; f" push ...`.

Also: GitHub Actions has never run in bileedu-mobile (0 runs as of 2026-12-10) even though ci.yml is active. Related: [[bileedu-repos]], [[push-only-on-request]].
