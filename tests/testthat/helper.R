skip_if_no_aws_credentials <- function() {
  have_aws_credentials <- check_for_aws_env_vars()
  if (!have_aws_credentials) skip("aws credentials not available for testing")
}

# Stand in for the deleted public fixtures at the HTTP boundary. Check both
# requests so an accidental switch to signed URLs fails even on a cache miss.
local_public_files <- function(.env = parent.frame()) {
  urls <- paste0("https://geomarker.s3.amazonaws.com/", c(
    "testing_downloads/mtcars.rds", "testing_downloads/mtcars_again.rds", "mtcars.rds"
  ))
  local_mocked_bindings(
    HEAD = function(url) {
      expect_true(url %in% urls)
      structure(list(status_code = 200L, headers = list(`Content-Length` = "1225")),
                class = "response")
    },
    GET = function(url, config, ...) {
      expect_true(url %in% urls)
      saveRDS(mtcars, config$output$path)
    },
    .env = .env
  )
}
