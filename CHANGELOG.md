# CyberDeck preview

The application currently uses the upstream package version 1.3.2. Identify the build by its Git revision when reporting a problem.

- Dedicated application entry point, profile, icon, wordmark and dark theme.
- Independent panes with compact breadcrumbs, usable column widths and normal drive navigation.
- Folder arguments, relative paths and Explorer-style selection syntax.
- Calendar grouping avoids redundant time-zone conversions inside a month. Dates near month boundaries still use local time.

## Archive integrity

- Preserve existing downloads and selected files ending in .part during compression, conversion and editing.
- Refuse new archive destinations that become occupied during a write. Publish the first split volume last and reject an unrelated trailing volume.
- Check the original file identity, size and modification time before replacing an edited archive.

## Transfer integrity

- Verify named source streams before committing native copy-based moves. Preserve the original file when a stream is missing, differs or cannot be checked.

- Protect both files during the final comparison of a native copy-based move. Delete through the verified source handle so a new file at the old path survives. Retain the source if either file has an active writer during verification.

- Recheck unfinished destination conflicts when resuming a journal. Never infer approval to overwrite a newly arrived file from its name.
- Compare contents before source removal on native copy-based moves, including previously recorded copies. Same-size, same-time differences now leave the source in place.
- Exercise cancellation, Skip, Keep Both, Copy As, missing prompts and malformed answer lists with isolated test data.

## Validation

Development checks include synthetic file copies between drives, duplicate-name prompts, date boundaries, navigation history and comparing grouping results on 100,000 generated entries. Repeat the relevant tests on your own build. Run tools/rust_manager_tests.ps1 with the optimized rf-app library test executable and an empty scratch directory for broader file-manager coverage. The script redirects temporary and configuration paths. It provides no OS sandbox.

Remaining release work includes full workflow coverage, a disposable Windows installer lifecycle test, system integration review, dependency notices and signing. Use the portable preview with disposable data.
