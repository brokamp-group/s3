test_that("s3_get downloads a public file without aws credentials", {
  local_public_files()
  withr::local_envvar(R_USER_DATA_DIR = withr::local_tempdir())
  withr::with_envvar(new = c(
    "AWS_ACCESS_KEY_ID" = NA,
    "AWS_SECRET_ACCESS_KEY" = NA
  ), {
    the_file <- s3_get("s3://geomarker/testing_downloads/mtcars.rds")
    expect_identical(readRDS(the_file), mtcars)
  })
  unlink(the_file)
})

test_that("s3_get downloads a private file", {
  skip_if_no_aws_credentials()
  skip_if_offline(host = "r-project.org")
  withr::local_envvar(R_USER_DATA_DIR = withr::local_tempdir())
  the_file <- s3_get("s3://geomarker/testing_downloads/mtcars_private.rds") 
  expect_identical(readRDS(the_file), mtcars)
  unlink(the_file)
})

test_that("s3_get downloads a private file from a different region", {
  skip_if_no_aws_credentials()
  skip_if_offline(host = "r-project.org")
  withr::local_envvar(R_USER_DATA_DIR = withr::local_tempdir())
  the_file <- s3_get("s3://geomarker-us-west-2/testing_downloads/mtcars_private.rds", region = "us-west-2") 
  expect_identical(readRDS(the_file), mtcars)
  unlink(the_file)
})

test_that("s3_get reuses a cached file without contacting S3", {
  cache <- withr::local_tempdir()
  dir.create(file.path(cache, "example-bucket"))
  path <- file.path(cache, "example-bucket", "cars.rds")
  saveRDS(mtcars, path)
  local_mocked_bindings(HEAD = function(...) stop("Unexpected HEAD"),
                        GET = function(...) stop("Unexpected GET"))

  expect_message(
    result <- s3_get("s3://example-bucket/cars.rds", data_dir = cache),
    "already exists at"
  )
  expect_identical(readRDS(result), mtcars)
})

test_that("s3_get does not download private file with no credentials", {
  skip_if_offline(host = "r-project.org")
  withr::local_envvar(R_USER_DATA_DIR = withr::local_tempdir())
  withr::with_envvar(new = c(
    "AWS_ACCESS_KEY_ID" = NA,
    "AWS_SECRET_ACCESS_KEY" = NA
  ), {
    expect_error(
      readRDS(s3_get("s3://geomarker/testing_downloads/mtcars_private.rds")),
      ""
    )
  })
})

test_that("s3_get does not download a private file with incorrect aws credentials", {
  skip_if_offline(host = "r-project.org")
  withr::local_envvar(R_USER_DATA_DIR = withr::local_tempdir())
  withr::with_envvar(new = c(
    "AWS_ACCESS_KEY_ID" = 'thisisfake',
    "AWS_SECRET_ACCESS_KEY" = 'thisisfaketoo'
  ), {
    expect_error(
      readRDS(s3_get("s3://geomarker/testing_downloads/mtcars_private.rds")),
      ""
    )
  })
})

test_that("s3_get force public download with aws creds", {
  local_public_files()
  withr::local_envvar(R_USER_DATA_DIR = withr::local_tempdir())
  withr::with_envvar(new = c(
    "AWS_ACCESS_KEY_ID" = "thisisfake",
    "AWS_SECRET_ACCESS_KEY" = "thisisfaketoo"
  ), {
    the_file <- s3_get("s3://geomarker/testing_downloads/mtcars.rds", public = TRUE) 
    expect_identical(readRDS(the_file), mtcars)
  })
  unlink(the_file)
})

test_that("s3_get downloads a file in the root of a bucket", {
  local_public_files()
  withr::local_envvar(R_USER_DATA_DIR = withr::local_tempdir())
  withr::with_envvar(new = c(
    "AWS_ACCESS_KEY_ID" = NA,
    "AWS_SECRET_ACCESS_KEY" = NA
  ), {
    the_file <- s3_get("s3://geomarker/mtcars.rds") 
    expect_identical(readRDS(the_file), mtcars)
  })
  unlink(the_file)
})
