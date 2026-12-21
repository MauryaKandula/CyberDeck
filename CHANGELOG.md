# CyberDeck preview

The application currently uses the upstream package version 1.3.2. Identify the build by its Git revision when reporting a problem.

- Dedicated application entry point, profile, icon, wordmark and dark theme.
- Independent panes with compact breadcrumbs, usable column widths and normal drive navigation.
- Folder arguments, relative paths and Explorer-style selection syntax.
- Calendar grouping avoids redundant time-zone conversions inside a month. Dates near month boundaries still use local time.

## Validation

Development checks include synthetic file copies between drives, duplicate-name prompts, date boundaries, navigation history and comparing grouping results on 100,000 generated entries. Repeat the relevant tests on your own build. Run tools/rust_manager_tests.ps1 with the optimized rf-app library test executable and an empty scratch directory for broader file-manager coverage. The script redirects temporary and configuration paths. It provides no OS sandbox.

Remaining release work includes full workflow coverage, a disposable Windows installer lifecycle test, system integration review, dependency notices and signing. Use the portable preview with disposable data.
