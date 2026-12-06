##--------------- Username_Info Function ---------------------------------------

# Designed to get information based off a username so the user can use the
# information for later queries.
# Returns a list with:

#   username:   the player's in-game name, the part before the #
#               Example: "MozerellaMoose"

#   tagline:    the part after the #
#               Example: "NA1"

#   region:     the region you typed, lowercased and trimmed
#               Example: "america"

#   puuid:      Riot's permanent ID for the account (78 characters).
#               Every match endpoint uses this, not the username. The 
#               Username is included for convenience this is whats actually used.
#               Example: "YmWjg91S4JeFirU7yreW..."

#   region_url: the Riot server to send requests to, built from region
#               Example: "https://americas.api.riotgames.com"


Username_Info <- function(Username,
                          Tagline = "NA1",
                          Region = "america",
                          api_key = Sys.getenv("RIOT_API_KEY")) {
  # Checks to see if there is an API Key in the ENV already
  if (api_key == "") {
    stop("API Key not found.\nSet it with Sys.setenv(RIOT_API_KEY = '...') or add it to the arguments.")
  }
  

  # Uses the region_Map table to match a region to the correct URL
  Region  <- tolower(trimws(Region))
  routing <- unname(.region_map[Region])
  
  if (length(routing) != 1 || is.na(routing)) {
    stop("Unknown region '", Region, "'. Try one of: ",
         paste(sort(names(.region_map)), collapse = ", "), call. = FALSE)
  }
  
  #  Adding the region into the url
  region_url <- sprintf("https://%s.api.riotgames.com", routing)
  
  .Fancy_Output(c(
    "Your Input",
    paste("Username:", Username),
    paste("Tagline:", Tagline),
    paste("Region:", Region)
  ))
  
  #  The complete account URL
  account_url <- paste0(region_url, "/riot/account/v1/accounts/by-riot-id/",
                        Username, "/", Tagline)
  
  
  # Creating the API Request
  resp_account <- httr::GET(account_url, httr::add_headers(`X-Riot-Token` = api_key))
  httr::stop_for_status(resp_account)
  
  # Parsing the Data
  account_data <- httr::content(resp_account, as = "parsed", type = "application/json") %>% 
    tibble::as_tibble()
  
  # Getting the PUUID
  puuid <- account_data$puuid
  
  .Fancy_Output(c(
    "You Received",
    paste("PUUID:", puuid)
  ))
  
  # Storing these values for later use
  Information <-(list(
    username = Username,
    tagline = Tagline,
    region = Region,
    puuid = puuid,
    region_url = region_url
  ))
  
  .tft_cache$user <- Information
  
  return(Information)
  
# I'd prefer to return in global environment but that's apparently a no no
}


