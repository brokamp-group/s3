test_that("s3_get_files downloads only cache misses in a custom directory", {
  local_public_files()
  cache <- withr::local_tempdir()
  folder <- file.path(cache, "geomarker", "testing_downloads")
  dir.create(folder, recursive = TRUE)
  saveRDS(iris, file.path(folder, "mtcars.rds"))

  result <- s3_get_files(c(
    "s3://geomarker/testing_downloads/mtcars.rds",
    "s3://geomarker/testing_downloads/mtcars_again.rds"
  ), data_dir = cache, public = TRUE, confirm = FALSE)
  expect_identical(lapply(result$file_path, readRDS), list(iris, mtcars))
})

test_that("s3_get_files downloads private files", {
  skip_if_offline(host = "r-project.org")
  skip_if_no_aws_credentials()
  withr::local_envvar(R_USER_DATA_DIR = withr::local_tempdir())
  dl_results <- s3_get_files(s3_uri = c(
    "s3://geomarker/testing_downloads/mtcars_private.rds",
    "s3://geomarker/testing_downloads/mtcars_private.rds"
  ), confirm = FALSE)
  expect_identical(lapply(dl_results$file_path, readRDS), list(mtcars, mtcars))
  unlink(dl_results$file_path)
})

test_that("s3_get_files downloads public files without aws credentials", {
  local_public_files()
  withr::local_envvar(R_USER_DATA_DIR = withr::local_tempdir())
  withr::with_envvar(new = c(
    "AWS_ACCESS_KEY_ID" = NA,
    "AWS_SECRET_ACCESS_KEY" = NA
  ), {
  dl_results <- s3_get_files(s3_uri = c(
    "s3://geomarker/testing_downloads/mtcars.rds",
    "s3://geomarker/testing_downloads/mtcars_again.rds"
  ), confirm = FALSE)
  expect_identical(lapply(dl_results$file_path, readRDS), list(mtcars, mtcars))
  unlink(dl_results$file_path)
  })
})

test_that("s3_get_files downloads public files overriding credentials", {
  local_public_files()
  withr::local_envvar(R_USER_DATA_DIR = withr::local_tempdir())
  withr::with_envvar(new = c(
    "AWS_ACCESS_KEY_ID" = "thisisfake",
    "AWS_SECRET_ACCESS_KEY" = "thisisfaketoo"
  ), {
  dl_results <- s3_get_files(s3_uri = c(
    "s3://geomarker/testing_downloads/mtcars.rds",
    "s3://geomarker/testing_downloads/mtcars_again.rds"
  ), confirm = FALSE, public = TRUE)
  expect_identical(lapply(dl_results$file_path, readRDS), list(mtcars, mtcars))
  unlink(dl_results$file_path)
  })
})

test_that("s3_get_files checks the requested cache without contacting S3", {
  withr::local_envvar(R_USER_DATA_DIR = withr::local_tempdir())
  cache <- withr::local_tempdir()
  dir.create(file.path(cache, "example-bucket"))
  keys <- c("cars.rds", "flowers.rds")
  paths <- file.path(cache, "example-bucket", keys)
  saveRDS(mtcars, paths[1])
  saveRDS(iris, paths[2])
  local_mocked_bindings(HEAD = function(...) stop("Unexpected HEAD"),
                        GET = function(...) stop("Unexpected GET"))

  uris <- paste0("s3://example-bucket/", keys)
  expect_message(
    result <- s3_get_files(uris, data_dir = cache, confirm = FALSE),
    "all files already exist"
  )
  expect_identical(result$uri, uris)
  expect_identical(lapply(result$file_path, readRDS), list(mtcars, iris))
})
