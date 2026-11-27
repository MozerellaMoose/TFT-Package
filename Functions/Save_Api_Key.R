Save_Api_Key <- function(key = NULL, persist = FALSE) {
  if (is.null(key)) {
    prompt <- paste0(
      "Riot API key\n",
      "Get one at https://developer.riotgames.com/"
    )
    key <- askpass::askpass(prompt)
  }
  
  # Checks to see if the key is empty. If it is not a correct key,
  # directs the user to the website.
  if (is.null(key) || length(key) != 1 || is.na(key) || !nzchar(trimws(key))) {
    stop("No API key entered.", call. = FALSE)
  }
  key <- trimws(gsub("^[\"']+|[\"']+$", "", trimws(key)))
  
  if (!grepl("^RGAPI-", key)) {
    stop("That doesn't look like a Riot API key. It should start with RGAPI-.\n",
         "Get one at https://developer.riotgames.com/", call. = FALSE)
  }
  
  Sys.setenv(RIOT_API_KEY = key)
  
  # Asks for permission to write in the home folder
  if (persist) {
    path <- path.expand("~/.Renviron")
    ok <- interactive() && isTRUE(utils::askYesNo(
      paste0("Save your key to ", path, " so it loads every time R starts?")
    ))
    if (ok) {
      .write_renviron_key(key, path)
      message("Key saved to ", path, " and set for this session.\n",
              "Development keys expire every 24 hours, so run ",
              "Save_Api_Key(persist = TRUE) again tomorrow.")
    } else {
      message("Key not saved to disk. It's set for this session only.")
    }
  } else {
    message("Key set for this session only.")
  }
  
  invisible(TRUE)
}

# Replaces any existing RIOT_API_KEY line (with or without spaces around =)
.write_renviron_key <- function(key, path) {
  lines <- if (file.exists(path)) readLines(path, warn = FALSE) else character()
  lines <- lines[!grepl("^\\s*RIOT_API_KEY\\s*=", lines)]
  writeLines(c(lines, paste0("RIOT_API_KEY=", key)), path)
}