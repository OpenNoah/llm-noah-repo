# Instructions for agents

This session keeps the repositories and assets of the Noah projects.

- **Keep the documents current.** Whatever changes a clone, an asset, a decision or an open point changes the
  documents in the same commit. Remove what is no longer true. Before relying on a page, check it with
  `scripts/pull-repos.sh`, `scripts/repo-status.sh` and `scripts/check-assets.sh`.
- Numbers that change daily (commits ahead, changed files) belong in the scripts' output. Where a page
  needs one, give its date.
- The other workspaces belong to their own sessions: read them, ask the session for changes.
- Each project builds from the head of a branch in its own local clone. Its scripts do not pin commit IDs and keep
  no patch files of what is on a branch. Once in a while, when `scripts/pull-repos.sh` shows commits
  that are not merged, ask their sessions to merge them and to test the result, then pull it.
- Vendor files, the clones and the address of the NAS stay out of git (`assets/`, `repos/`, `local.env`).
- Windows builds are not handled on this machine: do not ask the sessions to test them.
- Models that do not run Linux are out of scope, and so is NP2300 (ARM) for now: see [catalogue/nas.md](catalogue/nas.md).
- Extract root file systems with sudo (the user allows it for this), so that device nodes, owners and
  permissions are kept, and archive them with numeric owners.
