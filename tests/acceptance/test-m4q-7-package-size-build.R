# K-M4q-7 (docs/05-ausbau-stufe1-2.md, §M4q Nr. 7): the source package built as
# in Nr. 7.1 (acc_m4q_build(): versioned files into a temporary directory
# outside the repository, R CMD build with vignettes, R CMD INSTALL of the
# tarball into a temporary library) holds none of the eight full-run files of
# Nr. 7.2 (BL-114) and is not larger than ANK-96 (source tarball); the sum of the
# file sizes of the package installed from it is not larger than ANK-96 (data
# and documentation). The operator's measurement of Nr. 7.3 is no anchor; the
# test measures. The file name ends in -build: MUT_TEST_EXCLUDE leaves it out of
# the mutation run (Nr. 7.4).

test_that("K-M4q-7: the source package built as in Nr. 7.1 holds none of the eight full-run files", {
  b <- acc_m4q_build()
  if (!acc_m4q_build_ok(b)) return(invisible())
  files <- acc_m4q_full_run_files()
  expect_length(files, 8L)
  inside <- intersect(acc_m4q_tarball_path(files), b$listing)
  expect_identical(inside, character(), label = "full-run files in the source tarball")
  expect_true(any(grepl(sprintf("^%s/inst/doc/.+\\.html$", acc_pkg), b$listing)),
              label = "the tarball holds built vignettes (R CMD build with vignettes)")
})

test_that("K-M4q-7: the source tarball is not larger than ANK-96", {
  b <- acc_m4q_build()
  if (!acc_m4q_build_ok(b)) return(invisible())
  limit <- as.numeric(acc_anchor("ANK-96")$value$tarball_max_bytes)
  size <- file.size(b$tarball)
  expect_lte(size, limit, label = sprintf("size of %s in bytes", basename(b$tarball)))
})

test_that("K-M4q-7: the sum of the file sizes of the installed package is not larger than ANK-96", {
  b <- acc_m4q_build()
  if (!acc_m4q_build_ok(b)) return(invisible())
  dir <- file.path(b$lib, acc_pkg)
  expect_true(dir.exists(dir), label = sprintf("installed package directory %s", dir))
  files <- list.files(dir, recursive = TRUE, all.files = TRUE, full.names = TRUE, no.. = TRUE)
  files <- files[!dir.exists(files)]
  limit <- as.numeric(acc_anchor("ANK-96")$value$installed_max_bytes)
  total <- sum(file.size(files))
  expect_gt(length(files), 0L)
  expect_lte(total, limit, label = sprintf("sum of the sizes of the %d installed files in bytes", length(files)))
})
