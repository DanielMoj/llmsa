# K-M4b-3: for each of the four rules of parse_lenient() the case list
# (ANK-99) holds a case that the parser reads with that rule alone and with all
# four rules, but not with the other three together; every case of the list
# gives with every rule set named there the value of the anchor. The list is
# checked for the properties of Nr. 2.7 and against the mini-reference
# acc_m4b_lenient() (setup-m4b.R, Nr. 2.2), the product on every case and rule
# set, with the rules in two orders and the aliases as a named character vector
# and as a named list (Nr. 2.1, Nr. 2.3). Also checked: the signature (Nr. 2.1),
# named errors for invalid arguments (Nr. 2.1, Nr. 2.3) and that
# parse_lenient() is no default (Nr. 2.6).

test_that("K-M4b-3: parse_lenient() has the signature (levels, field = NULL, aliases = NULL, rules = c(\"fences\", \"json\", \"case\", \"synonyms\")) (Nr. 2.1)", {
  fn <- acc_package_api("parse_lenient")$functions$parse_lenient
  expect_true(is.function(fn), label = "parse_lenient() is a function of the package")
  expected <- list(list(name = "levels", default = NULL), list(name = "field", default = "NULL"),
                   list(name = "aliases", default = "NULL"),
                   list(name = "rules", default = "c(\"fences\", \"json\", \"case\", \"synonyms\")"))
  expect_identical(if (is.function(fn)) acc_signature(fn) else list(), expected)
})

test_that("K-M4b-3: the case list has for every rule a case read with that rule alone and with all four but not with the other three, a case that needs two rules, a text no rule set reads, and in its run a refusal, an empty response and a backend error; the mini-reference of Nr. 2.2 gives every value of the list (Nr. 2.7; ankerRef: ANK-99)", {
  cases <- acc_m4b_cases()
  sets <- acc_m4b_rule_sets()
  expect_identical(sort(acc_m4b_subset_keys(sets)), sort(acc_m4b_subset_keys(acc_m4b_all_subsets())),
                   label = "rule sets of ANK-99: every subset of the four rules once")
  complete <- vapply(cases, function(cs) setequal(names(cs$expected), names(sets)), NA)
  expect_true(all(complete), label = "every case names a value for every rule set")
  all4 <- names(sets)[vapply(sets, function(s) setequal(s, acc_m4b_rules), NA)]
  for (r in acc_m4b_rules) {
    alone <- names(sets)[vapply(sets, function(s) identical(s, r), NA)]
    others <- names(sets)[vapply(sets, function(s) setequal(s, setdiff(acc_m4b_rules, r)), NA)]
    hit <- vapply(cases, function(cs) !is.na(cs$expected[[alone]]) && !is.na(cs$expected[[all4]]) && is.na(cs$expected[[others]]), NA)
    expect_true(any(hit), label = sprintf("a case read with %s alone and with all four rules, not with the other three", r))
  }
  two <- vapply(cases, function(cs) {
    read <- names(cs$expected)[!is.na(cs$expected)]
    length(read) > 0L && min(lengths(sets[read])) >= 2L
  }, NA)
  expect_true(any(two), label = "a case that needs two rules together")
  never <- vapply(cases, function(cs) !is.na(cs$text) && nzchar(cs$text) && all(is.na(cs$expected)), NA)
  expect_true(any(never), label = "a text that no rule set reads")
  codes <- unlist(lapply(acc_m4b_anchor()$run$calls, function(cl) unlist(cl$codes)))
  expect_true(all(c("refusal", "empty", "backend_error") %in% codes), label = "the run has a refusal, an empty response and a backend error")
  # second implementation without code of the package (Nr. 2.7)
  wrong <- character()
  for (cs in cases) {
    cf <- acc_m4b_config(cs$config)
    for (s in names(sets)) {
      v <- acc_m4b_lenient(cs$text, cf$levels, cf$field, cf$aliases, sets[[s]])
      if (!identical(v, cs$expected[[s]])) wrong <- c(wrong, sprintf("%s with %s: %s, anchor %s", cs$id, s, acc_m4b_show(v), acc_m4b_show(cs$expected[[s]])))
    }
  }
  acc_m4a_expect_none(wrong, "mini-reference against ANK-99")
})

test_that("K-M4b-3: every case of the list gives with every rule set the value of the anchor, with the rules in either order and the aliases as vector or list (ankerRef: ANK-99)", {
  cases <- acc_m4b_cases()
  sets <- acc_m4b_rule_sets()
  findings <- character()
  for (cfg in unique(vapply(cases, `[[`, "", "config"))) {
    cf <- acc_m4b_config(cfg)
    sub <- Filter(function(cs) identical(cs$config, cfg), cases)
    for (s in names(sets)) {
      for (variant in c("rules as listed, aliases as vector", "rules reversed, aliases as list")) {
        listed <- startsWith(variant, "rules as listed")
        rules <- if (listed) sets[[s]] else rev(sets[[s]])
        aliases <- if (listed || is.null(cf$aliases)) cf$aliases else as.list(cf$aliases)
        built <- acc_m4b_capture(parse_lenient(cf$levels, field = cf$field, aliases = aliases, rules = rules))
        if (!is.function(built$value)) {
          findings <- c(findings, sprintf("%s, %s, %s: no parser (%s)", cfg, s, variant, acc_m4b_error_text(built$value)))
          next
        }
        for (cs in sub) {
          got <- acc_m4b_capture(built$value(cs$text))
          if (acc_m4b_is_error(got$value) || !identical(got$value, cs$expected[[s]])) {
            findings <- c(findings, sprintf("%s %s with %s (%s): %s, anchor %s", cs$id, acc_m4b_show(cs$text), s, variant,
                                            if (acc_m4b_is_error(got$value)) paste("error", conditionMessage(got$value)) else acc_m4b_show(got$value),
                                            acc_m4b_show(cs$expected[[s]])))
          }
        }
      }
    }
  }
  acc_m4a_expect_none(findings, "parse_lenient() on ANK-99")
})

