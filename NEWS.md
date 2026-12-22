# s3 1.1.1

- Run the download examples offline using temporary caches.
- Use the requested `data_dir` when checking for cached files and reporting
  the download location in `s3_get_files()`.
- Declare R 4.1.0 as the minimum version for the native pipe.

# s3 1.1.0

- Initial CRAN release.
- Allow an alternative download directory with the `data_dir` argument.
- Require aws.signature and digest only when downloading private S3 files.
