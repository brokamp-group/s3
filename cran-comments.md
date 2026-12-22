This update to s3 1.1.1 addresses the CRAN Additional issues report for
s3 1.1.0 and the DESCRIPTION NOTE about R 4.1 syntax.

The public example object was removed. The examples for s3_get() and
s3_get_files() now run as ordinary examples using temporary local caches.
They require neither network access nor AWS credentials and leave the
user's data directory settings unchanged. The multi-file cache lookup now
respects data_dir. Tests cover cache hits, partial downloads, and HTTP
403 and 404 errors. The package now declares R (>= 4.1.0).

R CMD check --as-cran --run-donttest on macOS arm64 with R 4.6.2 passed
with 0 errors, 0 warnings and 0 notes, including both examples and the
PDF and HTML manuals. Private downloads requiring AWS credentials were
not exercised.

The CRAN source package index listed no reverse dependencies on 2026-12-22.