test_that("K-M4b-3: invalid levels, field, aliases or rules end with a named error that names the argument; valid boundary cases give a parser (Nr. 2.1, Nr. 2.3; ADR-062 Nr. 1.1; ankerRef: ANK-99)", {
  lv <- acc_m4b_config("main")$levels
  bad <- list(
    list(list(levels = character()), "levels", "levels without an entry"),
    list(list(levels = c("Benign", NA)), "levels", "levels with NA"),
    list(list(levels = c("Benign", "")), "levels", "levels with an empty entry"),
    list(list(levels = c("Benign", "Benign")), "levels", "levels with a repeated entry"),
    list(list(levels = 1:3), "levels", "levels as numbers"),
    list(list(levels = lv, field = ""), "field", "an empty field"),
    list(list(levels = lv, field = NA_character_), "field", "field NA"),
    list(list(levels = lv, field = c("a", "b")), "field", "two fields"),
    list(list(levels = lv, field = 1), "field", "field as a number"),
    list(list(levels = lv, aliases = c("Uncertain significance", "Likely pathogenic")), "aliases", "aliases without names"),
    list(list(levels = lv, aliases = stats::setNames("Uncertain significance", "")), "aliases", "an empty synonym"),
    list(list(levels = lv, aliases = c(VUS = "Unknown significance")), "aliases", "a synonym for a value outside levels"),
    list(list(levels = lv, aliases = c(Benign = "Likely benign")), "aliases", "a synonym equal to a level"),
    list(list(levels = lv, aliases = list(VUS = "Uncertain significance", VUS = "Benign")), "aliases", "a repeated synonym"),
    list(list(levels = lv, aliases = c(benign = "Benign")), "aliases", "a synonym equal to a level apart from case, with the rule case"),
    list(list(levels = lv, aliases = c(VUS = "Uncertain significance", vus = "Uncertain significance")), "aliases",
         "two synonyms equal apart from case, with the rule case"),
    list(list(levels = lv, rules = "lenient"), "rules", "an unknown rule"),
    list(list(levels = lv, rules = c("fences", "fence")), "rules", "one unknown rule among known ones"),
    list(list(levels = lv, rules = 1), "rules", "rules as a number"),
    list(list(levels = lv, rules = NA_character_), "rules", "rules NA"))
  for (b in bad) {
    res <- acc_m4b_capture(do.call(parse_lenient, b[[1]]))
    acc_m4a_expect_none(acc_m4a_error_findings(res, b[[2]], what = b[[3]], call_null = FALSE), b[[3]])
  }
  good <- list(
    list(list(levels = lv, rules = character()), "no rules"),
    list(list(levels = lv, rules = rev(acc_m4b_rules)), "the four rules reversed"),
    list(list(levels = lv, field = NULL, aliases = NULL), "field and aliases NULL"),
    list(list(levels = lv, aliases = list(VUS = "Uncertain significance")), "aliases as a named list"),
    list(list(levels = lv, aliases = c(benign = "Benign"), rules = c("fences", "json", "synonyms")),
         "a synonym equal to a level apart from case, without the rule case"),
    list(list(levels = lv, aliases = c(VUS = "Uncertain significance", vus = "Uncertain significance"), rules = "synonyms"),
         "two synonyms equal apart from case, without the rule case"),
    list(list(levels = "Benign"), "one level"))
  for (g in good) {
    res <- acc_m4b_capture(do.call(parse_lenient, g[[1]]))
    expect_true(is.function(res$value), label = sprintf("%s: a parser (%s)", g[[2]], acc_m4b_error_text(res$value)))
  }
  # without the rule case the synonym "benign" reads only in its own spelling (Nr. 2.2 d)
  p <- acc_m4b_capture(parse_lenient(lv, aliases = c(benign = "Benign"), rules = "synonyms"))
  expect_identical(if (is.function(p$value)) c(p$value("benign"), p$value("BENIGN")) else NULL, c("Benign", NA_character_),
                   label = "synonym benign without the rule case")
})

test_that("K-M4b-3: parse_lenient() is never a default: msa_run() keeps parse_identity as its parser, and no other function of the package refers to parse_lenient() (Nr. 2.6)", {
  expect_identical(acc_signature(msa_run)[[3]], list(name = "parse", default = "parse_identity"))
  ns <- asNamespace(acc_pkg)
  users <- character()
  for (nm in setdiff(ls(ns, all.names = TRUE), "parse_lenient")) {
    f <- get(nm, envir = ns)
    if (!is.function(f)) next
    used <- c(all.names(body(f)), unlist(lapply(as.list(formals(f)), function(a) if (is.language(a)) all.names(a))))
    if ("parse_lenient" %in% used) users <- c(users, nm)
  }
  expect_identical(users, character(), label = "functions that refer to parse_lenient()")
})
