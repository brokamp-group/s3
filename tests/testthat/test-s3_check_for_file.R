test_that("s3_check_for_file_local returns FALSE if file does not exist locally", {
  withr::local_envvar(R_USER_DATA_DIR = withr::local_tempdir())
  expect_false(
    s3_check_for_file_local("s3://geomarker/testing_downloads/mtcars.rds")
  )
})

test_that("s3_check_for_file_local returns TRUE if file exists locally", {
  local_public_files()
  withr::local_envvar(AWS_ACCESS_KEY_ID = NA, AWS_SECRET_ACCESS_KEY = NA)
  withr::local_envvar(R_USER_DATA_DIR = withr::local_tempdir())
  the_file <- s3_get("s3://geomarker/testing_downloads/mtcars.rds")
  expect_true(
    s3_check_for_file_local("s3://geomarker/testing_downloads/mtcars.rds")
  )
  unlink(the_file)
})

test_that("s3_get reports forbidden and missing objects on a cache miss", {
  cache <- withr::local_tempdir()
  local_mocked_bindings(
    HEAD = function(url) structure(list(status_code = status), class = "response"),
    GET = function(...) stop("Unexpected GET")
  )
  for (status in c(403L, 404L)) {
    expect_error(
      s3_get("s3://example-bucket/missing.rds", data_dir = cache, public = TRUE),
      "file not found"
    )
  }
  expect_length(list.files(cache), 0)
})

test_that("s3_check_for_file_s3 returns TRUE for private file with aws credentials", {
  skip_if_offline(host = "r-project.org")
  skip_if_no_aws_credentials()
  withr::local_envvar(R_USER_DATA_DIR = withr::local_tempdir())
  expect_true(
    s3_check_for_file_s3("s3://geomarker/testing_downloads/mtcars_private.rds")
  )
})

test_that("s3_check_for_file_s3 returns error for private file without aws credentials", {
  skip_if_offline(host = "r-project.org")
  withr::with_envvar(new = c(
    "AWS_ACCESS_KEY_ID" = NA,
    "AWS_SECRET_ACCESS_KEY" = NA
  ), {
    expect_error(
      s3_check_for_file_s3("s3://geomarker/testing_downloads/mtcars_private.rds")
    )}
  )
})

test_that("s3_check_for_file_s3 propagates a rejected signed request", {
  withr::local_envvar(AWS_ACCESS_KEY_ID = "fake", AWS_SECRET_ACCESS_KEY = "fake")
  local_mocked_bindings(
    s3_get_signed_url = function(s3_uri, region, verb) {
      expect_identical(verb, "HEAD")
      "https://example.org/signed"
    },
    HEAD = function(url) {
      expect_identical(url, "https://example.org/signed")
      structure(list(status_code = 403L), class = "response")
    }
  )
  expect_error(s3_check_for_file_s3("s3://example-bucket/cars.rds"), "file not found")
})

test_that("s3_check_for_file_s3 returns TRUE if public file is available without aws credentials", {
  local_public_files()
  withr::with_envvar(new = c(
    "AWS_ACCESS_KEY_ID" = NA,
    "AWS_SECRET_ACCESS_KEY" = NA
  ), {
    expect_true(
      s3_check_for_file_s3("s3://geomarker/testing_downloads/mtcars.rds")
    )}
  )
})
